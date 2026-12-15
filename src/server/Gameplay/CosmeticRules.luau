--!strict
--[[
	Cosmetic ownership and per-creature equipment (COSMETIC_SYSTEM, DATA_MODEL §5).
	Visual only: nothing here touches stats, cooldowns or rewards (D-010).
]]

local CosmeticRules = {}

local SLOT_FIELDS: { [string]: string } = { Aura = "aura" }

function CosmeticRules.owns(data: any, cosmeticId: string): boolean
	return data.cosmetics.owned[cosmeticId] == true
end

-- Returns true if newly unlocked.
function CosmeticRules.unlock(draft: any, cosmeticId: string): boolean
	if draft.cosmetics.owned[cosmeticId] then
		return false
	end
	draft.cosmetics.owned[cosmeticId] = true
	return true
end

-- cosmeticId nil = remove the cosmetic from that slot.
function CosmeticRules.equip(
	draft: any,
	instanceId: string,
	slot: string,
	cosmeticId: string?,
	cosmeticsById: { [string]: any }
): (boolean, any)
	local creature = draft.creatures[instanceId]
	if creature == nil then
		return false, "NotFound"
	end
	local field = SLOT_FIELDS[slot]
	if field == nil then
		return false, "InvalidPayload"
	end
	if cosmeticId == nil then
		if creature.cosmetics[field] == nil then
			return false, "Conflict"
		end
		creature.cosmetics[field] = nil
		return true, { instanceId = instanceId, slot = slot }
	end
	local definition = cosmeticsById[cosmeticId]
	if definition == nil then
		return false, "NotFound"
	end
	if definition.slot ~= slot then
		return false, "InvalidPayload"
	end
	if not CosmeticRules.owns(draft, cosmeticId) then
		return false, "Unauthorized"
	end
	if creature.cosmetics[field] == cosmeticId then
		return false, "Conflict"
	end
	creature.cosmetics[field] = cosmeticId
	return true, { instanceId = instanceId, slot = slot, cosmeticId = cosmeticId }
end

return CosmeticRules
