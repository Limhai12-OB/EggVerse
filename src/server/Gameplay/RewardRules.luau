--!strict
--[[
	Puzzle rewards (GAME_ECONOMY §3.2; slice reward D-037). A reward can be claimed exactly once and
	only when the SERVER's personal puzzle state says the puzzle is solved — never because the
	player's character reached a position.
]]

local CosmeticRules = require(script.Parent.CosmeticRules)
local Economy = require(script.Parent.Economy)

local RewardRules = {}

export type Reward = { id: string, requiresPuzzleId: string, coins: number, cosmeticId: string? }

function RewardRules.claim(draft: any, reward: Reward, now: number, cosmeticsById: { [string]: any }): (boolean, any)
	local puzzle = draft.puzzles[reward.requiresPuzzleId]
	if puzzle == nil then
		return false, "PrerequisiteNotMet"
	end
	if puzzle.lastRewardAt > 0 then
		return false, "AlreadyClaimed"
	end
	local cosmeticId = reward.cosmeticId
	if cosmeticId ~= nil and cosmeticsById[cosmeticId] == nil then
		return false, "InternalError"
	end
	if reward.coins > 0 then
		local credited, code = Economy.credit(draft, reward.coins, "reward:" .. reward.id)
		if not credited then
			return false, code
		end
	end
	local unlocked = false
	if cosmeticId ~= nil then
		unlocked = CosmeticRules.unlock(draft, cosmeticId)
	end
	puzzle.lastRewardAt = now
	return true, { rewardId = reward.id, coins = reward.coins, cosmeticId = cosmeticId, cosmeticUnlocked = unlocked }
end

return RewardRules
