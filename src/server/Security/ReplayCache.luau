--!strict
--[[
	Per-player replay cache for mutating requests (docs/06-architecture/NETWORK_CONTRACTS.md §5).

	Keeps the last `capacity` (requestId -> response) pairs per player for the session. A retried
	request with the same requestId returns the cached response instead of being applied twice.
	Pure: players are opaque keys.
]]

export type ReplayCache = {
	get: (self: ReplayCache, player: any, requestId: string) -> any?,
	put: (self: ReplayCache, player: any, requestId: string, response: any) -> (),
	forget: (self: ReplayCache, player: any) -> (),
	size: (self: ReplayCache, player: any) -> number,
}

type Entry = { order: { string }, responses: { [string]: any } }

local ReplayCache = {}

function ReplayCache.new(capacity: number): ReplayCache
	assert(capacity >= 1, "ReplayCache: capacity must be >= 1")
	local entries: { [any]: Entry } = {}
	local self = {} :: any

	function self.get(_: ReplayCache, player: any, requestId: string): any?
		local entry = entries[player]
		return if entry then entry.responses[requestId] else nil
	end

	function self.put(_: ReplayCache, player: any, requestId: string, response: any)
		local entry = entries[player]
		if entry == nil then
			entry = { order = {}, responses = {} }
			entries[player] = entry
		end
		if entry.responses[requestId] == nil then
			table.insert(entry.order, requestId)
			if #entry.order > capacity then
				local oldest = table.remove(entry.order, 1)
				if oldest then
					entry.responses[oldest] = nil
				end
			end
		end
		entry.responses[requestId] = response
	end

	function self.forget(_: ReplayCache, player: any)
		entries[player] = nil
	end

	function self.size(_: ReplayCache, player: any): number
		local entry = entries[player]
		return if entry then #entry.order else 0
	end

	return self :: ReplayCache
end

return ReplayCache
