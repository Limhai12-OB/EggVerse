--!strict
--[[
	First-session guidance (GREEN_VALLEY §6, PLAYER_JOURNEY): the current objective is DERIVED from
	the authoritative PlayerState, so it is always correct after rejoin and needs no extra storage.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local State = require(ReplicatedStorage.Shared.Types.State)

export type Objective = "collect" | "hatch" | "equip" | "puzzle" | "chest" | "cosmetic" | "done"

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

return Objectives
