--!strict
--[[
	Hatching (docs/02-game-design/EGG_SYSTEM.md §5, SERVER_ARCHITECTURE §5).

	Two-step roll, entirely server-side:
	1. Tier by the egg's public integer tier weights (sum 100).
	2. Species within the tier: weight `newSpeciesWeight` for species not yet in the player's index,
	   `knownSpeciesWeight` otherwise (provisional new-species bias, EGG_SYSTEM §5).

	`hatch` performs the whole transaction on a draft inside ONE mutation: check ownership and
	capacity first, then consume the egg, roll, create the creature, update index and stats.
	There is no state in which an egg is consumed without a creature being created.

	Randomness is injected (`nextInteger(min, max)` inclusive) so tests are deterministic.
	Hatch Luck (pity) and auto-convert are out of slice scope (VERTICAL_SLICE_PLAN §4).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EggOdds = require(ReplicatedStorage.Shared.Content.EggOdds)

local CreatureRules = require(script.Parent.CreatureRules)
local Inventory = require(script.Parent.Inventory)

export type NextInteger = (min: number, max: number) -> number

export type RollTable = EggOdds.RollTable

export type HatchContext = {
	eggTypeId: string,
	rollTable: RollTable,
	nextInteger: NextInteger,
	newId: () -> string,
	now: number,
	speciesById: { [string]: any },
	newSpeciesWeight: number,
	knownSpeciesWeight: number,
}

export type HatchResult = {
	instanceId: string,
	speciesId: string,
	rarity: string,
	isNew: boolean,
	eggsRemaining: number,
}

local HatchRules = {}

-- Deterministic iteration order for weighted picks.
HatchRules.RARITY_ORDER = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical", "Secret" }

-- Picks the vertical-slice override when present, else the egg's own table.
HatchRules.rollTableFor = EggOdds.rollTableFor

local function weightedPick(entries: { { key: string, weight: number } }, nextInteger: NextInteger): string?
	local total = 0
	for _, entry in entries do
		total += entry.weight
	end
	if total <= 0 then
		return nil
	end
	local roll = nextInteger(1, total)
	local cumulative = 0
	for _, entry in entries do
		cumulative += entry.weight
		if roll <= cumulative then
			return entry.key
		end
	end
	return entries[#entries].key
end

function HatchRules.rollTier(rollTable: RollTable, nextInteger: NextInteger): string?
	local entries = {}
	for _, rarity in HatchRules.RARITY_ORDER do
		local weight = rollTable.tierWeights[rarity]
		if weight and weight > 0 then
			table.insert(entries, { key = rarity, weight = weight })
		end
	end
	return weightedPick(entries, nextInteger)
end

function HatchRules.rollSpecies(
	pool: { string },
	discovered: { [string]: any },
	newWeight: number,
	knownWeight: number,
	nextInteger: NextInteger
): string?
	local entries = {}
	for _, speciesId in pool do
		table.insert(entries, {
			key = speciesId,
			weight = if discovered[speciesId] == nil then newWeight else knownWeight,
		})
	end
	return weightedPick(entries, nextInteger)
end

-- Per-species probabilities (public; identical to what the client displays).
HatchRules.speciesOdds = EggOdds.speciesOdds

function HatchRules.hatch(draft: any, ctx: HatchContext): (boolean, any)
	-- Preconditions first (nothing changes if any fails).
	if Inventory.eggCount(draft, ctx.eggTypeId) < 1 then
		return false, "InsufficientFunds"
	end
	if not Inventory.hasCreatureSpace(draft, 1) then
		return false, "InventoryFull"
	end
	local rarity = HatchRules.rollTier(ctx.rollTable, ctx.nextInteger)
	local pool = if rarity then ctx.rollTable.pools[rarity] else nil
	if rarity == nil or pool == nil then
		return false, "InternalError"
	end
	local speciesId =
		HatchRules.rollSpecies(pool, draft.index, ctx.newSpeciesWeight, ctx.knownSpeciesWeight, ctx.nextInteger)
	if speciesId == nil or ctx.speciesById[speciesId] == nil then
		return false, "InternalError"
	end

	-- Apply.
	local removed, remaining = Inventory.removeEggs(draft, ctx.eggTypeId, 1)
	if not removed then
		return false, remaining
	end
	local created, creature = CreatureRules.create(draft, {
		id = ctx.newId(),
		speciesId = speciesId,
		now = ctx.now,
		source = "Hatch:" .. ctx.eggTypeId,
	}, ctx.speciesById)
	if not created then
		-- Only reachable on an id collision; the whole draft is discarded by ProfileManager.
		return false, creature
	end
	local isNew = CreatureRules.recordIndex(draft, speciesId, 1, ctx.now)
	draft.stats.eggsHatched = (draft.stats.eggsHatched or 0) + 1
	local result: HatchResult = {
		instanceId = creature.id,
		speciesId = speciesId,
		rarity = rarity,
		isNew = isNew,
		eggsRemaining = remaining,
	}
	return true, result
end

return HatchRules
