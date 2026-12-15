--!strict
--[[
	Personal egg spawns (docs/06-architecture/WORLD_ARCHITECTURE.md §6, EGG_SYSTEM §6).

	SESSION-ONLY state (never persisted, DATA_MODEL §8). Every player has their own token per spawn
	point; tokens are random, single-use and only valid for that player. Positions and egg types are
	server-known; the client only ever sends a token back. A claimed point respawns a NEW token for
	that player after `respawnSeconds`. Players are opaque keys, so isolation is testable in Lune.
]]

export type Vector = { x: number, y: number, z: number }

export type SpawnPoint = {
	id: string,
	eggTypeId: string,
	position: Vector,
}

export type ActiveSpawn = {
	token: string,
	pointId: string,
	eggTypeId: string,
	position: Vector,
}

type PointState = { token: string?, claimedAt: number }

export type EggSpawnState = {
	active: (self: EggSpawnState, key: any, now: number) -> ({ ActiveSpawn }, boolean),
	lookup: (self: EggSpawnState, key: any, token: string) -> SpawnPoint?,
	claim: (self: EggSpawnState, key: any, token: string, now: number) -> boolean,
	nextRespawnAt: (self: EggSpawnState, key: any) -> number?,
	forget: (self: EggSpawnState, key: any) -> (),
	hasPlayer: (self: EggSpawnState, key: any) -> boolean,
}

local EggSpawnState = {}

function EggSpawnState.new(points: { SpawnPoint }, respawnSeconds: number, newToken: () -> string): EggSpawnState
	local byId: { [string]: SpawnPoint } = {}
	for _, point in points do
		assert(byId[point.id] == nil, "EggSpawnState: duplicate spawn point " .. point.id)
		byId[point.id] = point
	end
	local players: { [any]: { points: { [string]: PointState }, tokens: { [string]: string } } } = {}

	local self = {} :: any

	local function stateFor(key: any)
		local state = players[key]
		if state == nil then
			state = { points = {}, tokens = {} }
			for _, point in points do
				-- claimedAt = -inf so every point spawns immediately for a new player.
				state.points[point.id] = { token = nil, claimedAt = -math.huge }
			end
			players[key] = state
		end
		return state
	end

	function self.active(_: EggSpawnState, key: any, now: number): ({ ActiveSpawn }, boolean)
		local state = stateFor(key)
		local changed = false
		local list: { ActiveSpawn } = {}
		for _, point in points do
			local pointState = state.points[point.id]
			if pointState.token == nil and now - pointState.claimedAt >= respawnSeconds then
				local token = newToken()
				pointState.token = token
				state.tokens[token] = point.id
				changed = true
			end
			local token = pointState.token
			if token then
				table.insert(
					list,
					{ token = token, pointId = point.id, eggTypeId = point.eggTypeId, position = point.position }
				)
			end
		end
		return list, changed
	end

	function self.lookup(_: EggSpawnState, key: any, token: string): SpawnPoint?
		local state = players[key]
		if state == nil then
			return nil
		end
		local pointId = state.tokens[token]
		if pointId == nil or state.points[pointId].token ~= token then
			return nil
		end
		return byId[pointId]
	end

	function self.claim(this: EggSpawnState, key: any, token: string, now: number): boolean
		local point = this:lookup(key, token)
		if point == nil then
			return false
		end
		local state = players[key]
		local pointState = state.points[point.id]
		pointState.token = nil
		pointState.claimedAt = now
		state.tokens[token] = nil
		return true
	end

	function self.nextRespawnAt(_: EggSpawnState, key: any): number?
		local state = players[key]
		if state == nil then
			return nil
		end
		local earliest: number? = nil
		for _, pointState in state.points do
			if pointState.token == nil then
				local at = pointState.claimedAt + respawnSeconds
				if earliest == nil or at < earliest then
					earliest = at
				end
			end
		end
		return earliest
	end

	function self.forget(_: EggSpawnState, key: any)
		players[key] = nil
	end

	function self.hasPlayer(_: EggSpawnState, key: any): boolean
		return players[key] ~= nil
	end

	return self :: EggSpawnState
end

return EggSpawnState
