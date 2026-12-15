--!strict
--[[
	Forward-only profile schema migrations (docs/06-architecture/DATA_MODEL.md §9).

	- Each step migrates exactly version N -> N+1 and must be a pure function of the data.
	- Data written by a NEWER schema than this server understands is refused (never downgraded or
	  overwritten): the player is asked to rejoin so they land on an updated server.
	- Steps must not delete player-owned items; renamed fields are copied, then removed.
]]

export type Step = (data: any) -> any
export type Registry = { [number]: Step } -- key = fromVersion

export type Outcome = "UpToDate" | "Migrated" | "TooNew" | "MissingStep" | "StepFailed"

local Migrations = {}

-- Registry of production migrations. Empty while the schema is at version 1.
Migrations.registry = {} :: Registry

function Migrations.run(
	data: any,
	fromVersion: number,
	targetVersion: number,
	registry: Registry?
): (Outcome, any, string?)
	local steps = registry or Migrations.registry
	if fromVersion > targetVersion then
		return "TooNew",
			data,
			string.format("data version %d is newer than server version %d", fromVersion, targetVersion)
	end
	if fromVersion == targetVersion then
		return "UpToDate", data, nil
	end
	local current = data
	for version = fromVersion, targetVersion - 1 do
		local step = steps[version]
		if step == nil then
			return "MissingStep", data, string.format("no migration from version %d", version)
		end
		local ok, result = pcall(step, current)
		if not ok or result == nil then
			return "StepFailed",
				data,
				string.format("migration %d->%d failed: %s", version, version + 1, tostring(result))
		end
		current = result
	end
	return "Migrated", current, nil
end

return Migrations
