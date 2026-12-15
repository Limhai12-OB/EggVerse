--!strict
--[[
	Storage adapter contract (docs/06-architecture/DATA_PERSISTENCE.md §3).

	Implementations:
	- InMemoryAdapter  : tests + Studio default (implemented).
	- DataStoreAdapter : wraps DataStoreService:GetDataStore(name, scope):UpdateAsync (implemented;
	                     used in live servers and in Studio only with the owner opt-in).

	`update` mirrors DataStore UpdateAsync semantics: the transform receives the current stored value
	(or nil) and returns the new value, or nil to cancel without writing. The transform MUST be pure
	and fast: UpdateAsync may call it more than once if the key changes concurrently.
]]

export type UpdateResult = {
	committed: boolean,
	value: any?, -- the stored value after the call (new value if committed, current value otherwise)
}

export type UpdateOptions = {
	-- User ids associated with the key (Roblox data-deletion / RTBF support).
	userIds: { number }?,
	-- Urgent writes (load, leave, shutdown) are never deferred for request budget.
	urgent: boolean?,
}

export type Adapter = {
	name: string,
	read: (self: Adapter, key: string) -> (boolean, any?, string?),
	update: (
		self: Adapter,
		key: string,
		transform: (current: any?) -> any?,
		options: UpdateOptions?
	) -> (boolean, UpdateResult?, string?),
}

-- Error message an adapter returns when it deferred a non-urgent write for request budget.
local PersistenceAdapter = {
	BUDGET_DEFERRED = "BudgetDeferred",
}

return table.freeze(PersistenceAdapter)
