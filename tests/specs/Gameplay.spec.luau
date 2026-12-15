-- Gameplay rules (vertical slice, Prompt 03): economy, inventory, hatching, creatures, abilities,
-- rewards, cosmetics, personal egg spawns and the client projection. All pure, server-side rules.
return function(t, shim)
	local Economy = shim.module("ServerScriptService/Server/Gameplay/Economy")
	local Inventory = shim.module("ServerScriptService/Server/Gameplay/Inventory")
	local CreatureRules = shim.module("ServerScriptService/Server/Gameplay/CreatureRules")
	local HatchRules = shim.module("ServerScriptService/Server/Gameplay/HatchRules")
	local EggRules = shim.module("ServerScriptService/Server/Gameplay/EggRules")
	local EggSpawnState = shim.module("ServerScriptService/Server/Gameplay/EggSpawnState")
	local AbilityRules = shim.module("ServerScriptService/Server/Gameplay/AbilityRules")
	local RewardRules = shim.module("ServerScriptService/Server/Gameplay/RewardRules")
	local CosmeticRules = shim.module("ServerScriptService/Server/Gameplay/CosmeticRules")
	local Projection = shim.module("ServerScriptService/Server/Gameplay/Projection")
	local GameplayConfig = shim.module("ServerScriptService/Server/Config/GameplayConfig")
	local ProfileSchema = shim.module("ServerScriptService/Server/Persistence/ProfileSchema")
	local ContentIndex = shim.module("ReplicatedStorage/Shared/Content/ContentIndex")
	local EggOdds = shim.module("ReplicatedStorage/Shared/Content/EggOdds")
	local expect = t.expect

	local MEADOW = "EGG-MEADOW"
	local STARTERS = { "CRT-001", "CRT-002", "CRT-003" }

	local function profile()
		return ProfileSchema.newProfile(1001, 1000)
	end

	local idCounter = 0
	local function newId()
		idCounter += 1
		return string.format("00000000-0000-4000-8000-%012d", idCounter)
	end

	-- Deterministic "RNG": returns queued values (clamped into range), then the minimum.
	local function scripted(values)
		local index = 0
		return function(min, max)
			index += 1
			local value = values[index] or min
			return math.clamp(value, min, max)
		end
	end

	local function hatchContext(nextInteger)
		local egg = ContentIndex.eggs[MEADOW]
		return {
			eggTypeId = MEADOW,
			rollTable = HatchRules.rollTableFor(egg, ContentIndex.eggOverrides[MEADOW]),
			nextInteger = nextInteger,
			newId = newId,
			now = 2000,
			speciesById = ContentIndex.species,
			newSpeciesWeight = ContentIndex.newSpeciesWeight,
			knownSpeciesWeight = ContentIndex.knownSpeciesWeight,
		}
	end

	local function withCreature(data, speciesId)
		local ok, creature = CreatureRules.create(
			data,
			{ id = newId(), speciesId = speciesId, now = 1, source = "Test" },
			ContentIndex.species
		)
		assert(ok, tostring(creature))
		CreatureRules.recordIndex(data, speciesId, 1, 1)
		return creature
	end

	t.describe("Economy", function()
		t.it("credits and debits whole positive amounts only", function()
			local data = profile()
			expect((Economy.credit(data, 5, "eggCollected"))).toBe(true)
			expect(Economy.balance(data)).toBe(5)
			local _, code = Economy.debit(data, 6, "test")
			expect(code).toBe("InsufficientFunds")
			expect(Economy.balance(data)).toBe(5)
			for _, bad in { 0, -5, 1.5, 0 / 0, math.huge, "5" } do
				expect((Economy.credit(data, bad, "test"))).toBe(false)
			end
			expect((Economy.credit(data, 1, "bad reason!"))).toBe(false)
			expect((Economy.debit(data, 5, "test"))).toBe(true)
			expect(Economy.balance(data)).toBe(0)
		end)
	end)

	t.describe("Inventory", function()
		t.it("adds known eggs up to capacity and removes only what exists", function()
			local data = profile()
			local _, code = Inventory.addEggs(data, "EGG-NOPE", 1, ContentIndex.eggs)
			expect(code).toBe("NotFound")
			expect((Inventory.addEggs(data, MEADOW, 3, ContentIndex.eggs))).toBe(true)
			expect(Inventory.eggCount(data, MEADOW)).toBe(3)
			local _, full = Inventory.addEggs(data, MEADOW, 48, ContentIndex.eggs) -- 3 + 48 > 50
			expect(full).toBe("InventoryFull")
			local _, invalid = Inventory.addEggs(data, MEADOW, 1000, ContentIndex.eggs)
			expect(invalid).toBe("InvalidPayload")
			local _, insufficient = Inventory.removeEggs(data, MEADOW, 4)
			expect(insufficient).toBe("InsufficientFunds")
			expect((Inventory.removeEggs(data, MEADOW, 3))).toBe(true)
			expect(Inventory.eggTotal(data)).toBe(0)
		end)
	end)

	t.describe("Egg collection", function()
		t.it("adds one egg, pays the configured coins and counts the stat", function()
			local data = profile()
			local ok, result = EggRules.collect(data, MEADOW, GameplayConfig.eggs.collectCoins, ContentIndex.eggs)
			expect(ok).toBe(true)
			expect(result.newTotal).toBe(1)
			expect(Economy.balance(data)).toBe(5)
			expect(data.stats.eggsCollected).toBe(1)
		end)

		t.it("refuses when the egg inventory is full (no coins paid)", function()
			local data = profile()
			data.eggs[MEADOW] = 50
			local ok, code = EggRules.collect(data, MEADOW, 5, ContentIndex.eggs)
			expect(ok).toBe(false)
			expect(code).toBe("InventoryFull")
			expect(Economy.balance(data)).toBe(0)
		end)
	end)

	t.describe("Personal egg spawns", function()
		local points = {
			{ id = "A", eggTypeId = MEADOW, position = { x = 0, y = 0, z = 0 } },
			{ id = "B", eggTypeId = MEADOW, position = { x = 10, y = 0, z = 0 } },
		}

		t.it("gives every player their own spawns and tokens", function()
			local state = EggSpawnState.new(points, 90, newId)
			local listA = state:active("playerA", 0)
			local listB = state:active("playerB", 0)
			expect(#listA).toBe(2)
			expect(#listB).toBe(2)
			-- A token issued to one player is meaningless for another.
			expect(state:lookup("playerB", listA[1].token)).toBeNil()
			expect(state:lookup("playerA", listA[1].token)).toBeTruthy()
		end)

		t.it("claims a spawn once and respawns it after the personal timer", function()
			local state = EggSpawnState.new(points, 90, newId)
			local list = state:active("p", 0)
			local token = list[1].token
			expect(state:claim("p", token, 5)).toBe(true)
			expect(state:claim("p", token, 5)).toBe(false) -- double collect
			expect(state:lookup("p", token)).toBeNil()
			expect(#(state:active("p", 50))).toBe(1)
			local later, changed = state:active("p", 96)
			expect(#later).toBe(2)
			expect(changed).toBe(true)
			-- The respawned egg has a fresh token; the old one stays dead.
			expect(state:lookup("p", token)).toBeNil()
		end)

		t.it("does not let one player's collection affect another", function()
			local state = EggSpawnState.new(points, 90, newId)
			local listA = state:active("A", 0)
			state:active("B", 0)
			state:claim("A", listA[1].token, 1)
			expect(#(state:active("A", 2))).toBe(1)
			expect(#(state:active("B", 2))).toBe(2)
			state:forget("A")
			expect(state:hasPlayer("A")).toBe(false)
			expect(state:hasPlayer("B")).toBe(true)
		end)
	end)

	t.describe("Hatching", function()
		t.it("uses the slice override: only the three starters, all Common", function()
			local rollTable = HatchRules.rollTableFor(ContentIndex.eggs[MEADOW], ContentIndex.eggOverrides[MEADOW])
			local odds =
				EggOdds.speciesOdds(rollTable, {}, ContentIndex.newSpeciesWeight, ContentIndex.knownSpeciesWeight)
			local total = 0
			local count = 0
			for speciesId, chance in odds do
				expect(table.find(STARTERS, speciesId) ~= nil).toBe(true)
				total += chance
				count += 1
			end
			expect(count).toBe(3)
			expect(total).toBeCloseTo(1, 1e-9)
		end)

		t.it("biases toward undiscovered species (2:1) and the shown odds match", function()
			local rollTable = HatchRules.rollTableFor(ContentIndex.eggs[MEADOW], ContentIndex.eggOverrides[MEADOW])
			local odds = EggOdds.speciesOdds(
				rollTable,
				{ ["CRT-001"] = {} },
				ContentIndex.newSpeciesWeight,
				ContentIndex.knownSpeciesWeight
			)
			expect(odds["CRT-001"]).toBeCloseTo(0.2, 1e-9)
			expect(odds["CRT-002"]).toBeCloseTo(0.4, 1e-9)
			expect(odds["CRT-003"]).toBeCloseTo(0.4, 1e-9)
		end)

		t.it("is deterministic for an injected RNG and consumes exactly one egg", function()
			local data = profile()
			data.eggs[MEADOW] = 2
			-- tier roll 1 (Common), species roll at the top of the pool -> the last starter.
			local ok, result = HatchRules.hatch(data, hatchContext(scripted({ 1, 1000 })))
			expect(ok).toBe(true)
			expect(result.speciesId).toBe("CRT-003")
			expect(result.isNew).toBe(true)
			expect(result.eggsRemaining).toBe(1)
			expect(data.creatures[result.instanceId].speciesId).toBe("CRT-003")
			expect(data.index["CRT-003"] ~= nil).toBe(true)
			expect(data.stats.eggsHatched).toBe(1)

			local again, second = HatchRules.hatch(data, hatchContext(scripted({ 1, 1 })))
			expect(again).toBe(true)
			expect(second.speciesId).toBe("CRT-001")
		end)

		t.it("over many hatches only ever yields starters and every starter appears", function()
			-- Small LCG so the test is deterministic without the Roblox Random type.
			local seed = 7
			local function nextInteger(min, max)
				seed = (seed * 1103515245 + 12345) % 2147483648
				return min + seed % (max - min + 1)
			end
			local seen = {}
			for _ = 1, 300 do
				local data = profile()
				data.eggs[MEADOW] = 1
				local ok, result = HatchRules.hatch(data, hatchContext(nextInteger))
				expect(ok).toBe(true)
				seen[result.speciesId] = true
			end
			for _, speciesId in STARTERS do
				expect(seen[speciesId]).toBe(true)
			end
		end)

		t.it("fails without an egg and when the creature inventory is full (no egg lost)", function()
			local data = profile()
			local _, none = HatchRules.hatch(data, hatchContext(scripted({})))
			expect(none).toBe("InsufficientFunds")
			data.eggs[MEADOW] = 1
			for _ = 1, 100 do
				withCreature(data, "CRT-001")
			end
			local _, full = HatchRules.hatch(data, hatchContext(scripted({})))
			expect(full).toBe("InventoryFull")
			expect(data.eggs[MEADOW]).toBe(1)
		end)
	end)

	t.describe("Creatures and equipping", function()
		t.it("equips one creature (slice) by swapping, and unequips", function()
			local data = profile()
			local a = withCreature(data, "CRT-001")
			local b = withCreature(data, "CRT-002")
			expect((CreatureRules.equip(data, a.id, 1))).toBe(true)
			local _, conflict = CreatureRules.equip(data, a.id, 1)
			expect(conflict).toBe("Conflict")
			expect((CreatureRules.equip(data, b.id, 1))).toBe(true)
			expect(#data.equipped).toBe(1)
			expect(CreatureRules.isEquipped(data, b.id)).toBe(true)
			expect(CreatureRules.isEquipped(data, a.id)).toBe(false)
			expect((CreatureRules.unequip(data, b.id))).toBe(true)
			local _, notEquipped = CreatureRules.unequip(data, b.id)
			expect(notEquipped).toBe("Conflict")
			local _, missing = CreatureRules.equip(data, "00000000-0000-4000-8000-999999999999", 1)
			expect(missing).toBe("NotFound")
		end)
	end)

	t.describe("Abilities and the Bramble Knot (P-01)", function()
		local knot = ContentIndex.interactables.BrambleKnot
		local NIL = newproxy()

		local function check(overrides)
			local species = ContentIndex.species["CRT-001"]
			local base = {
				creature = { stage = 1 },
				equipped = true,
				species = species,
				ability = ContentIndex.abilities[species.abilityId],
				interactable = knot,
				puzzleId = "P-01",
				solved = false,
				distance = 5,
				slack = GameplayConfig.distanceSlackStuds,
				now = 100,
				cooldownEndsAt = nil,
			}
			for key, value in overrides or {} do
				base[key] = if value == NIL then nil else value
			end
			return base
		end

		t.it("every starter can solve the Bramble Knot (no random blocker)", function()
			for _, speciesId in STARTERS do
				local species = ContentIndex.species[speciesId]
				local ok, verb = AbilityRules.validate(check({
					species = species,
					ability = ContentIndex.abilities[species.abilityId],
				}))
				expect(ok).toBe(true)
				expect(type(verb)).toBe("string")
			end
		end)

		t.it("rejects in a fixed order: owned, equipped, solved, cooldown, range", function()
			expect(select(2, AbilityRules.validate(check({ creature = NIL })))).toBe("NotFound")
			expect(select(2, AbilityRules.validate(check({ equipped = false })))).toBe("PrerequisiteNotMet")
			expect(select(2, AbilityRules.validate(check({ interactable = NIL })))).toBe("NotFound")
			expect(select(2, AbilityRules.validate(check({ solved = true })))).toBe("AlreadyClaimed")
			expect(select(2, AbilityRules.validate(check({ cooldownEndsAt = 101 })))).toBe("OnCooldown")
			expect(select(2, AbilityRules.validate(check({ distance = 500 })))).toBe("OutOfRange")
		end)

		t.it("computes cooldown from agility", function()
			local ability = { baseCooldownSeconds = 6 }
			expect(AbilityRules.cooldownSeconds(ability, { base = { agility = 0 } })).toBe(6)
			expect(AbilityRules.cooldownSeconds(ability, { base = { agility = 100 } })).toBe(3)
		end)

		t.it("records the solve once on the profile", function()
			local data = profile()
			local creature = withCreature(data, "CRT-002")
			expect((AbilityRules.applySolve(data, "P-01", creature.id, 50))).toBe(true)
			expect(data.puzzles["P-01"].solvedAt).toBe(50)
			expect(data.creatures[creature.id].abilityUses).toBe(1)
			local _, again = AbilityRules.applySolve(data, "P-01", creature.id, 60)
			expect(again).toBe("AlreadyClaimed")
			expect(data.creatures[creature.id].abilityUses).toBe(1)
		end)
	end)

	t.describe("Rewards", function()
		local reward = {
			id = "RWD-P01",
			requiresPuzzleId = GameplayConfig.rewards["RWD-P01"].requiresPuzzleId,
			coins = GameplayConfig.rewards["RWD-P01"].coins,
			cosmeticId = GameplayConfig.rewards["RWD-P01"].cosmeticId,
		}

		t.it("needs the puzzle solved, then pays exactly once", function()
			local data = profile()
			local _, locked = RewardRules.claim(data, reward, 10, ContentIndex.cosmetics)
			expect(locked).toBe("PrerequisiteNotMet")
			data.puzzles["P-01"] = { solvedAt = 5, lastRewardAt = 0 }
			local ok, result = RewardRules.claim(data, reward, 10, ContentIndex.cosmetics)
			expect(ok).toBe(true)
			expect(result.coins).toBe(100)
			expect(result.cosmeticUnlocked).toBe(true)
			expect(Economy.balance(data)).toBe(100)
			expect(CosmeticRules.owns(data, "CSM-011")).toBe(true)
			local again, code = RewardRules.claim(data, reward, 11, ContentIndex.cosmetics)
			expect(again).toBe(false)
			expect(code).toBe("AlreadyClaimed")
			expect(Economy.balance(data)).toBe(100)
		end)
	end)

	t.describe("Cosmetics", function()
		t.it("equips only owned cosmetics, and removing works", function()
			local data = profile()
			local creature = withCreature(data, "CRT-001")
			local _, notOwned = CosmeticRules.equip(data, creature.id, "Aura", "CSM-011", ContentIndex.cosmetics)
			expect(notOwned).toBe("Unauthorized")
			CosmeticRules.unlock(data, "CSM-011")
			expect((CosmeticRules.equip(data, creature.id, "Aura", "CSM-011", ContentIndex.cosmetics))).toBe(true)
			expect(data.creatures[creature.id].cosmetics.aura).toBe("CSM-011")
			local _, badSlot = CosmeticRules.equip(data, creature.id, "Hat", "CSM-011", ContentIndex.cosmetics)
			expect(badSlot).toBe("InvalidPayload")
			expect((CosmeticRules.equip(data, creature.id, "Aura", nil, ContentIndex.cosmetics))).toBe(true)
			expect(data.creatures[creature.id].cosmetics.aura).toBeNil()
			expect(#ProfileSchema.validate(data)).toBe(0)
		end)

		t.it("cosmetics carry no gameplay stats", function()
			for _, cosmetic in ContentIndex.cosmetics do
				for _, field in { "stats", "power", "cooldownMultiplier", "coinMultiplier", "luck" } do
					expect(cosmetic[field]).toBeNil()
				end
			end
		end)
	end)

	t.describe("Projection", function()
		t.it("projects a not-ready default for a missing profile", function()
			local state = Projection.playerState(nil)
			expect(state.ready).toBe(false)
			expect(state.coins).toBe(0)
		end)

		t.it("projects the authoritative profile without leaking internal fields", function()
			local data = profile()
			local creature = withCreature(data, "CRT-003")
			CreatureRules.equip(data, creature.id, 1)
			data.eggs[MEADOW] = 2
			data.wallet.coins = 42
			local state = Projection.playerState(data)
			expect(state.ready).toBe(true)
			expect(state.coins).toBe(42)
			expect(state.eggTotal).toBe(2)
			expect(#state.creatures).toBe(1)
			expect(state.creatures[1].equipped).toBe(true)
			expect(state.equipped[1]).toBe(creature.id)
			expect((state :: any).userId).toBeNil()
			expect((state :: any).settings).toBeNil()
		end)
	end)
end
