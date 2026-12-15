--!strict
--[[
	Public egg odds math (EGG_SYSTEM §5). Shared so the Hatchery UI shows exactly the probabilities
	the server rolls with (server: src/server/Gameplay/HatchRules.luau uses the same function).
	Within a tier, undiscovered species weigh `newWeight`, discovered ones `knownWeight`.
]]

export type RollTable = {
	tierWeights: { [string]: number },
	pools: { [string]: { string } },
}

local EggOdds = {}

function EggOdds.rollTableFor(egg: any, override: any?): RollTable
	if override ~= nil then
		return { tierWeights = override.tierWeights, pools = override.pools }
	end
	return { tierWeights = egg.tierWeights, pools = egg.pools }
end

function EggOdds.speciesOdds(
	rollTable: RollTable,
	discovered: { [string]: any },
	newWeight: number,
	knownWeight: number
): { [string]: number }
	local odds: { [string]: number } = {}
	local tierTotal = 0
	for _, weight in rollTable.tierWeights do
		tierTotal += weight
	end
	if tierTotal <= 0 then
		return odds
	end
	for rarity, tierWeight in rollTable.tierWeights do
		local pool: { string } = rollTable.pools[rarity] or {}
		local poolTotal = 0
		for _, speciesId in pool do
			poolTotal += if discovered[speciesId] == nil then newWeight else knownWeight
		end
		for _, speciesId in pool do
			local weight = if discovered[speciesId] == nil then newWeight else knownWeight
			odds[speciesId] = (odds[speciesId] or 0) + (tierWeight / tierTotal) * (weight / poolTotal)
		end
	end
	return odds
end

return EggOdds
