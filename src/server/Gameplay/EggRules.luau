--!strict
--[[
	Egg collection transaction (NETWORK_CONTRACTS §6.2). Runs inside one mutation: adds the egg and
	the collection Coins together, or nothing at all.
]]

local Economy = require(script.Parent.Economy)
local Inventory = require(script.Parent.Inventory)

local EggRules = {}

function EggRules.collect(
	draft: any,
	eggTypeId: string,
	coins: number,
	knownEggTypes: { [string]: any }
): (boolean, any)
	if knownEggTypes[eggTypeId] == nil then
		return false, "NotFound"
	end
	if not Inventory.hasEggSpace(draft, 1) then
		return false, "InventoryFull"
	end
	local added, count = Inventory.addEggs(draft, eggTypeId, 1, knownEggTypes)
	if not added then
		return false, count
	end
	if coins > 0 then
		local credited, code = Economy.credit(draft, coins, "eggCollected")
		if not credited then
			return false, code
		end
	end
	draft.stats.eggsCollected = (draft.stats.eggsCollected or 0) + 1
	return true, { eggTypeId = eggTypeId, eggCount = count, newTotal = Inventory.eggTotal(draft), coins = coins }
end

return EggRules
