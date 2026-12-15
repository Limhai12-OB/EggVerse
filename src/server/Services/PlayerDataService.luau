--!strict
--[[
	PlayerDataService — sole writer of player profiles (SERVER_ARCHITECTURE §4.3, DATA_PERSISTENCE).

	Engine wiring around Persistence/ProfileManager:
	- Adapter selection from the environment's persistence plan (ADR-0007): Studio/Test use the
	  in-memory adapter unless the owner opted in; live servers use DataStoreService with the
	  environment scope ("dev"/"prod"/"studio").
	- PlayerAdded -> load (lock + migrate + validate). Any failure KICKS the player; a default
	  profile never replaces existing data. A player who leaves mid-load is released immediately.
	- Gameplay requests are gated on `isReady` (RemoteGuard "NotReady").
	- Autosave loop (dirty profiles every ~90 s, heartbeat every ~5 min), release on leave,
	  BindToClose saves and releases everything (bounded by shutdownTimeoutSeconds).
	- After every successful mutation the player's PlayerState projection is pushed (debounced).
]]

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Contracts = require(ReplicatedStorage.Shared.Network.Contracts)
local Localizer = require(ReplicatedStorage.Shared.Localization.Localizer)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)
local Strings = require(ReplicatedStorage.Shared.Localization.Strings)

local DataStoreAdapter = require(script.Parent.Parent.Persistence.DataStoreAdapter)
local GameplayConfig = require(script.Parent.Parent.Config.GameplayConfig)
local InMemoryAdapter = require(script.Parent.Parent.Persistence.InMemoryAdapter)
local PersistenceAdapter = require(script.Parent.Parent.Persistence.PersistenceAdapter)
local ProfileManager = require(script.Parent.Parent.Persistence.ProfileManager)
local ProfileSchema = require(script.Parent.Parent.Persistence.ProfileSchema)
local Projection = require(script.Parent.Parent.Gameplay.Projection)
local ServerContext = require(script.Parent.Parent.ServerContext)

type ServerContext = ServerContext.ServerContext

local PlayerDataService = {
	name = "PlayerDataService",
	dependencies = { "NetworkService" },
	-- (player) fired once the profile is loaded and gameplay may start.
	loaded = Signal.new() :: Signal.Signal<Player>,
	-- (player, reason) fired after every successful mutation.
	changed = Signal.new() :: Signal.Signal<Player, string>,
}

-- Studio-only fault injection: set ServerStorage attribute to N to make the next N storage calls
-- fail (exercises the "kick, never default" path). Ignored in Production and for DataStores.
local DEV_FAIL_ATTRIBUTE = "EggVerseDevFailNextLoads"

local manager: ProfileManager.ProfileManager? = nil
local adapter: PersistenceAdapter.Adapter? = nil
local network: any = nil
local context: ServerContext? = nil
local pushScheduled: { [Player]: boolean } = {}
local localizer = Localizer.new(Strings.tables, Strings.sourceLocale)

local function playerByUserId(userId: number): Player?
	return Players:GetPlayerByUserId(userId)
end

local function getManager(): ProfileManager.ProfileManager
	local current = manager
	assert(current ~= nil, "PlayerDataService not initialized")
	return current
end

local function schedulePush(player: Player)
	if pushScheduled[player] then
		return
	end
	pushScheduled[player] = true
	task.defer(function()
		pushScheduled[player] = nil
		if player.Parent ~= nil and network ~= nil then
			network:push(player, "PlayerState", Projection.playerState(getManager():getData(player.UserId)))
		end
	end)
end

function PlayerDataService.isReady(_self: any, player: Player): boolean
	return manager ~= nil and getManager():isLoaded(player.UserId)
end

-- READ-ONLY view of the live profile (never mutate the returned table).
function PlayerDataService.getData(_self: any, player: Player): any?
	return getManager():getData(player.UserId)
end

-- Atomic profile transaction; see ProfileManager.mutate. Returns (ok, result | errorCode).
function PlayerDataService.mutate(
	_self: any,
	player: Player,
	reason: string,
	callback: ProfileManager.MutateCallback
): (boolean, any)
	return getManager():mutate(player.UserId, reason, callback)
end

function PlayerDataService.snapshot(_self: any, player: Player): any
	return Projection.playerState(getManager():getData(player.UserId))
end

local function createAdapter(ctx: ServerContext): PersistenceAdapter.Adapter
	local plan = ctx.persistencePlan
	if plan.mode == "Memory" then
		return InMemoryAdapter.new("Memory")
	end
	local store = DataStoreService:GetDataStore(GameplayConfig.persistence.dataStoreName, plan.scope)
	return DataStoreAdapter.new({
		name = "DataStore:" .. tostring(plan.scope),
		store = store :: any,
		getBudget = function(): number
			return DataStoreService:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.UpdateAsync)
		end,
		minBackgroundBudget = GameplayConfig.persistence.minBudgetForBackgroundWrites,
	})
