--!strict
--[[
	HudViewModel — pure functions from the authoritative PlayerState projection to what the HUD shows.
	No Instances, no Roblox APIs (unit-tested under Lune). UI components only render these values,
	so a redesigned HUD (Figma milestone) can reuse every rule here unchanged.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ContentIndex = require(ReplicatedStorage.Shared.Content.ContentIndex)
local EggOdds = require(ReplicatedStorage.Shared.Content.EggOdds)
local State = require(ReplicatedStorage.Shared.Types.State)

local HudViewModel = {}

HudViewModel.MEADOW_EGG = "EGG-MEADOW"

export type AbilityView = {
	enabled: boolean,
	reason: "noCreature" | "cooldown" | "ready",
	abilityId: string?,
	name: string?,
	element: string?,
	remaining: number, -- seconds of cooldown left (0 when ready)
}

export type OddsLine = { speciesId: string, name: string, percent: number }

export type HatchView = {
	eggTypeId: string,
	eggName: string,
	count: number,
	canHatch: boolean,
	odds: { OddsLine },
}

function HudViewModel.equipped(state: State.PlayerState): State.CreatureView?
	local id = state.equipped[1]
	if id == nil then
		return nil
	end
	for _, creature in state.creatures do
		if creature.id == id then
			return creature
		end
	end
	return nil
end

function HudViewModel.ability(state: State.PlayerState, now: number, cooldownEndsAt: number): AbilityView
	local creature = HudViewModel.equipped(state)
	local species = if creature then ContentIndex.species[creature.speciesId] else nil
	local ability = if species then ContentIndex.abilities[species.abilityId] else nil
	if creature == nil or species == nil or ability == nil then
		return { enabled = false, reason = "noCreature", remaining = 0 }
	end
	local remaining = math.max(0, cooldownEndsAt - now)
	return {
		enabled = remaining <= 0,
		reason = if remaining > 0 then "cooldown" else "ready",
		abilityId = ability.id,
		name = ability.name,
		element = species.element,
		remaining = remaining,
	}
end

-- Public odds the player sees; same function the server rolls with (EggOdds), so they match.
function HudViewModel.hatch(state: State.PlayerState, eggTypeId: string): HatchView
	local egg = ContentIndex.eggs[eggTypeId]
	local count = state.eggs[eggTypeId] or 0
	local discovered: { [string]: boolean } = {}
	for _, creature in state.creatures do
		discovered[creature.speciesId] = true
	end
	local lines: { OddsLine } = {}
	if egg then
		local odds = EggOdds.speciesOdds(
			EggOdds.rollTableFor(egg, ContentIndex.eggOverrides[eggTypeId]),
			discovered,
			ContentIndex.newSpeciesWeight,
			ContentIndex.knownSpeciesWeight
		)
		for speciesId, chance in odds do
			local species = ContentIndex.species[speciesId]
			table.insert(lines, {
				speciesId = speciesId,
				name = if species then species.name else speciesId,
				percent = math.floor(chance * 1000 + 0.5) / 10,
			})
		end
	end
	table.sort(lines, function(a: OddsLine, b: OddsLine)
		return a.speciesId < b.speciesId
	end)
	return {
		eggTypeId = eggTypeId,
		eggName = if egg then egg.name else eggTypeId,
		count = count,
		canHatch = count > 0,
		odds = lines,
	}
end

-- Distance label in metres (1 stud ≈ 0.28 m), rounded to whole metres, at least 1.
function HudViewModel.metres(studs: number): number
	return math.max(1, math.floor(studs * 0.28 + 0.5))
end

return HudViewModel
