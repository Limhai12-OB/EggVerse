--[[
	Tiny dependency-free test kit (describe / it / expect) for Lune.
]]

local TestKit = {}

local function deepEqual(a, b)
	if a == b then
		return true
	end
	if type(a) ~= "table" or type(b) ~= "table" then
		return false
	end
	for key, value in a do
		if not deepEqual(value, b[key]) then
			return false
		end
	end
	for key in b do
		if a[key] == nil then
			return false
		end
	end
	return true
end

local function show(value)
	if type(value) == "string" then
		return string.format("%q", value)
	end
	if type(value) == "table" then
		local parts = {}
		for key, child in value do
			table.insert(parts, tostring(key) .. "=" .. show(child))
		end
		table.sort(parts)
		return "{" .. table.concat(parts, ", ") .. "}"
	end
	return tostring(value)
end

function TestKit.expect(actual)
	local api = {}
	function api.toBe(expected)
		if actual ~= expected then
			error(string.format("expected %s to be %s", show(actual), show(expected)), 2)
		end
	end
	function api.toEqual(expected)
		if not deepEqual(actual, expected) then
			error(string.format("expected %s to equal %s", show(actual), show(expected)), 2)
		end
	end
	function api.toBeNil()
		if actual ~= nil then
			error(string.format("expected nil, got %s", show(actual)), 2)
		end
	end
	function api.toBeTruthy()
		if not actual then
			error(string.format("expected truthy, got %s", show(actual)), 2)
		end
	end
	function api.toBeFalsy()
		if actual then
			error(string.format("expected falsy, got %s", show(actual)), 2)
		end
	end
	function api.toBeCloseTo(expected, epsilon)
		if math.abs(actual - expected) > (epsilon or 1e-9) then
			error(string.format("expected %s to be close to %s", show(actual), show(expected)), 2)
		end
	end
	function api.toContain(expected)
		if type(actual) == "string" then
			if not string.find(actual, expected, 1, true) then
				error(string.format("expected %s to contain %s", show(actual), show(expected)), 2)
			end
			return
		end
		for _, value in actual do
			if deepEqual(value, expected) then
				return
			end
		end
		error(string.format("expected %s to contain %s", show(actual), show(expected)), 2)
	end
	function api.toThrow(pattern)
		local ok, err = pcall(actual)
		if ok then
			error("expected function to throw", 2)
		end
		if pattern and not string.find(tostring(err), pattern, 1, true) then
			error(string.format("expected error containing %q, got %q", pattern, tostring(err)), 2)
		end
	end
	return api
end

function TestKit.newSuite()
	local suite = { results = {}, prefix = {} }

	function suite.describe(name, body)
		table.insert(suite.prefix, name)
		body()
		table.remove(suite.prefix)
	end

	function suite.it(name, body)
		local fullName = table.concat(suite.prefix, " > ") .. " > " .. name
		local ok, err = pcall(body)
		table.insert(suite.results, { name = fullName, ok = ok, err = err })
	end

	suite.expect = TestKit.expect
	return suite
end

return TestKit
