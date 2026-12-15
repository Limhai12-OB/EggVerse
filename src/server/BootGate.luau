--!strict
--[[
	Boot gate: decisions that must hold before the server may report itself ready.
	Pure functions (no engine calls) so they are unit-tested under Lune (tests/specs/Boot.spec.luau).

	Rules (docs/06-architecture/SERVER_ARCHITECTURE.md §3):
	- Invalid critical content aborts the boot in every environment. A validator that throws counts as invalid.
	- Readiness is granted only when every service initialized and no start() failed.
]]

export type Verdict = {
	ok: boolean,
	problems: { string },
}

local BootGate = {}

-- Runs the content validator defensively. Never throws.
function BootGate.checkContent(validate: (bundle: any) -> { string }, bundle: any): Verdict
	local ok, result = pcall(validate, bundle)
	if not ok then
		return { ok = false, problems = { "content validator crashed: " .. tostring(result) } }
	end
	if type(result) ~= "table" then
		return { ok = false, problems = { "content validator returned a non-table result" } }
	end
	local problems = table.clone(result)
	return { ok = #problems == 0, problems = problems }
end

-- Decides readiness from a Lifecycle report.
function BootGate.checkLifecycle(report: {
	order: { string },
	initialized: { string },
	startFailures: { [string]: string },
}): Verdict
	local problems = {}
	if #report.initialized ~= #report.order then
		table.insert(problems, "not every service initialized")
	end
	local failed = {}
	for name in report.startFailures do
		table.insert(failed, name)
	end
	table.sort(failed)
	for _, name in failed do
		table.insert(problems, string.format("start failed for '%s': %s", name, report.startFailures[name]))
	end
	return { ok = #problems == 0, problems = problems }
end

-- Short, single-line message for logs / the dev boot-error attribute.
function BootGate.summarize(stage: string, verdict: Verdict, maxItems: number?): string
	local limit = maxItems or 3
	local shown = {}
	for index, problem in verdict.problems do
		if index > limit then
			break
		end
		table.insert(shown, problem)
	end
	local more = #verdict.problems - #shown
	local suffix = if more > 0 then string.format(" (+%d more)", more) else ""
	return string.format("%s failed (%d problem(s)): %s%s", stage, #verdict.problems, table.concat(shown, "; "), suffix)
end

return BootGate
