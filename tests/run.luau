--[[
	Test runner: `lune run tests/run.luau` from the repository root.
	Discovers tests/specs/*.spec.luau. Each spec returns function(t, shim).
	Exits with code 1 if any test fails.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

local RobloxShim = require("./lib/RobloxShim")
local TestKit = require("./lib/TestKit")

local filter = process.args[1]

local specFiles = {}
for _, entry in fs.readDir("tests/specs") do
	if string.match(entry, "%.spec%.luau$") and (filter == nil or string.find(entry, filter, 1, true)) then
		table.insert(specFiles, entry)
	end
end
table.sort(specFiles)

local passed, failed = 0, 0
local failures = {}

for _, fileName in specFiles do
	local specName = string.gsub(fileName, "%.luau$", "")
	local spec = require("./specs/" .. specName)
	local suite = TestKit.newSuite()
	-- Fresh shim (and module cache) per spec file so module-level state cannot leak between files.
	local shim = RobloxShim.new(".")
	local ok, err = pcall(spec, suite, shim)
	if not ok then
		table.insert(suite.results, { name = specName .. " (load)", ok = false, err = err })
	end
	for _, result in suite.results do
		if result.ok then
			passed += 1
		else
			failed += 1
			table.insert(failures, result)
		end
	end
	print(string.format("%-28s %d test(s)", specName, #suite.results))
end

for _, failure in failures do
	print("FAIL  " .. failure.name)
	print("      " .. tostring(failure.err))
end

print(string.format("\n%d passed, %d failed, %d spec file(s)", passed, failed, #specFiles))
if failed > 0 or #specFiles == 0 then
	process.exit(1)
end
