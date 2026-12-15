--!strict
--[[
	Profile -> client-visible PlayerState (shared/Types/State.luau). The raw profile never leaves the
	server; only fields the UI needs are projected (no session data, no other players' data).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProfileSchema = require(script.Parent.Parent.Persistence.ProfileSchema)
local State = require(ReplicatedStorage.Shared.Types.State)
local Inventory = require(script.Parent.Inventory)

local Projection = {}

function Projection.playerState(data: any?): State.PlayerState
	if data == nil then
		return {
			ready = false,
			coins = 0,
			eggs = {},
			eggTotal = 0,
			eggCapacity = ProfileSchema.limits.maxEggs,
			creatures = {},
			creatureCapacity = ProfileSchema.limits.maxCreatures,
			equipped = {},
			cosmeticsOwned = {},
			puzzles = {},
			speciesDiscovered = 0,
			stats = { eggsCollected = 0, eggsHatched = 0, abilitiesUsed = 0 },
			reducedMotion = false,
		}
	end
	local creatures: { State.CreatureView } = {}
	for id, creature in data.creatures do
		table.insert(creatures, {
			id = id,
			speciesId = creature.speciesId,
			level = creature.level,
			stage = creature.stage,
			equipped = table.find(data.equipped, id) ~= nil,
			aura = creature.cosmetics.aura,
			obtainedAt = creature.obtainedAt,
		})
	end
	table.sort(creatures, function(a, b)
		if a.obtainedAt ~= b.obtainedAt then
			return a.obtainedAt < b.obtainedAt
		end
		return a.id < b.id
	end)
	local owned = {}
	for cosmeticId in data.cosmetics.owned do
		table.insert(owned, cosmeticId)
	end
	table.sort(owned)
	local puzzles: { [string]: State.PuzzleView } = {}
	for puzzleId, entry in data.puzzles do
		puzzles[puzzleId] = { solved = true, rewardClaimed = entry.lastRewardAt > 0 }
	end
	local discovered = 0
	for _ in data.index do
		discovered += 1
	end
	return {
		ready = true,
		coins = data.wallet.coins,
		eggs = table.clone(data.eggs),
		eggTotal = Inventory.eggTotal(data),
		eggCapacity = ProfileSchema.limits.maxEggs,
		creatures = creatures,
		creatureCapacity = ProfileSchema.limits.maxCreatures,
		equipped = table.clone(data.equipped),
		cosmeticsOwned = owned,
		puzzles = puzzles,
		speciesDiscovered = discovered,
		stats = {
			eggsCollected = data.stats.eggsCollected or 0,
			eggsHatched = data.stats.eggsHatched or 0,
			abilitiesUsed = data.stats.abilitiesUsed or 0,
		},
		reducedMotion = data.settings.reducedMotion == true,
	}
end

return Projection
