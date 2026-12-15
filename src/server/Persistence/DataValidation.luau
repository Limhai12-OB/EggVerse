--!strict
--[[
	Checks that a value can be stored in a Roblox DataStore and estimates its encoded size.

	DataStore values are JSON-encoded. Rules enforced here (stricter than the engine, on purpose):
	- Allowed types: nil, boolean, finite number, string (valid UTF-8), table.
	- Tables are either dense arrays (keys 1..n) or dictionaries with string keys — never mixed.
	- No cycles; maximum nesting depth.
	- Encoded size must stay below the configured limit (DataStore hard limit is 4,194,304 characters;
	  EggVerse budgets far less — see DATA_MODEL.md §8).
]]

local DataValidation = {}

DataValidation.MAX_DEPTH = 16
DataValidation.DATASTORE_HARD_LIMIT = 4_194_304

local function encodeString(value: string): string
	local escaped = string.gsub(value, '[%c"\\]', function(char: string): string
		if char == '"' then
			return '\\"'
		elseif char == "\\" then
			return "\\\\"
		end
		return string.format("\\u%04x", string.byte(char))
	end)
	return '"' .. escaped .. '"'
end

-- Returns (ok, errorMessage?, encodedLength?)
function DataValidation.check(value: any): (boolean, string?, number?)
	local seen: { [any]: boolean } = {}
	local buffer: { string } = {}

	local function visit(node: any, path: string, depth: number): string?
		local kind = type(node)
		if node == nil then
			table.insert(buffer, "null")
		elseif kind == "boolean" then
			table.insert(buffer, tostring(node))
		elseif kind == "number" then
			if node ~= node or node == math.huge or node == -math.huge then
				return path .. ": non-finite number"
			end
			table.insert(buffer, tostring(node))
		elseif kind == "string" then
			if utf8.len(node) == nil then
				return path .. ": invalid utf8 string"
			end
			table.insert(buffer, encodeString(node))
		elseif kind == "table" then
			if depth > DataValidation.MAX_DEPTH then
				return path .. ": nesting too deep"
			end
			if seen[node] then
				return path .. ": cyclic reference"
			end
			if getmetatable(node) ~= nil then
				return path .. ": table has a metatable"
			end
			seen[node] = true
			local count, hasNumberKeys, hasStringKeys = 0, false, false
			for key in node do
				count += 1
				if type(key) == "number" then
					hasNumberKeys = true
				elseif type(key) == "string" then
					hasStringKeys = true
				else
					return path .. ": unsupported key type " .. type(key)
				end
			end
			if hasNumberKeys and hasStringKeys then
				return path .. ": mixed array/dictionary table"
			end
			if hasNumberKeys then
				for index = 1, count do
					if node[index] == nil then
						return path .. ": sparse array"
					end
				end
				table.insert(buffer, "[")
				for index = 1, count do
					if index > 1 then
						table.insert(buffer, ",")
					end
					local err = visit(node[index], path .. "[" .. index .. "]", depth + 1)
					if err then
						return err
					end
				end
				table.insert(buffer, "]")
			else
				local keys = {}
				for key in node do
					table.insert(keys, key)
				end
				table.sort(keys)
				table.insert(buffer, "{")
				for index, key in keys do
					if index > 1 then
						table.insert(buffer, ",")
					end
					table.insert(buffer, encodeString(key) .. ":")
					local err = visit(node[key], path .. "." .. key, depth + 1)
					if err then
						return err
					end
				end
				table.insert(buffer, "}")
			end
			seen[node] = nil
		else
			return path .. ": unsupported type " .. kind
		end
		return nil
	end

	local err = visit(value, "$", 0)
	if err then
		return false, err, nil
	end
	local length = #table.concat(buffer)
	if length >= DataValidation.DATASTORE_HARD_LIMIT then
		return false, "value exceeds DataStore size limit", length
	end
	return true, nil, length
end

function DataValidation.deepCopy<T>(value: T): T
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for key, child in value :: any do
		copy[key] = DataValidation.deepCopy(child)
	end
	return copy :: any
end

return DataValidation
