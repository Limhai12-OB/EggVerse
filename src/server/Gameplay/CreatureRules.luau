--!strict
--[[
	Creature instances, collection index and equipment (DATA_MODEL §5, CREATURE_SYSTEM).
	Pure draft operations; ids and time are injected. Evolution is NOT implemented (stage stays 1),
	but every field evolution needs (level, xp, stage, abilityUses) is created and preserved.
]]

local Inventory = require(script.Parent.Inventory)

export type NewCreature = {
	id: string,
	speciesId: string,
	now: number,
	source: string,
}

local CreatureRules = {}

function CreatureRules.create(draft: any, spec: NewCreature, speciesById: { [string]: any }): (boolean, any)
	if speciesById[spec.speciesId] == nil then
		return false, "NotFound"
	end
	if draft.creatures[spec.id] ~= nil then
		return false, "Conflict"
	end
	if not Inventory.hasCreatureSpace(draft, 1) then
		return false, "InventoryFull"
	end
	local creature = {
		id = spec.id,
		speciesId = spec.speciesId,
		level = 1,
		xp = 0,
		stage = 1,
		abilityUses = 0,
		cosmetics = {},
		favorite = false,
		obtainedAt = spec.now,
		source = spec.source,
	}
	draft.creatures[spec.id] = creature
	return true, creature
end

-- Updates the Creature Index; returns true when the species is newly discovered.
function CreatureRules.recordIndex(draft: any, speciesId: string, stage: number, now: number): boolean
	local entry = draft.index[speciesId]
	if entry == nil then
		draft.index[speciesId] = { firstObtainedAt = now, hatchedCount = 1, highestStage = stage }
		return true
	end
	entry.hatchedCount += 1
	entry.highestStage = math.max(entry.highestStage, stage)
	return false
end

function CreatureRules.isEquipped(data: any, instanceId: string): boolean
	return table.find(data.equipped, instanceId) ~= nil
end

function CreatureRules.firstEquipped(data: any): any?
	local instanceId = data.equipped[1]
	return if instanceId then data.creatures[instanceId] else nil
end

-- Equips an owned creature. When all `maxEquipped` slots are full, the oldest equipped creature is
-- replaced (the slice uses one slot, so equipping swaps the follower).
function CreatureRules.equip(draft: any, instanceId: string, maxEquipped: number): (boolean, any)
	if draft.creatures[instanceId] == nil then
		return false, "NotFound"
	end
	if CreatureRules.isEquipped(draft, instanceId) then
		return false, "Conflict"
	end
	while #draft.equipped >= maxEquipped do
		table.remove(draft.equipped, 1)
	end
	table.insert(draft.equipped, instanceId)
	return true, table.clone(draft.equipped)
end

function CreatureRules.unequip(draft: any, instanceId: string): (boolean, any)
	local index = table.find(draft.equipped, instanceId)
	if index == nil then
		return false, if draft.creatures[instanceId] == nil then "NotFound" else "Conflict"
	end
	table.remove(draft.equipped, index)
	return true, table.clone(draft.equipped)
end

return CreatureRules