end

function PlayerDataService.init(_self: any, ctx: ServerContext)
	context = ctx
	network = ctx.get("NetworkService")
	local logger = ctx.logger:child("PlayerDataService")
	adapter = createAdapter(ctx)
	local jobId = if game.JobId ~= "" then game.JobId else "studio-" .. HttpService:GenerateGUID(false)
	local persistence = GameplayConfig.persistence

	local created = ProfileManager.new({
		adapter = adapter :: PersistenceAdapter.Adapter,
		jobId = jobId,
		placeId = game.PlaceId,
		config = {
			keyPrefix = persistence.keyPrefix,
			staleLockSeconds = persistence.staleLockSeconds,
			loadAttempts = persistence.loadAttempts,
			releaseSaveAttempts = persistence.releaseSaveAttempts,
			autosaveIntervalSeconds = persistence.autosaveIntervalSeconds,
			heartbeatIntervalSeconds = persistence.heartbeatIntervalSeconds,
			backoff = persistence.backoff,
		},
		schemaVersion = ProfileSchema.VERSION,
		createProfile = ProfileSchema.newProfile,
		validate = ProfileSchema.validate,
		clock = os.time,
		sleep = function(seconds: number)
			task.wait(seconds)
		end,
		logger = logger:child("Profiles"),
	})
	manager = created

	created.changed:connect(function(userId: number, reason: string)
		local player = playerByUserId(userId)
		if player then
			PlayerDataService.changed:fire(player, reason)
			schedulePush(player)
		end
	end)
	created.lostLock:connect(function(userId: number, outcome: string)
		local player = playerByUserId(userId)
		if player then
			player:Kick(localizer:format("kick.sessionLost", { code = outcome }))
		end
	end)

	network:setProfileReadiness(function(player: Player): boolean
		return created:isLoaded(player.UserId)
	end)
	network:handle("RequestSnapshot", function(player: Player, _payload: any): Contracts.Response
		return Contracts.success(Projection.playerState(created:getData(player.UserId)))
	end)

	logger:info("Persistence ready", { adapter = (adapter :: any).name, jobId = jobId })
end

local function onPlayerAdded(player: Player)
	local ctx = context :: ServerContext
	local logger = ctx.logger:child("PlayerDataService")
	local profiles = getManager()

	local failNext = ServerStorage:GetAttribute(DEV_FAIL_ATTRIBUTE)
	local memoryAdapter = adapter :: any
	if
		ctx.environment ~= "Production"
		and type(failNext) == "number"
		and failNext > 0
		and memoryAdapter.failNext ~= nil
	then
		logger:warn("Dev fault injection: failing next storage calls", { count = failNext })
		memoryAdapter:failNext(failNext, "dev fault injection")
		ServerStorage:SetAttribute(DEV_FAIL_ATTRIBUTE, nil)
	end

	local ok, code = profiles:load(player.UserId)
	if not ok then
		logger:warn("Kicking player after failed profile load", { userId = player.UserId, code = code })
		local key = if code == "LockedElsewhere" then "kick.lockedElsewhere" else "kick.loadFailed"
		player:Kick(localizer:format(key, { code = code }))
		return
	end
	if player.Parent == nil then
		-- Left while loading: release immediately.
		profiles:save(player.UserId, true)
		return
	end
	PlayerDataService.loaded:fire(player)
	schedulePush(player)
end

local function onPlayerRemoving(player: Player)
	pushScheduled[player] = nil
	local profiles = getManager()
	if profiles:isLoaded(player.UserId) then
		local ok, code = profiles:save(player.UserId, true)
		if not ok and context then
			context.logger
				:child("PlayerDataService")
				:warn("Release save failed", { userId = player.UserId, code = code })
		end
	end
end

function PlayerDataService.start(_self: any, ctx: ServerContext)
	local logger = ctx.logger:child("PlayerDataService")
	Players.PlayerAdded:Connect(function(player: Player)
		onPlayerAdded(player)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		onPlayerRemoving(player)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end

	game:BindToClose(function()
		local pending = getManager():saveAll(true, GameplayConfig.persistence.shutdownTimeoutSeconds)
		if pending > 0 then
			logger:error("Shutdown saves timed out", { pending = pending })
		else
			logger:info("Shutdown saves complete")
		end
	end)

	task.spawn(function()
		while true do
			task.wait(10)
			local profiles = getManager()
			for _, userId in profiles:dueForAutosave(os.time()) do
				task.spawn(function()
					local ok, code = profiles:save(userId, false)
					if not ok and code ~= "NoSession" then
						logger:warn("Autosave did not complete", { userId = userId, code = code })
					end
				end)
				task.wait(0.2) -- stagger requests
			end
		end
	end)
end

return PlayerDataService
