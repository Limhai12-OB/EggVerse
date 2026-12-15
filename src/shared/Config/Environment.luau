--!strict
--[[
	Environment identification (pure; engine facts are passed in so this is unit-testable).

	Environments:
	- "Test"        : automated tests (Lune) — always in-memory persistence.
	- "Studio"      : Roblox Studio play-test — in-memory persistence unless the owner explicitly opts in.
	- "Development" : a live server of any place NOT listed in GameConfig.productionPlaceIds.
	- "Production"  : a live server of a listed production place.

	Safety rule: Studio can never resolve to the production DataStore scope (D-031 / ADR-0007).
]]

export type Name = "Test" | "Studio" | "Development" | "Production"
export type PersistenceMode = "Memory" | "DataStore"

export type Inputs = {
	isStudio: boolean,
	placeId: number,
	isTest: boolean?,
}

export type PersistencePlan = {
	mode: PersistenceMode,
	-- Suffix appended to DataStore names; isolates environments inside one experience.
	scope: string?,
}

local Environment = {}

function Environment.resolve(inputs: Inputs, productionPlaceIds: { number }): Name
	if inputs.isTest then
		return "Test"
	end
	if inputs.isStudio then
		return "Studio"
	end
	if table.find(productionPlaceIds, inputs.placeId) ~= nil then
		return "Production"
	end
	return "Development"
end

--[[
	studioDataStoreOptIn: true only when the owner deliberately set the server-side opt-in flag
	(see docs/07-engineering/ROBLOX_STUDIO_INTEGRATION.md §6). Even then Studio uses the "studio" scope.
]]
function Environment.persistencePlan(name: Name, studioDataStoreOptIn: boolean): PersistencePlan
	if name == "Test" then
		return { mode = "Memory" }
	elseif name == "Studio" then
		if studioDataStoreOptIn then
			return { mode = "DataStore", scope = "studio" }
		end
		return { mode = "Memory" }
	elseif name == "Development" then
		return { mode = "DataStore", scope = "dev" }
	end
	return { mode = "DataStore", scope = "prod" }
end

function Environment.isLive(name: Name): boolean
	return name == "Development" or name == "Production"
end

function Environment.showsDeveloperUi(name: Name): boolean
	return name ~= "Production"
end

return Environment
