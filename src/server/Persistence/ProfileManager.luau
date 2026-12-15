--!strict
--[[
	ProfileManager — engine-free core of PlayerDataService (docs/06-architecture/DATA_PERSISTENCE.md §6–§10).

	Responsibilities:
	- load: acquire the session lock inside one UpdateAsync, run migrations, validate. Bounded
	  retries with backoff for transient failures and foreign locks. NEVER substitutes a default
	  profile for existing data that failed to load (corrupt / newer schema / failed migration).
	- mutate: synchronous, atomic profile transactions. The callback edits a deep copy ("draft");
	  the copy is swapped in only if the callback succeeds AND the result passes schema validation.
	  A failing or throwing callback therefore can never leave a half-applied change.
	- save / release: serialized per key; only while this server owns the lock (SessionLock.save);
	  a lost lock discards the in-memory session (anti-duplication) and is reported.
	- dirty tracking + autosave scheduling (`dueForAutosave`), saveAll for shutdown.

	All engine facts (adapter, clock, sleep, spawn, job id) are injected, so this module is fully
	unit-tested under Lune (tests/specs/ProfileManager.spec.luau).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Backoff = require(ReplicatedStorage.Shared.Util.Backoff)
local Logger = require(ReplicatedStorage.Shared.Util.Logger)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)

local DataValidation = require(script.Parent.DataValidation)
local Migrations = require(script.Parent.Migrations)
local PersistenceAdapter = require(script.Parent.PersistenceAdapter)
local SessionLock = require(script.Parent.SessionLock)

export type LoadCode =
	"Created"
	| "Acquired"
	| "Reacquired"
	| "TookOverStale"
	| "AlreadyLoaded"
	| "LockedElsewhere"
	| "Corrupt"
	| "TooNew"
	| "MigrationFailed"
	| "Invalid"
	| "RequestFailed"

export type SaveCode =
	"Saved"
	| "Released"
	| "NoSession"
	| "LostLock"
	| "Missing"
	| "Corrupt"
	| "Invalid"
	| "BudgetDeferred"
	| "RequestFailed"

export type MutateCallback = (draft: any) -> (boolean, any)

export type Config = {
	keyPrefix: string,
	staleLockSeconds: number,
	loadAttempts: number,
	releaseSaveAttempts: number,
	autosaveIntervalSeconds: number,
	heartbeatIntervalSeconds: number,
	backoff: { baseDelaySeconds: number, maxDelaySeconds: number },
}

export type Deps = {
	adapter: PersistenceAdapter.Adapter,
	jobId: string,
	placeId: number,
	config: Config,
	schemaVersion: number,
	createProfile: (userId: number, now: number) -> any,
	validate: (data: any) -> { string },
	migrations: Migrations.Registry?,
	clock: () -> number,
	sleep: (seconds: number) -> (),
	spawn: ((callback: () -> ()) -> ())?,
	random: (() -> number)?,
	logger: Logger.Logger?,
}

type Session = {
	userId: number,
	key: string,
	data: any,
	version: number, -- increments on every successful mutation
	savedVersion: number,
	lastSavedAt: number,
	saving: boolean,
	closed: boolean,
	saveFailures: number,
}

export type ProfileManager = {
	changed: Signal.Signal<number, string>,
	lostLock: Signal.Signal<number, string>,
	keyFor: (self: ProfileManager, userId: number) -> string,
	load: (self: ProfileManager, userId: number) -> (boolean, LoadCode),
	isLoaded: (self: ProfileManager, userId: number) -> boolean,
	getData: (self: ProfileManager, userId: number) -> any?,
	isDirty: (self: ProfileManager, userId: number) -> boolean,
	mutate: (self: ProfileManager, userId: number, reason: string, callback: MutateCallback) -> (boolean, any),
	save: (self: ProfileManager, userId: number, release: boolean) -> (boolean, SaveCode),
	dueForAutosave: (self: ProfileManager, now: number) -> { number },
	saveAll: (self: ProfileManager, release: boolean, timeoutSeconds: number) -> number,
	loadedUserIds: (self: ProfileManager) -> { number },
}

local ProfileManager = {}

local SUCCESS_LOAD: { [string]: boolean } = { Created = true, Acquired = true, Reacquired = true, TookOverStale = true }

function ProfileManager.new(deps: Deps): ProfileManager
	local config = deps.config
	local logger = deps.logger or Logger.new("ProfileManager", { sink = function() end })
	local spawn = deps.spawn or function(callback: () -> ())
		task.spawn(callback)
	end
	local sessions: { [number]: Session } = {}
	local loading: { [number]: boolean } = {}

	local self = {} :: any
	self.changed = Signal.new()
	self.lostLock = Signal.new()

	local function backoffDelay(attempt: number): number
		return Backoff.delay(attempt, {
			baseDelaySeconds = config.backoff.baseDelaySeconds,
			maxDelaySeconds = config.backoff.maxDelaySeconds,
			random = deps.random,
		})
	end

	function self.keyFor(_: ProfileManager, userId: number): string
		return config.keyPrefix .. tostring(userId)
	end

	-- Releases our lock while leaving the stored data exactly as it was (used when the stored data
	-- cannot be used: failed migration or invalid profile).
	local function releaseUnchanged(key: string, userId: number)
		local ok = deps.adapter:update(key, function(stored: any?): any?
			if not SessionLock.isEnvelope(stored) then
				return nil
			end
			local current: any = stored
			local session = current.session
			if session == nil or session.jobId ~= deps.jobId then
				return nil
			end
			current.session = nil
			return current
		end, { userIds = { userId }, urgent = true })
		if not ok then
			logger:warn("Could not release lock on unusable profile", { userId = userId })
		end
	end

	function self.load(this: ProfileManager, userId: number): (boolean, LoadCode)
		if sessions[userId] ~= nil or loading[userId] then
			return false, "AlreadyLoaded"
		end
		loading[userId] = true
		local key = this:keyFor(userId)
		local lastCode: LoadCode = "RequestFailed"

		for attempt = 1, config.loadAttempts do
			local now = deps.clock()
			local outcome: string = "RequestFailed"
			local ok, result, err = deps.adapter:update(key, function(current: any?): any?
				-- Never lock (or touch) data written by a newer schema: an old server must not own it.
				if SessionLock.isEnvelope(current) and (current :: any).schemaVersion > deps.schemaVersion then
					outcome = "TooNew"
					return nil
				end
				local envelope, acquireOutcome = SessionLock.acquire(current, {
					jobId = deps.jobId,
					placeId = deps.placeId,
					now = now,
					staleAfterSeconds = config.staleLockSeconds,
					schemaVersion = deps.schemaVersion,
					createData = function(): any
						return deps.createProfile(userId, now)
					end,
				})
				outcome = acquireOutcome
				return envelope
			end, { userIds = { userId }, urgent = true })

			if ok and result and result.committed and SUCCESS_LOAD[outcome] then
				local envelope = result.value
				local migration, data, migrationError =
					Migrations.run(envelope.data, envelope.schemaVersion, deps.schemaVersion, deps.migrations)
				if migration ~= "UpToDate" and migration ~= "Migrated" then
					logger:error(
						"Profile migration failed",
						{ userId = userId, outcome = migration, err = migrationError }
					)
					releaseUnchanged(key, userId)
					loading[userId] = nil
					return false, if migration == "TooNew" then "TooNew" else "MigrationFailed"
				end
				local problems = deps.validate(data)
				if #problems > 0 then
					logger:error("Stored profile is invalid", { userId = userId, problem = problems[1] })
					releaseUnchanged(key, userId)
					loading[userId] = nil
					return false, "Invalid"
				end
				if type(data) == "table" and data.lastLoginAt ~= nil then
					data.lastLoginAt = now
				end
				sessions[userId] = {
					userId = userId,
					key = key,
					data = data,
					version = 1, -- loaded state differs from stored (lastLoginAt / migration) -> dirty
					savedVersion = 0,
					lastSavedAt = now,
					saving = false,
					closed = false,
					saveFailures = 0,
				}
				loading[userId] = nil
				logger:info("Profile loaded", { userId = userId, outcome = outcome, migration = migration })
				return true, outcome :: LoadCode
			end

			if ok and (outcome == "Corrupt" or outcome == "TooNew") then
				logger:error("Profile cannot be loaded", { userId = userId, outcome = outcome })
				loading[userId] = nil
				return false, outcome :: LoadCode
			end
			if ok and outcome == "LockedElsewhere" then
				lastCode = "LockedElsewhere"
			else
				lastCode = "RequestFailed"
				logger:warn("Profile load attempt failed", { userId = userId, attempt = attempt, err = err })
			end
			if attempt < config.loadAttempts then
				deps.sleep(backoffDelay(attempt))
			end
		end
		loading[userId] = nil
		logger:warn("Profile load gave up", { userId = userId, code = lastCode })
		return false, lastCode
	end

	function self.isLoaded(_: ProfileManager, userId: number): boolean
		local session = sessions[userId]
		return session ~= nil and not session.closed
	end

	-- Live profile table. Callers must treat it as READ-ONLY; all writes go through mutate.
	function self.getData(_: ProfileManager, userId: number): any?
		local session = sessions[userId]
		return if session then session.data else nil
	end

	function self.isDirty(_: ProfileManager, userId: number): boolean
		local session = sessions[userId]
		return session ~= nil and session.version ~= session.savedVersion
	end

	function self.mutate(_: ProfileManager, userId: number, reason: string, callback: MutateCallback): (boolean, any)
		local session = sessions[userId]
		if session == nil or session.closed then
			return false, "NotReady"
		end
		local draft = DataValidation.deepCopy(session.data)
		local ok, success, value = pcall(callback, draft)
		if not ok then
			logger:error("Mutation errored", { userId = userId, reason = reason, err = tostring(success) })
			return false, "InternalError"
		end
		if success ~= true then
			return false, value or "InternalError"
		end
		local problems = deps.validate(draft)
		if #problems > 0 then
			logger:error(
				"Mutation rejected: invariant violated",
				{ userId = userId, reason = reason, problem = problems[1] }
			)
			return false, "InternalError"
		end
		session.data = draft
		session.version += 1
		self.changed:fire(userId, reason)
		return true, value
	end

	local function discard(session: Session, outcome: string)
		session.closed = true
		if sessions[session.userId] == session then
			sessions[session.userId] = nil
		end
		logger:error("Session discarded", { userId = session.userId, outcome = outcome })
		self.lostLock:fire(session.userId, outcome)
	end

	function self.save(_: ProfileManager, userId: number, release: boolean): (boolean, SaveCode)
		local session = sessions[userId]
		if session == nil then
			return false, "NoSession"
		end
		while session.saving do
			deps.sleep(0.05)
		end
		if session.closed then
			return false, "NoSession"
		end
		session.saving = true

		local snapshot = DataValidation.deepCopy(session.data)
		local snapshotVersion = session.version
		if #deps.validate(snapshot) > 0 then
			-- Refuse to write invalid data; keep the last good stored copy.
			logger:error("Refusing to save invalid profile", { userId = userId })
			session.saving = false
			if release then
				releaseUnchanged(session.key, userId)
				session.closed = true
				sessions[userId] = nil
			end
			return false, "Invalid"
		end

		local attempts = if release then config.releaseSaveAttempts else 1
		for attempt = 1, attempts do
			local now = deps.clock()
			local outcome: string = "RequestFailed"
			local ok, result, err = deps.adapter:update(session.key, function(current: any?): any?
				local envelope, saveOutcome = SessionLock.save(current, {
					jobId = deps.jobId,
					now = now,
					data = snapshot,
					schemaVersion = deps.schemaVersion,
					release = release,
				})
				outcome = saveOutcome
				return envelope
			end, { userIds = { userId }, urgent = release })

			if ok and result and result.committed and (outcome == "Saved" or outcome == "Released") then
				session.lastSavedAt = now
				session.savedVersion = snapshotVersion
				session.saveFailures = 0
				session.saving = false
				if release then
					session.closed = true
					sessions[userId] = nil
					logger:info("Profile released", { userId = userId })
				end
				return true, outcome :: SaveCode
			end
			if ok and (outcome == "LostLock" or outcome == "Missing" or outcome == "Corrupt") then
				session.saving = false
				discard(session, outcome)
				return false, outcome :: SaveCode
			end
			if not ok and err == PersistenceAdapter.BUDGET_DEFERRED then
				session.saving = false
				return false, "BudgetDeferred"
			end
			session.saveFailures += 1
			logger:warn(
				"Profile save failed",
				{ userId = userId, attempt = attempt, failures = session.saveFailures, err = err }
			)
			if attempt < attempts then
				deps.sleep(backoffDelay(attempt))
			end
		end
		session.saving = false
		if release then
			-- The player is gone; the lock expires after staleLockSeconds. Data stays at the last save.
			logger:error("Final save failed; session dropped", { userId = userId })
			session.closed = true
			sessions[userId] = nil
		end
		return false, "RequestFailed"
	end

	function self.dueForAutosave(_: ProfileManager, now: number): { number }
		local due = {}
		for userId, session in sessions do
			if not session.saving and not session.closed then
				local age = now - session.lastSavedAt
				local dirty = session.version ~= session.savedVersion
				if (dirty and age >= config.autosaveIntervalSeconds) or age >= config.heartbeatIntervalSeconds then
					table.insert(due, userId)
				end
			end
		end
		table.sort(due)
		return due
	end

	function self.loadedUserIds(_: ProfileManager): { number }
		local list = {}
		for userId in sessions do
			table.insert(list, userId)
		end
		table.sort(list)
		return list
	end

	-- Saves every session in parallel (shutdown). Returns the number of saves still pending at timeout.
	function self.saveAll(this: ProfileManager, release: boolean, timeoutSeconds: number): number
		local pending = 0
		for _, userId in this:loadedUserIds() do
			pending += 1
			spawn(function()
				this:save(userId, release)
				pending -= 1
			end)
		end
		local waited = 0
		while pending > 0 and waited < timeoutSeconds do
			deps.sleep(0.1)
			waited += 0.1
		end
		return pending
	end

	return self :: ProfileManager
end

return ProfileManager
