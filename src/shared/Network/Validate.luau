--!strict
--[[
	Payload validators. Every remote payload is validated on the SERVER with these before any
	handler runs (clients may also use them to avoid sending obviously invalid requests).

	A Validator returns (true) on success or (false, message) on failure. Messages are for logs
	only and are never sent to clients.

	Defaults are strict: structs reject unknown keys, numbers must be finite, strings must be
	valid UTF-8 and bounded, arrays must be dense and bounded.
]]

export type Validator = (value: any) -> (boolean, string?)

export type NumberOptions = { min: number?, max: number?, integer: boolean? }
export type StringOptions = { minLength: number?, maxLength: number, pattern: string? }

local Validate = {}

local function isFiniteNumber(value: any): boolean
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

function Validate.number(options: NumberOptions?): Validator
	local opts: NumberOptions = options or {}
	return function(value: any): (boolean, string?)
		if not isFiniteNumber(value) then
			return false, "expected finite number"
		end
		if opts.integer and value ~= math.floor(value) then
			return false, "expected integer"
		end
		if opts.min ~= nil and value < opts.min then
			return false, "below minimum"
		end
		if opts.max ~= nil and value > opts.max then
			return false, "above maximum"
		end
		return true
	end
end

function Validate.integer(min: number, max: number): Validator
	return Validate.number({ min = min, max = max, integer = true })
end

function Validate.boolean(): Validator
	return function(value: any): (boolean, string?)
		if type(value) ~= "boolean" then
			return false, "expected boolean"
		end
		return true
	end
end

function Validate.string(options: StringOptions): Validator
	return function(value: any): (boolean, string?)
		if type(value) ~= "string" then
			return false, "expected string"
		end
		if #value > options.maxLength then
			return false, "string too long"
		end
		if utf8.len(value) == nil then
			return false, "invalid utf8"
		end
		if options.minLength ~= nil and #value < options.minLength then
			return false, "string too short"
		end
		if options.pattern ~= nil and string.match(value, options.pattern) == nil then
			return false, "string format mismatch"
		end
		return true
	end
end

function Validate.enum(values: { string }): Validator
	local allowed: { [string]: boolean } = {}
	for _, item in values do
		allowed[item] = true
	end
	return function(value: any): (boolean, string?)
		if type(value) ~= "string" or not allowed[value] then
			return false, "value not in enum"
		end
		return true
	end
end

-- HttpService:GenerateGUID(false) format, e.g. "0F8FAD5B-D9CB-469F-A165-70867728950E".
local GUID_PATTERN = "^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$"

function Validate.instanceId(): Validator
	return Validate.string({ minLength = 36, maxLength = 36, pattern = GUID_PATTERN })
end

-- Stable content identifiers from the design docs, e.g. contentId("CRT") matches "CRT-001".
function Validate.contentId(prefix: string): Validator
	assert(string.match(prefix, "^%u+$"), "Validate.contentId: prefix must be uppercase letters")
	return Validate.string({ minLength = #prefix + 2, maxLength = #prefix + 12, pattern = "^" .. prefix .. "%-[%w_]+$" })
end

function Validate.optional(inner: Validator): Validator
	return function(value: any): (boolean, string?)
		if value == nil then
			return true
		end
		return inner(value)
	end
end

local function isPlainTable(value: any): boolean
	return type(value) == "table" and getmetatable(value) == nil
end

function Validate.array(item: Validator, maxLength: number): Validator
	return function(value: any): (boolean, string?)
		if not isPlainTable(value) then
			return false, "expected array"
		end
		local count = 0
		for key in value do
			if type(key) ~= "number" or key ~= math.floor(key) or key < 1 then
				return false, "array has non-sequential key"
			end
			count += 1
		end
		if count > maxLength then
			return false, "array too long"
		end
		for index = 1, count do
			if value[index] == nil then
				return false, "array has holes"
			end
			local ok, message = item(value[index])
			if not ok then
				return false, string.format("[%d]: %s", index, message or "invalid")
			end
		end
		return true
	end
end

function Validate.struct(shape: { [string]: Validator }): Validator
	return function(value: any): (boolean, string?)
		if not isPlainTable(value) then
			return false, "expected table"
		end
		for key in value do
			if type(key) ~= "string" or shape[key] == nil then
				return false, "unexpected key " .. tostring(key)
			end
		end
		for key, validator in shape do
			local ok, message = validator(value[key])
			if not ok then
				return false, key .. ": " .. (message or "invalid")
			end
		end
		return true
	end
end

-- Accepts nil or an empty table: for requests that carry no data.
function Validate.empty(): Validator
	return function(value: any): (boolean, string?)
		if value == nil then
			return true
		end
		if isPlainTable(value) and next(value) == nil then
			return true
		end
		return false, "expected empty payload"
	end
end

return Validate
