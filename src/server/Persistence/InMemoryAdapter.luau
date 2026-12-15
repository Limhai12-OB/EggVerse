--!strict
--[[
	In-memory implementation of PersistenceAdapter for automated tests and Studio play-tests.

	Behaves like a DataStore where it matters for correctness:
	- Values are deep-copied in and out (no shared references, like JSON round-trips).
	- Values must pass DataValidation (storable + size limit), otherwise the write fails.
	- Failures can be injected to exercise retry and recovery paths.
	Data is lost when the server stops — by design (never touches real DataStores).
]]

local DataValidation = require(script.Parent.DataValidation)
local PersistenceAdapter = require(script.Parent.PersistenceAdapter)

export type InMemoryAdapter = PersistenceAdapter.Adapter & {
	failNext: (self: InMemoryAdapter, count: number, message: string?) -> (),
	seed: (self: InMemoryAdapter, key: string, value: any) -> (),
	peek: (self: InMemoryAdapter, key: string) -> any?,
	writeCount: (self: InMemoryAdapter) -> number,
}

local InMemoryAdapter = {}

function InMemoryAdapter.new(name: string?): InMemoryAdapter
	local store: { [string]: any } = {}
	local pendingFailures = 0
	local failureMessage = "injected failure"
	local writes = 0

	local self = {} :: any
	self.name = name or "InMemory"

	local function consumeFailure(): string?
		if pendingFailures > 0 then
			pendingFailures -= 1
			return failureMessage
		end
		return nil
	end

	function self.read(_: InMemoryAdapter, key: string): (boolean, any?, string?)
		local failure = consumeFailure()
		if failure then
			return false, nil, failure
		end
		return true, DataValidation.deepCopy(store[key]), nil
	end

	function self.update(
		_: InMemoryAdapter,
		key: string,
		transform: (current: any?) -> any?,
		_options: PersistenceAdapter.UpdateOptions?
	): (boolean, PersistenceAdapter.UpdateResult?, string?)
		local failure = consumeFailure()
		if failure then
			return false, nil, failure
		end
		local current = DataValidation.deepCopy(store[key])
		local ok, nextValue = pcall(transform, current)
		if not ok then
			return false, nil, "transform error: " .. tostring(nextValue)
		end
		if nextValue == nil then
			return true, { committed = false, value = DataValidation.deepCopy(store[key]) }, nil
		end
		local valid, message = DataValidation.check(nextValue)
		if not valid then
			return false, nil, "invalid value: " .. tostring(message)
		end
		store[key] = DataValidation.deepCopy(nextValue)
		writes += 1
		return true, { committed = true, value = DataValidation.deepCopy(nextValue) }, nil
	end

	function self.failNext(_: InMemoryAdapter, count: number, message: string?)
		pendingFailures = count
		failureMessage = message or "injected failure"
	end

	-- Test/dev helper: store a raw value (e.g. a corrupt or newer-schema record) bypassing validation.
	function self.seed(_: InMemoryAdapter, key: string, value: any)
		store[key] = DataValidation.deepCopy(value)
	end

	function self.peek(_: InMemoryAdapter, key: string): any?
		return DataValidation.deepCopy(store[key])
	end

	function self.writeCount(_: InMemoryAdapter): number
		return writes
	end

	return self :: InMemoryAdapter
end

return InMemoryAdapter
