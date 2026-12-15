--[[
	Minimal Roblox module-loading shim for running EggVerse source under Lune.

	It reads default.project.json and exposes a fake DataModel whose folders/modules map to the
	source files exactly as Rojo maps them:
		Name.luau        -> ModuleScript "Name"
		Name.server.luau -> Script "Name"
		Name.client.luau -> LocalScript "Name"
		directory        -> Folder

	Supported: game:GetService, instance indexing, FindFirstChild, WaitForChild, GetChildren, IsA,
	GetFullName, and require(ModuleScript). Engine behaviour (Instance.new, RemoteEvents, Players,
	DataStores) is NOT emulated — only pure modules are unit-tested here (see TESTING_STRATEGY.md).
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local task = require("@lune/task")

local RobloxShim = {}

local function join(a, b)
	if a == "" then
		return b
	end
	return a .. "/" .. b
end

function RobloxShim.new(projectRoot)
	local project = serde.decode("json", fs.readFile(join(projectRoot, "default.project.json")))
	local moduleCache = {}
	local loading = {}

	local Instance = {}
	Instance.__index = function(self, key)
		local method = Instance[key]
		if method ~= nil then
			return method
		end
		local child = self:FindFirstChild(key)
		if child == nil then
			error(string.format("%s is not a valid member of %s", tostring(key), self:GetFullName()), 2)
		end
		return child
	end
	Instance.__tostring = function(self)
		return rawget(self, "Name")
	end

	local function newInstance(name, className, parent, path, explicitChildren)
		return setmetatable({
			Name = name,
			ClassName = className,
			Parent = parent,
			_path = path, -- filesystem path (dir or file) or nil
			_explicit = explicitChildren, -- project-defined children (services)
			_children = nil,
		}, Instance)
	end

	local function classifyFile(fileName)
		local base = string.match(fileName, "^(.+)%.server%.luau$")
		if base then
			return base, "Script"
		end
		base = string.match(fileName, "^(.+)%.client%.luau$")
		if base then
			return base, "LocalScript"
		end
		base = string.match(fileName, "^(.+)%.luau$")
		if base then
			return base, "ModuleScript"
		end
		return nil, nil
	end

	local function loadChildren(self)
		local children = rawget(self, "_children")
		if children then
			return children
		end
		children = {}
		local explicit = rawget(self, "_explicit")
		if explicit then
			for name, node in explicit do
				children[name] = node
			end
		end
		local path = rawget(self, "_path")
		if path and fs.isDir(path) then
			for _, entry in fs.readDir(path) do
				local full = join(path, entry)
				if fs.isDir(full) then
					children[entry] = newInstance(entry, "Folder", self, full, nil)
				else
					local name, className = classifyFile(entry)
					if name then
						children[name] = newInstance(name, className, self, full, nil)
					end
				end
			end
		end
		rawset(self, "_children", children)
		return children
	end

	function Instance.FindFirstChild(self, name)
		return loadChildren(self)[name]
	end

	function Instance.WaitForChild(self, name)
		local child = self:FindFirstChild(name)
		if child == nil then
			error("WaitForChild would wait forever in tests: " .. name, 2)
		end
		return child
	end

	function Instance.GetChildren(self)
		local list = {}
		for _, child in loadChildren(self) do
			table.insert(list, child)
		end
		table.sort(list, function(a, b)
			return a.Name < b.Name
		end)
		return list
	end

	function Instance.IsA(self, className)
		return rawget(self, "ClassName") == className
			or (className == "LuaSourceContainer" and string.find(rawget(self, "ClassName"), "Script") ~= nil)
	end

	function Instance.GetFullName(self)
		local parts = {}
		local node = self
		while node ~= nil and rawget(node, "ClassName") ~= "DataModel" do
			table.insert(parts, 1, rawget(node, "Name"))
			node = rawget(node, "Parent")
		end
		return table.concat(parts, ".")
	end

	function Instance.GetAttribute(_self, _name)
		return nil
	end

	-- Build the DataModel from the project tree.
	local function buildNode(name, node, parent)
		local className = node["$className"] or (node["$path"] and "Folder") or name
		local instance =
			newInstance(name, className, parent, node["$path"] and join(projectRoot, node["$path"]) or nil, {})
		local explicit = rawget(instance, "_explicit")
		for childName, childNode in node do
			if string.sub(childName, 1, 1) ~= "$" then
				explicit[childName] = buildNode(childName, childNode, instance)
			end
		end
		return instance
	end

	local game = buildNode("game", project.tree, nil)
	rawset(game, "ClassName", "DataModel")

	-- Lune file APIs yield, and yielding inside the __index metamethod is not allowed.
	-- Eagerly load the whole tree (and module sources) here, outside any metamethod.
	local function preload(node)
		for _, child in loadChildren(node) do
			if rawget(child, "ClassName") == "ModuleScript" then
				rawset(child, "_source", fs.readFile(rawget(child, "_path")))
			end
			preload(child)
		end
	end
	preload(game)

	function game.GetService(self, serviceName)
		local service = self:FindFirstChild(serviceName)
		if service == nil then
			service = newInstance(serviceName, serviceName, self, nil, {})
			loadChildren(self)[serviceName] = service
		end
		return service
	end

	local shimRequire
	shimRequire = function(target)
		if type(target) == "string" then
			-- Allow Lune built-ins for test helpers only.
			return require(target)
		end
		assert(
			type(target) == "table" and rawget(target, "ClassName") == "ModuleScript",
			"require expects a ModuleScript"
		)
		local path = rawget(target, "_path")
		local cached = moduleCache[path]
		if cached ~= nil then
			return cached.value
		end
		if loading[path] then
			error("Cyclic require detected: " .. path, 2)
		end
		loading[path] = true
		local chunk = luau.load(rawget(target, "_source") or fs.readFile(path), {
			debugName = path,
			environment = {
				script = target,
				require = shimRequire,
				game = game,
				task = task,
			},
		})
		local value = chunk()
		loading[path] = nil
		moduleCache[path] = { value = value }
		return value
	end

	local shim = {
		game = game,
		require = shimRequire,
	}

	-- Resolve "ReplicatedStorage/Shared/Util/Logger" to an instance and require it.
	function shim.module(instancePath)
		local node = game
		for segment in string.gmatch(instancePath, "[^/]+") do
			if node == game then
				node = game:GetService(segment)
			else
				node = node:FindFirstChild(segment)
			end
			if node == nil then
				error("No instance at " .. instancePath, 2)
			end
		end
		return shimRequire(node)
	end

	-- Every ModuleScript under a root, for load smoke tests.
	function shim.listModules(instancePath)
		local root = game
		for segment in string.gmatch(instancePath, "[^/]+") do
			root = if root == game then game:GetService(segment) else root:FindFirstChild(segment)
		end
		local found = {}
		local function walk(node, prefix)
			for _, child in node:GetChildren() do
				local childPath = prefix .. "/" .. child.Name
				if child.ClassName == "ModuleScript" then
					table.insert(found, childPath)
				end
				walk(child, childPath)
			end
		end
		walk(root, instancePath)
		return found
	end

	return shim
end

return RobloxShim
