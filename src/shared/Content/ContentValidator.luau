--!strict
--[[
	Validates content configuration against the Phase 1 design rules. Runs in automated tests
	(tests/specs/Content.spec.luau) and can be run at server start in non-production environments.

	Checks:
	- Unique IDs; every reference resolves (species -> ability, egg pools -> species, quests -> quests).
	- Species attribute sums match the rarity budget.
	- Every egg tier table (and variant) sums to exactly 100; tiers with weight have non-empty pools;
	  pooled species have the matching rarity.
	- Every species is obtainable (egg pool, starter, or collection reward).
	- Legendary species appear only in Glimmer/Guardian eggs (EGG_SYSTEM §5.1).
	- Quest prerequisites exist and form no cycle.
	- Two-Solution Rule (D-006): every main-path puzzle is solvable at rank 1 by species of at least
	  two different elements, and at least one solver is Common; P-01 must be solvable by every starter.
]]

local ContentTypes = require(script.Parent.Parent.Types.Content)

type SpeciesDefinition = ContentTypes.SpeciesDefinition
type AbilityDefinition = ContentTypes.AbilityDefinition
type EggDefinition = ContentTypes.EggDefinition
type InteractableDefinition = ContentTypes.InteractableDefinition
type PuzzleDefinition = ContentTypes.PuzzleDefinition
type QuestDefinition = ContentTypes.QuestDefinition

export type ContentBundle = {
	creatures: { list: { SpeciesDefinition }, attributeBudget: { [string]: number }, collectionRewardSpeciesId: string },
	abilities: { list: { AbilityDefinition } },
	eggs: {
		list: { EggDefinition },
		starterSpeciesIds: { string },
		verticalSlice: { [string]: ContentTypes.EggOverride }?,
	},
	world: { interactables: { InteractableDefinition }, puzzles: { PuzzleDefinition } },
	quests: { list: { QuestDefinition } },
}

local LEGENDARY_EGGS = { ["EGG-GLIMMER"] = true, ["EGG-GUARDIAN"] = true }

local ContentValidator = {}

local function indexById<T>(list: { T }, kind: string, errors: { string }): { [string]: T }
	local map: { [string]: T } = {}
	for _, item in list do
		local id = (item :: any).id
		if map[id] ~= nil then
			table.insert(errors, string.format("%s: duplicate id %s", kind, tostring(id)))
		end
		map[id] = item
	end
	return map
end

local function sumWeights(weights: { [string]: number }): number
	local total = 0
	for _, weight in weights do
		total += weight
	end
	return total
end

-- Returns species ids that can satisfy the interactable at the given rank.
function ContentValidator.solversFor(
	bundle: ContentBundle,
	interactable: InteractableDefinition,
	rank: number
): { string }
	local abilities: { [string]: AbilityDefinition } = {}
	for _, ability in bundle.abilities.list do
		abilities[ability.id] = ability
	end
	local solvers = {}
	for _, species in bundle.creatures.list do
		local ability = abilities[species.abilityId]
		if ability then
			local ok = interactable.acceptsAnyVerb == true
			if not ok then
				for _, requirement in interactable.accepts do
					if requirement.minRank <= rank and table.find(ability.verbs, requirement.verb) ~= nil then
						ok = true
						break
					end
				end
			end
			if ok then
				table.insert(solvers, species.id)
			end
		end
	end
	return solvers
end

