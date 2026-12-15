--!strict
--[[
	Deterministic module lifecycle for server services and client controllers.

	Rules (see docs/06-architecture/SERVER_ARCHITECTURE.md §3):
	1. Modules declare `name` and optional `dependencies` (names of other modules).
	2. Order = stable topological sort: dependencies first, ties broken by registration order.
	3. Phase "init" runs synchronously for every module in order. Init must not yield and must not
	   call into other modules' runtime behaviour except registering handlers. Any init error aborts boot.
	4. Phase "start" runs after every init succeeded, in the same order. Each start is spawned so a
	   yielding start cannot block the others; start errors are logged and reported, not fatal.
	5. Unknown dependencies and cycles are configuration errors and abort boot before any init runs.
]]

local Logger = require(script.Parent.Logger)

export type Module = {
	name: string,
	dependencies: { string }?,
	init: ((self: any, context: any) -> ())?,
	start: ((self: any, context: any) -> ())?,
}

export type Report = {
	order: { string },
	initialized: { string },
	startInvoked: { string },
	startFailures: { [string]: string },
}

export type Options = {
	spawn: ((callback: () -> ()) -> ())?,
	logger: Logger.Logger?,
}

local Lifecycle = {}

function Lifecycle.resolveOrder(modules: { Module }): { Module }
	local byName: { [string]: Module } = {}
	for index, module in modules do
		if type(module) ~= "table" or type(module.name) ~= "string" or module.name == "" then
			error(string.format("Lifecycle: module at position %d has no valid name", index), 2)
		end
		if byName[module.name] then
			error(string.format("Lifecycle: duplicate module name '%s'", module.name), 2)
		end
		byName[module.name] = module
	end

	local ordered: { Module } = {}
	local state: { [string]: "visiting" | "done" } = {}

	local function visit(module: Module, path: { string })
		local current = state[module.name]
		if current == "done" then
			return
		elseif current == "visiting" then
			table.insert(path, module.name)
			error("Lifecycle: dependency cycle detected: " .. table.concat(path, " -> "), 0)
		end
		state[module.name] = "visiting"
		table.insert(path, module.name)
		local dependencies: { string } = module.dependencies or {}
		for _, dependencyName in dependencies do
			local dependency = byName[dependencyName]
			if dependency == nil then
				error(
					string.format("Lifecycle: module '%s' depends on unknown module '%s'", module.name, dependencyName),
					0
				)
			end
			visit(dependency, path)
		end
		table.remove(path)
		state[module.name] = "done"
		table.insert(ordered, module)
	end

	for _, module in modules do
		visit(module, {})
	end
	return ordered
end

function Lifecycle.run(modules: { Module }, context: any, options: Options?): Report
	local opts: Options = options or {}
	local spawn = opts.spawn or function(callback: () -> ())
		task.spawn(callback)
	end
	local logger = opts.logger

	local ordered = Lifecycle.resolveOrder(modules)
	local report: Report = {
		order = {},
		initialized = {},
		startInvoked = {},
		startFailures = {},
	}
	for _, module in ordered do
		table.insert(report.order, module.name)
	end

	for _, module in ordered do
		local init = module.init
		if init then
			local ok, err = pcall(init :: any, module, context)
			if not ok then
				error(string.format("Lifecycle: init failed for '%s': %s", module.name, tostring(err)), 0)
			end
		end
		table.insert(report.initialized, module.name)
		if logger then
			logger:debug("Initialized", { module = module.name })
		end
	end

	for _, module in ordered do
		local start = module.start
		if start then
			table.insert(report.startInvoked, module.name)
			spawn(function()
				local ok, err = pcall(start :: any, module, context)
				if not ok then
					report.startFailures[module.name] = tostring(err)
					if logger then
						logger:error("Start failed", { module = module.name, err = tostring(err) })
					end
				end
			end)
		end
	end

	return report
end

return Lifecycle
