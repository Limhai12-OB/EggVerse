--!strict
--[[
	Player profile schema, version 1 (docs/06-architecture/DATA_MODEL.md).
	SERVER-ONLY. Clients receive projected views, never the raw profile.

	This module defines the shape, defaults and structural invariants. Gameplay transactions live in
	src/server/Gameplay/* and always run through ProfileManager.mutate, which re-checks `validate`.
]]

export type Settings = {
	textScale: number, -- 1.0 | 1.25 | 1.5
	reducedMotion: boolean,
	colorblindMode: "Off" | "Protanopia" | "Deuteranopia" | "Tritanopia",
	otherCreatures: "All" | "OneEach" | "None",
	autoConvertMaxRarity: "Off" | "Common" | "Uncommon" | "Rare",
	musicVolume: number, -- 0..1
	effectsVolume: number, -- 0..1
	interactHoldSeconds: number,
}

export type CreatureCosmetics = {
	skin: string?,
	aura: string?,
	trail: string?,
	head: string?,
	back: string?,
}

export type CreatureInstance = {
	id: string, -- GUID, unique, never reused
	speciesId: string, -- CRT-###
	level: number,
	xp: number, -- progress within current level
	stage: number, -- 1 Baby, 2 Juvenile, 3 Adult
	abilityUses: number, -- valid uses (mastery)
	nickname: string?, -- stored already filtered for broadcast
	cosmetics: CreatureCosmetics,
	favorite: boolean,
	obtainedAt: number,
	source: string, -- e.g. "Hatch:EGG-MEADOW", "Starter", "CollectionReward"
}

export type IndexEntry = { firstObtainedAt: number, hatchedCount: number, highestStage: number }
export type QuestState = { status: "Active" | "Completed", progress: { [string]: number }, completedAt: number? }

export type ProfileV1 = {
	userId: number,
	createdAt: number,
	lastLoginAt: number,
	playTimeSeconds: number,
	player: { level: number, xp: number },
	wallet: { coins: number },
	materials: { essence: number, glimmerStones: number, berries: number },
	eggs: { [string]: number }, -- EGG-* -> count (ADR-0005)
	creatures: { [string]: CreatureInstance }, -- instance id -> creature
	equipped: { string }, -- ordered instance ids, max 3
	cosmetics: { owned: { [string]: boolean }, hatchEffect: string? },
	index: { [string]: IndexEntry }, -- CRT-### -> entry
	quests: { [string]: QuestState },
	achievements: { [string]: number }, -- ACH-## -> unlockedAt
	stats: { [string]: number }, -- monotonic counters (eggsCollected, eggsHatched, ...)
	titles: { owned: { [string]: boolean }, selected: string? },
	worlds: { unlocked: { [string]: boolean } },
	puzzles: { [string]: { solvedAt: number, lastRewardAt: number } },
	nests: { [string]: { discoveredAt: number, lastLootedAt: number } },
	hatchLuck: { sinceRarePlus: number, sinceEpic: number },
	daily: { dayKey: string, glimmerEggsFromNests: number, bossFirstClearAt: number? },
	settings: Settings,
}

local ProfileSchema = {}

ProfileSchema.VERSION = 1

ProfileSchema.limits = table.freeze({
	maxCreatures = 100,
	maxEggs = 50,
	maxEquipped = 3,
	maxCoins = 10_000_000,
	maxEssence = 9_999,
	maxGlimmerStones = 999,
	maxBerries = 999,
	maxNicknameBytes = 60, -- 20 visible characters, UTF-8
	maxEncodedBytes = 200_000, -- EggVerse budget, well below the DataStore limit
})

function ProfileSchema.defaultSettings(): Settings
	return {
		textScale = 1,
		reducedMotion = false,
		colorblindMode = "Off",
		otherCreatures = "All",
		autoConvertMaxRarity = "Off",
		musicVolume = 0.6,
		effectsVolume = 0.8,
		interactHoldSeconds = 0.75,
	}
end

function ProfileSchema.newProfile(userId: number, now: number): ProfileV1
	assert(type(userId) == "number" and userId > 0 and userId == math.floor(userId), "ProfileSchema: invalid userId")
	return {
		userId = userId,
		createdAt = now,
		lastLoginAt = now,
		playTimeSeconds = 0,
		player = { level = 1, xp = 0 },
		wallet = { coins = 0 },
		materials = { essence = 0, glimmerStones = 0, berries = 0 },
		eggs = {},
		creatures = {},
		equipped = {},
		cosmetics = { owned = {} },
		index = {},
		quests = {},
		achievements = {},
		stats = {},
		titles = { owned = { Newcomer = true }, selected = "Newcomer" },
		worlds = { unlocked = { GreenValley = true } },
		puzzles = {},
		nests = {},
		hatchLuck = { sinceRarePlus = 0, sinceEpic = 0 },
		daily = { dayKey = "", glimmerEggsFromNests = 0 },
		settings = ProfileSchema.defaultSettings(),
	}
end

local function isNonNegativeInteger(value: any, max: number): boolean
	return type(value) == "number" and value == math.floor(value) and value >= 0 and value <= max
end

-- Structural invariants checked after load/migration and before every save.
function ProfileSchema.validate(profile: any): { string }
	local errors: { string } = {}
	local limits = ProfileSchema.limits
	if type(profile) ~= "table" then
		return { "profile is not a table" }
	end
	if type(profile.userId) ~= "number" or profile.userId <= 0 then
		table.insert(errors, "userId invalid")
	end
	if type(profile.wallet) ~= "table" or not isNonNegativeInteger(profile.wallet.coins, limits.maxCoins) then
		table.insert(errors, "wallet.coins out of range")
	end
	local materials = profile.materials
	if type(materials) ~= "table" then
		table.insert(errors, "materials missing")
	else
		if not isNonNegativeInteger(materials.essence, limits.maxEssence) then
			table.insert(errors, "materials.essence out of range")
		end
		if not isNonNegativeInteger(materials.glimmerStones, limits.maxGlimmerStones) then
			table.insert(errors, "materials.glimmerStones out of range")
		end
		if not isNonNegativeInteger(materials.berries, limits.maxBerries) then
			table.insert(errors, "materials.berries out of range")
		end
	end
	local eggTotal = 0
	for eggId, count in type(profile.eggs) == "table" and profile.eggs or {} do
		if type(eggId) ~= "string" or not isNonNegativeInteger(count, limits.maxEggs) then
			table.insert(errors, "eggs entry invalid: " .. tostring(eggId))
		else
			eggTotal += count
		end
	end
	if eggTotal > limits.maxEggs then
		table.insert(errors, "egg inventory over capacity")
	end
	local creatureCount = 0
	local creatures = type(profile.creatures) == "table" and profile.creatures or {}
	for instanceId, creature in creatures do
		creatureCount += 1
		if type(creature) ~= "table" or creature.id ~= instanceId then
			table.insert(errors, "creature key/id mismatch: " .. tostring(instanceId))
		elseif type(creature.stage) ~= "number" or creature.stage < 1 or creature.stage > 3 then
			table.insert(errors, "creature stage invalid: " .. tostring(instanceId))
		elseif type(creature.speciesId) ~= "string" then
			table.insert(errors, "creature species invalid: " .. tostring(instanceId))
		elseif not isNonNegativeInteger(creature.level, 30) or creature.level < 1 then
			table.insert(errors, "creature level invalid: " .. tostring(instanceId))
		elseif type(creature.cosmetics) ~= "table" then
			table.insert(errors, "creature cosmetics invalid: " .. tostring(instanceId))
		else
			-- Equipped cosmetics must be owned (cosmetic ownership invariant).
			local owned = type(profile.cosmetics) == "table"
					and type(profile.cosmetics.owned) == "table"
					and profile.cosmetics.owned
				or {}
			for slot, cosmeticId in creature.cosmetics do
				if owned[cosmeticId] ~= true then
					table.insert(
						errors,
						string.format("creature %s wears unowned %s cosmetic", tostring(instanceId), tostring(slot))
					)
				end
			end
		end
	end
	if creatureCount > limits.maxCreatures then
		table.insert(errors, "creature inventory over capacity")
	end
	local equipped = type(profile.equipped) == "table" and profile.equipped or {}
	if #equipped > limits.maxEquipped then
		table.insert(errors, "too many equipped creatures")
	end
	local seen: { [string]: boolean } = {}
	for _, instanceId in equipped do
		if creatures[instanceId] == nil then
			table.insert(errors, "equipped creature not owned: " .. tostring(instanceId))
		end
		if seen[instanceId] then
			table.insert(errors, "creature equipped twice: " .. tostring(instanceId))
		end
		seen[instanceId] = true
	end
	if type(profile.cosmetics) ~= "table" or type(profile.cosmetics.owned) ~= "table" then
		table.insert(errors, "cosmetics missing")
	end
	if type(profile.puzzles) ~= "table" then
		table.insert(errors, "puzzles missing")
	else
		for puzzleId, entry in profile.puzzles do
			if type(entry) ~= "table" or type(entry.solvedAt) ~= "number" or type(entry.lastRewardAt) ~= "number" then
				table.insert(errors, "puzzle entry invalid: " .. tostring(puzzleId))
			end
		end
	end
	if type(profile.index) ~= "table" or type(profile.stats) ~= "table" then
		table.insert(errors, "index/stats missing")
	end
	return errors
end

return ProfileSchema
