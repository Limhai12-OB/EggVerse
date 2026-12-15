--!strict
--[[
	Session-lock transforms for profile records (docs/06-architecture/DATA_PERSISTENCE.md §5).

	These are PURE functions intended to run inside an adapter `update` (UpdateAsync), which makes
	each compare-and-set atomic per key. They never perform I/O and are safe to call repeatedly.

	Envelope stored per player key:
		{
			schemaVersion = number,
			data = <profile>,
			session = { jobId, placeId, lockedAt, heartbeatAt } | nil,
			meta = { createdAt, updatedAt, saveCount, lastSavedBy },
		}

	Anti-duplication guarantee: a server may only write `data` while it holds the session lock.
	If the lock is held by another live server, acquire fails; if the lock was taken from us
	(stale takeover), our save is cancelled and the in-memory session must be discarded.
]]

export type Session = {
	jobId: string,
	placeId: number,
	lockedAt: number,
	heartbeatAt: number,
}

export type Envelope = {
	schemaVersion: number,
	data: any,
	session: Session?,
	meta: {
		createdAt: number,
		updatedAt: number,
		saveCount: number,
		lastSavedBy: string?,
	},
}

export type AcquireOutcome = "Created" | "Acquired" | "Reacquired" | "TookOverStale" | "LockedElsewhere" | "Corrupt"
export type SaveOutcome = "Saved" | "Released" | "LostLock" | "Missing" | "Corrupt"

export type AcquireContext = {
	jobId: string,
	placeId: number,
	now: number,
	staleAfterSeconds: number,
	schemaVersion: number,
	createData: () -> any,
}

export type SaveContext = {
	jobId: string,
	now: number,
	data: any,
	schemaVersion: number,
	release: boolean,
}

local SessionLock = {}

function SessionLock.isEnvelope(value: any): boolean
	return type(value) == "table"
		and type(value.schemaVersion) == "number"
		and value.data ~= nil
		and type(value.meta) == "table"
		and type(value.meta.saveCount) == "number"
end

function SessionLock.isStale(session: Session, now: number, staleAfterSeconds: number): boolean
	return now - session.heartbeatAt > staleAfterSeconds
end

--[[
	Returns (newEnvelopeOrNil, outcome). A nil envelope means "cancel the write" (UpdateAsync nil).
	A corrupt (non-envelope) existing value is NEVER overwritten with defaults.
]]
function SessionLock.acquire(current: any?, ctx: AcquireContext): (Envelope?, AcquireOutcome)
	if current == nil then
		local envelope: Envelope = {
			schemaVersion = ctx.schemaVersion,
			data = ctx.createData(),
			session = { jobId = ctx.jobId, placeId = ctx.placeId, lockedAt = ctx.now, heartbeatAt = ctx.now },
			meta = { createdAt = ctx.now, updatedAt = ctx.now, saveCount = 0, lastSavedBy = ctx.jobId },
		}
		return envelope, "Created"
	end
	if not SessionLock.isEnvelope(current) then
		return nil, "Corrupt"
	end
	local envelope = current :: Envelope
	local session = envelope.session
	local outcome: AcquireOutcome = "Acquired"
	if session ~= nil then
		if session.jobId == ctx.jobId then
			outcome = "Reacquired"
		elseif SessionLock.isStale(session, ctx.now, ctx.staleAfterSeconds) then
			outcome = "TookOverStale"
		else
			return nil, "LockedElsewhere"
		end
	end
	envelope.session = { jobId = ctx.jobId, placeId = ctx.placeId, lockedAt = ctx.now, heartbeatAt = ctx.now }
	envelope.meta.updatedAt = ctx.now
	return envelope, outcome
end

-- Saves data (and optionally releases the lock) only if this server still owns the session.
function SessionLock.save(current: any?, ctx: SaveContext): (Envelope?, SaveOutcome)
	if current == nil then
		return nil, "Missing"
	end
	if not SessionLock.isEnvelope(current) then
		return nil, "Corrupt"
	end
	local envelope = current :: Envelope
	local session = envelope.session
	if session == nil or session.jobId ~= ctx.jobId then
		return nil, "LostLock"
	end
	envelope.data = ctx.data
	envelope.schemaVersion = ctx.schemaVersion
	envelope.meta.updatedAt = ctx.now
	envelope.meta.saveCount += 1
	envelope.meta.lastSavedBy = ctx.jobId
	if ctx.release then
		envelope.session = nil
		return envelope, "Released"
	end
	session.heartbeatAt = ctx.now
	return envelope, "Saved"
end

return SessionLock
