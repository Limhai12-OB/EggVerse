--!strict
--[[
	Ability validation and personal puzzle state (docs/06-architecture/ABILITY_FRAMEWORK.md §3–§7).

	Verbs decouple abilities from objects: the species' ability provides verbs, the interactable type
	`accepts` verbs at a minimum rank (= creature stage). Validation order is fixed so responses are
	predictable: ownership -> equipped -> verb/rank -> already solved -> cooldown -> range.
	All inputs are server state (distance is measured by the server from the character to the
	server-known target position). Pure; time is injected.
]]

local AbilityRules = {}

export type UseCheck = {
	creature: any?, -- profile creature instance (nil = not owned)
	equipped: boolean,
	species: any?,
	ability: any?,
	interactable: any?, -- content definition of the target's type (nil = unknown target)
	puzzleId: string?,
	solved: boolean,
	distance: number,
	slack: number,
	now: number,
	cooldownEndsAt: number?,
}

-- Cooldown = BaseCooldown × 100 / (100 + Agility) (CREATURE_SYSTEM §4).
function AbilityRules.cooldownSeconds(ability: any, species: any): number
	return ability.baseCooldownSeconds * 100 / (100 + species.base.agility)
end

-- Returns the first verb of `ability` accepted by `interactable` at `rank`, or nil.
function AbilityRules.acceptedVerb(ability: any, interactable: any, rank: number): string?
	if interactable.acceptsAnyVerb then
		return ability.verbs[1]
	end
	for _, verb in ability.verbs do
		for _, requirement in interactable.accepts do
			if requirement.verb == verb and rank >= requirement.minRank then
				return verb
			end
		end
	end
	return nil
end

function AbilityRules.validate(check: UseCheck): (boolean, any)
	if check.creature == nil then
		return false, "NotFound"
	end
	if not check.equipped then
		return false, "PrerequisiteNotMet"
	end
	if check.species == nil or check.ability == nil or check.interactable == nil then
		return false, "NotFound"
	end
	local verb = AbilityRules.acceptedVerb(check.ability, check.interactable, check.creature.stage)
	if verb == nil then
		return false, "PrerequisiteNotMet"
	end
	if check.solved then
		return false, "AlreadyClaimed"
	end
	if check.cooldownEndsAt ~= nil and check.now < check.cooldownEndsAt then
		return false, "OnCooldown"
	end
	if check.distance > check.ability.rangeStuds + check.slack then
		return false, "OutOfRange"
	end
	return true, verb
end

-- Records a successful puzzle solve on the draft (personal, persistent puzzle step).
function AbilityRules.applySolve(draft: any, puzzleId: string, instanceId: string, now: number): (boolean, any)
	local creature = draft.creatures[instanceId]
	if creature == nil then
		return false, "NotFound"
	end
	if draft.puzzles[puzzleId] ~= nil then
		return false, "AlreadyClaimed"
	end
	draft.puzzles[puzzleId] = { solvedAt = now, lastRewardAt = 0 }
	creature.abilityUses += 1
	draft.stats.abilitiesUsed = (draft.stats.abilitiesUsed or 0) + 1
	draft.stats.puzzlesSolved = (draft.stats.puzzlesSolved or 0) + 1
	return true, "Cleared"
end

return AbilityRules
