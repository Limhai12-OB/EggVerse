--!strict
--[[
	Egg inventory (counts per egg type, ADR-0005) and capacity checks (DATA_MODEL §4).
	Pure draft operations; check-then-apply.
]]

local ProfileSchema = require(script.Parent.Parent.Persistence.ProfileSchema)

local Inventory = {}

local function validCount(count: any): boolean
	return type(count) == "number"
		and count == math.floor(count)
		and count >= 1
		and count <= ProfileSchema.limits.maxEggs
end

function Inventory.eggTotal(data: any): number
	local total = 0
	for _, count in data.eggs do
		total += count
	end
	return total
end

function Inventory.eggCount(data: any, eggTypeId: string): number
	return data.eggs[eggTypeId] or 0
end

function Inventory.hasEggSpace(data: any, count: number): boolean
	return Inventory.eggTotal(data) + count <= ProfileSchema.limits.maxEggs
end

function Inventory.creatureCount(data: any): number
	local count = 0
	for _ in data.creatures do
		count += 1
	end
	return count
end

function Inventory.hasCreatureSpace(data: any, count: number): boolean
	return Inventory.creatureCount(data) + count <= ProfileSchema.limits.maxCreatures
end

-- knownEggTypes: set of valid egg ids from content.
function Inventory.addEggs(draft: any, eggTypeId: string, count: any, knownEggTypes: { [string]: any }): (boolean, any)
	if knownEggTypes[eggTypeId] == nil then
		return false, "NotFound"
	end
	if not validCount(count) then
		return false, "InvalidPayload"
	end
	if not Inventory.hasEggSpace(draft, count) then
		return false, "InventoryFull"
	end
	draft.eggs[eggTypeId] = (draft.eggs[eggTypeId] or 0) + count
	return true, draft.eggs[eggTypeId]
end

function Inventory.removeEggs(draft: any, eggTypeId: string, count: any): (boolean, any)
	if not validCount(count) then
		return false, "InvalidPayload"
	end
	local owned = draft.eggs[eggTypeId] or 0
	if owned < count then
		return false, "InsufficientFunds"
	end
	local remaining = owned - count
	draft.eggs[eggTypeId] = if remaining > 0 then remaining else nil
	return true, remaining
end

return Inventory
