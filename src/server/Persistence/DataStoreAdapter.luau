--!strict
--[[
	Roblox DataStoreService implementation of PersistenceAdapter (docs/06-architecture/DATA_PERSISTENCE.md §4, §9).

	- Every write is an UpdateAsync (atomic compare-and-set per key); SetAsync is never used.
	- The transform result is validated (DataValidation: storable, size budget) before it is returned
	  to UpdateAsync; an invalid value cancels the write instead of storing bad data.
	- `userIds` are returned from the UpdateAsync callback so the key stays associated with the user
	  for Roblox data-deletion (Right to Erasure) handling.
	- Request budget: non-urgent writes (autosaves) are deferred when the UpdateAsync budget is low;
	  urgent writes (load, leave, shutdown) wait briefly for budget and then proceed.
	- One attempt per call. Retries/backoff are the caller's policy (ProfileManager), so a failing
	  DataStore can never cause unbounded retry loops here.

	The data store object is injected, which keeps this module unit-testable with a fake store.
]]

local DataValidation = require(script.Parent.DataValidation)
local PersistenceAdapter = require(script.Parent.PersistenceAdapter)

-- Minimal surface of GlobalDataStore used here.
export type DataStoreLike = {
	UpdateAsync: (self: any, key: string, transform: (current: any?, keyInfo: any?) -> ...any) -> ...any,
	GetAsync: (self: any, key: string) -> ...any,
}

export type Options = {
	name: string?,
	store: DataStoreLike,
	-- Current UpdateAsync request budget; nil disables budget checks (tests).
	getBudget: (() -> number)?,
	minBackgroundBudget: number?,
	-- How long urgent writes wait for budget before trying anyway.
	urgentBudgetWaitSeconds: number?,
	wait: ((seconds: number) -> ())?,
}

local DataStoreAdapter = {}

function DataStoreAdapter.new(options: Options): PersistenceAdapter.Adapter
	local store = options.store
	local minBudget = options.minBackgroundBudget or 10
	local urgentWait = options.urgentBudgetWaitSeconds or 5
	local wait = options.wait or function(seconds: number)
		task.wait(seconds)
	end

	local self = {} :: any
	self.name = options.name or "DataStore"

	-- Returns false when a non-urgent write should be deferred.
	local function haveBudget(urgent: boolean): boolean
		local getBudget = options.getBudget
		if getBudget == nil then
			return true
		end
		if getBudget() >= minBudget then
			return true
		end
		if not urgent then
			return false
		end
		local waited = 0
		while waited < urgentWait and getBudget() < 1 do
			wait(0.5)
			waited += 0.5
		end
		return true
	end

	function self.read(_: any, key: string): (boolean, any?, string?)
		local ok, value = pcall(function()
			return store:GetAsync(key)
		end)
		if not ok then
			return false, nil, tostring(value)
		end
		return true, value, nil
	end

	function self.update(
		_: any,
		key: string,
		transform: (current: any?) -> any?,
		updateOptions: PersistenceAdapter.UpdateOptions?
	): (boolean, PersistenceAdapter.UpdateResult?, string?)
		local opts: PersistenceAdapter.UpdateOptions = updateOptions or {}
		if not haveBudget(opts.urgent == true) then
			return false, nil, PersistenceAdapter.BUDGET_DEFERRED
		end

		-- UpdateAsync may run the callback several times; the last run decides the outcome.
		local committed = false
		local lastCurrent: any = nil
		local lastNext: any = nil
		local invalidReason: string? = nil

		local ok, err = pcall(function()
			store:UpdateAsync(key, function(current: any?, _keyInfo: any?)
				committed = false
				invalidReason = nil
				lastCurrent = current
				local nextValue = transform(DataValidation.deepCopy(current))
				if nextValue == nil then
					return nil
				end
				local valid, message = DataValidation.check(nextValue)
				if not valid then
					invalidReason = message
					return nil
				end
				committed = true
				lastNext = nextValue
				return nextValue, opts.userIds
			end)
		end)
		if not ok then
			return false, nil, tostring(err)
		end
		if invalidReason ~= nil then
			return false, nil, "invalid value: " .. tostring(invalidReason)
		end
		if committed then
			return true, { committed = true, value = lastNext }, nil
		end
		return true, { committed = false, value = lastCurrent }, nil
	end

	return self :: PersistenceAdapter.Adapter
end

return DataStoreAdapter
