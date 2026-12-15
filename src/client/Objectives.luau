--!strict
--[[
	First-session guidance (GREEN_VALLEY §6, PLAYER_JOURNEY): the current objective is DERIVED from
	the authoritative PlayerState, so it is always correct after rejoin and needs no extra storage.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ContentIndex = require(ReplicatedStorage.Shared.Content.ContentIndex)
local State = require(ReplicatedStorage.Shared.Types.State)

export type Objective = "collect" | "hatch" | "equip" | "puzzle" | "chest" | "cosmetic" | "done"

-- What the guidance UI needs for one objective: the text key + params, whether a world marker
-- is shown (and its label key), and which HUD control to highlight.
export type Guidance = {
	objective: Objective,
	textKey: string,
	params: { [string]: any },
	marker: string?, -- localization key for the world marker label, nil = no world target
	highlight: ("creatures" | "ability")?,
}

local Objectives = {}

Objectives.PUZZLE_ID = "P-01"
Objectives.AURA_ID = "CSM-011"

function Objectives.current(state: State.PlayerState): Objective
	local puzzle = state.puzzles[Objectives.PUZZLE_ID]
	if #state.creatures == 0 then
		return if state.eggTotal > 0 then "hatch" else "collect"
	end
	if #state.equipped == 0 then
		return "equip"
	end
	if puzzle == nil then
		return "puzzle"
	end
	if not puzzle.rewardClaimed then
		return "chest"
	end
	if table.find(state.cosmeticsOwned, Objectives.AURA_ID) then
		for _, creature in state.creatures do
			if creature.aura == Objectives.AURA_ID then
				return "done"
			end
		end
		return "cosmetic"
	end
	return "done"
end

local function equippedAbilityName(state: State.PlayerState): string
	local id = state.equipped[1]
	for _, creature in state.creatures do
		if creature.id == id then
			local species = ContentIndex.species[creature.speciesId]
			local ability = if species then ContentIndex.abilities[species.abilityId] else nil
			if ability then
				return ability.name
			end
		end
	end
	return ""
end

function Objectives.describe(state: State.PlayerState): Guidance
	local objective = Objectives.current(state)
	local guidance: Guidance = {
		objective = objective :: Objective,
		textKey = "objective." .. objective,
		params = {} :: { [string]: any },
		marker = nil :: string?,
		highlight = nil :: ("creatures" | "ability")?,
	}
	if objective == "collect" or objective == "hatch" or objective == "chest" then
		guidance.marker = "marker." .. objective
	elseif objective == "puzzle" then
		guidance.marker = "marker.puzzle"
		guidance.params = { ability = equippedAbilityName(state) }
		guidance.highlight = "ability"
	elseif objective == "equip" or objective == "cosmetic" then
		guidance.highlight = "creatures"
	end
	return guidance
end

return Objectives