function ContentValidator.validate(bundle: ContentBundle): { string }
	local errors: { string } = {}

	local species = indexById(bundle.creatures.list, "species", errors)
	local abilities = indexById(bundle.abilities.list, "ability", errors)
	local eggs = indexById(bundle.eggs.list, "egg", errors)
	local interactables = indexById(bundle.world.interactables, "interactable", errors)
	local quests = indexById(bundle.quests.list, "quest", errors)
	local _ = eggs

	-- Species
	for _, definition in bundle.creatures.list do
		if abilities[definition.abilityId] == nil then
			table.insert(errors, string.format("%s: unknown ability %s", definition.id, definition.abilityId))
		end
		local budget = bundle.creatures.attributeBudget[definition.rarity]
		local total = definition.base.power + definition.base.agility + definition.base.spirit
		if budget ~= total then
			table.insert(
				errors,
				string.format(
					"%s: attributes sum %d, %s budget is %s",
					definition.id,
					total,
					definition.rarity,
					tostring(budget)
				)
			)
		end
	end

	-- Eggs
	local obtainable: { [string]: boolean } = {}
	for _, egg in bundle.eggs.list do
		local tables: { [string]: { [string]: number } } = { base = egg.tierWeights :: any }
		local variants = egg.variants
		if variants then
			for variantName, weights in variants do
				tables[variantName] = weights :: any
			end
		end
		for tableName, weights in tables do
			local total = sumWeights(weights)
			if total ~= 100 then
				table.insert(
					errors,
					string.format("%s (%s): tier weights sum to %d, expected 100", egg.id, tableName, total)
				)
			end
			for rarity, weight in weights do
				if weight < 0 or weight ~= math.floor(weight) then
					table.insert(errors, string.format("%s (%s): invalid weight for %s", egg.id, tableName, rarity))
				end
				local pool = (egg.pools :: any)[rarity]
				if weight > 0 and (pool == nil or #pool == 0) then
					table.insert(
						errors,
						string.format("%s (%s): tier %s has weight but empty pool", egg.id, tableName, rarity)
					)
				end
			end
		end
		for rarity, pool in egg.pools :: any do
			for _, speciesId in pool do
				local definition = species[speciesId]
				if definition == nil then
					table.insert(errors, string.format("%s: pool references unknown species %s", egg.id, speciesId))
				else
					if definition.rarity ~= rarity then
						table.insert(
							errors,
							string.format("%s: %s is %s but pooled as %s", egg.id, speciesId, definition.rarity, rarity)
						)
					end
					if definition.rarity == "Legendary" and not LEGENDARY_EGGS[egg.id] then
						table.insert(
							errors,
							string.format("%s: legendary %s not allowed in this egg", egg.id, speciesId)
						)
					end
					obtainable[speciesId] = true
				end
			end
		end
	end
	-- Vertical slice overrides: same weight/pool rules, and every hatchable species must be able to
	-- solve each tutorial puzzle that requires all starters (no hatch can ever block P-01).
	local overrides: { [string]: ContentTypes.EggOverride } = bundle.eggs.verticalSlice or {}
	for eggId, override in overrides do
		if eggs[eggId] == nil then
			table.insert(errors, string.format("verticalSlice: unknown egg %s", eggId))
		end
		local total = sumWeights(override.tierWeights :: any)
		if total ~= 100 then
			table.insert(errors, string.format("verticalSlice %s: tier weights sum to %d, expected 100", eggId, total))
		end
		for rarity, weight in override.tierWeights :: any do
			local pool = (override.pools :: any)[rarity]
			if weight > 0 and (pool == nil or #pool == 0) then
				table.insert(
					errors,
					string.format("verticalSlice %s: tier %s has weight but empty pool", eggId, rarity)
				)
			end
		end
		for rarity, pool in override.pools :: any do
			for _, speciesId in pool do
				local definition = species[speciesId]
				if definition == nil or definition.rarity ~= rarity then
					table.insert(
						errors,
						string.format("verticalSlice %s: invalid species %s for %s", eggId, speciesId, rarity)
					)
				else
					for _, puzzle in bundle.world.puzzles do
						local interactable = interactables[puzzle.interactableId]
						if puzzle.requiresAllStarters and interactable ~= nil then
							local solvers = ContentValidator.solversFor(bundle, interactable, 1)
							if not table.find(solvers, speciesId) then
								table.insert(
									errors,
									string.format("verticalSlice %s: %s cannot solve %s", eggId, speciesId, puzzle.id)
								)
							end
						end
					end
				end
			end
		end
	end
	for _, starterId in bundle.eggs.starterSpeciesIds do
		local definition = species[starterId]
		if definition == nil or not definition.isStarter or definition.rarity ~= "Common" then
			table.insert(
				errors,
				string.format("starter %s must be an existing Common species marked isStarter", starterId)
			)
		end
		obtainable[starterId] = true
	end
	obtainable[bundle.creatures.collectionRewardSpeciesId] = true
	for _, definition in bundle.creatures.list do
		if not obtainable[definition.id] then
			table.insert(errors, string.format("%s: not obtainable from any source", definition.id))
		end
	end

	-- Two-Solution Rule
	for _, puzzle in bundle.world.puzzles do
		local interactable = interactables[puzzle.interactableId]
		if interactable == nil then
			table.insert(errors, string.format("%s: unknown interactable %s", puzzle.id, puzzle.interactableId))
			continue
		end
		local solvers = ContentValidator.solversFor(bundle, interactable, 1)
		if puzzle.mainPath then
			local elements: { [string]: boolean } = {}
			local elementCount = 0
			local hasCommon = false
			for _, speciesId in solvers do
				local definition = species[speciesId]
				if not elements[definition.element] then
					elements[definition.element] = true
					elementCount += 1
				end
				if definition.rarity == "Common" then
					hasCommon = true
				end
			end
			if elementCount < 2 then
				table.insert(
					errors,
					string.format("%s: main-path puzzle solvable by only %d element(s)", puzzle.id, elementCount)
				)
			end
			if not hasCommon then
				table.insert(errors, string.format("%s: main-path puzzle has no Common solver", puzzle.id))
			end
		elseif #solvers == 0 then
			table.insert(errors, string.format("%s: optional puzzle has no rank-1 solver", puzzle.id))
		end
		if puzzle.requiresAllStarters then
			for _, starterId in bundle.eggs.starterSpeciesIds do
				if table.find(solvers, starterId) == nil then
					table.insert(errors, string.format("%s: starter %s cannot solve it", puzzle.id, starterId))
				end
			end
		end
	end

	-- Quests
	for _, quest in bundle.quests.list do
		for _, prerequisite in quest.prerequisites do
			if quests[prerequisite] == nil then
				table.insert(errors, string.format("%s: unknown prerequisite %s", quest.id, prerequisite))
			end
		end
	end
	local state: { [string]: string } = {}
	local function visit(questId: string): boolean
		if state[questId] == "done" then
			return true
		elseif state[questId] == "visiting" then
			return false
		end
		state[questId] = "visiting"
		local quest = quests[questId]
		if quest then
			for _, prerequisite in quest.prerequisites do
				if quests[prerequisite] and not visit(prerequisite) then
					return false
				end
			end
		end
		state[questId] = "done"
		return true
	end
	for _, quest in bundle.quests.list do
		if not visit(quest.id) then
			table.insert(errors, "quests: prerequisite cycle involving " .. quest.id)
			break
		end
	end

	return errors
end

return ContentValidator
