-- Prompt 04 regression tests: puzzle-bypass protection, reward integrity, player isolation,
-- concurrent/interrupted transactions and rejoin recovery. Rules run through ProfileManager.mutate
-- (the same atomic path the services use) on an InMemoryAdapter — no Roblox DataStores.
return function(t, shim)
	local ProfileManager = shim.module("ServerScriptService/Server/Persistence/ProfileManager")
	local InMemoryAdapter = shim.module("ServerScriptService/Server/Persistence/InMemoryAdapter")
	local ProfileSchema = shim.module("ServerScriptService/Server/Persistence/ProfileSchema")
	local AbilityRules = shim.module("ServerScriptService/Server/Gameplay/AbilityRules")
	local CosmeticRules = shim.module("ServerScriptService/Server/Gameplay/CosmeticRules")
	local CreatureRules = shim.module("ServerScriptService/Server/Gameplay/CreatureRules")
	local Economy = shim.module("ServerScriptService/Server/Gameplay/Economy")
	local HatchRules = shim.module("ServerScriptService/Server/Gameplay/HatchRules")
	local Projection = shim.module("ServerScriptService/Server/Gameplay/Projection")
	local RewardRules = shim.module("ServerScriptService/Server/Gameplay/RewardRules")
	local GameplayConfig = shim.module("ServerScriptService/Server/Config/GameplayConfig")
	local ContentIndex = shim.module("ReplicatedStorage/Shared/Content/ContentIndex")
	local Objectives = shim.module("StarterPlayer/StarterPlayerScripts/Client/Objectives")
	local expect = t.expect

	local MEADOW = "EGG-MEADOW"
	local PLAYER_A, PLAYER_B = 101, 202
	local REWARD = {
		id = "RWD-P01",
		requiresPuzzleId = GameplayConfig.rewards["RWD-P01"].requiresPuzzleId,
		coins = GameplayConfig.rewards["RWD-P01"].coins,
		cosmeticId = GameplayConfig.rewards["RWD-P01"].cosmeticId,
	}

	local function manager(adapter, jobId)
		local now = 1000
		return ProfileManager.new({
			adapter = adapter,
			jobId = jobId or "job-A",
			placeId = 1,
			config = {
				keyPrefix = "player_",
				staleLockSeconds = 900,
				loadAttempts = 3,
				releaseSaveAttempts = 2,
				autosaveIntervalSeconds = 90,
				heartbeatIntervalSeconds = 300,
				backoff = { baseDelaySeconds = 1, maxDelaySeconds = 4 },
			},
			schemaVersion = ProfileSchema.VERSION,
			createProfile = ProfileSchema.newProfile,
			validate = ProfileSchema.validate,
			clock = function()
				return now
			end,
			sleep = function() end,
			spawn = function(callback)
				callback()
			end,
		})
	end

	local idCounter = 0
	local function newId()
		idCounter += 1
		return string.format("00000000-0000-4000-8000-%012d", idCounter)
	end

	local function hatchContext(nextInteger)
		return {
			eggTypeId = MEADOW,
			rollTable = HatchRules.rollTableFor(ContentIndex.eggs[MEADOW], ContentIndex.eggOverrides[MEADOW]),
			nextInteger = nextInteger,
			newId = newId,
			now = 2000,
			speciesById = ContentIndex.species,
			newSpeciesWeight = ContentIndex.newSpeciesWeight,
			knownSpeciesWeight = ContentIndex.knownSpeciesWeight,
		}
	end

	local function lowest(min, _max)
		return min
	end

	local function giveCreature(profiles, userId, speciesId)
		local _, creature = profiles:mutate(userId, "grant", function(draft)
			return CreatureRules.create(
				draft,
				{ id = newId(), speciesId = speciesId, now = 1, source = "Test" },
				ContentIndex.species
			)
		end)
		return creature
	end

	local function solve(profiles, userId, creatureId)
		return profiles:mutate(userId, "solve", function(draft)
			return AbilityRules.applySolve(draft, "P-01", creatureId, 50)
		end)
	end

	local function claim(profiles, userId)
		return profiles:mutate(userId, "reward", function(draft)
			return RewardRules.claim(draft, REWARD, 60, ContentIndex.cosmetics)
		end)
	end

	t.describe("Puzzle bypass and reward integrity", function()
		t.it("reaching the chest without solving pays nothing (server state decides, not position)", function()
			local profiles = manager(InMemoryAdapter.new())
			profiles:load(PLAYER_A)
			-- Simulates the Prompt 03 climb-over bypass: the player is at the chest and asks to loot.
			local ok, code = claim(profiles, PLAYER_A)
			expect(ok).toBe(false)
			expect(code).toBe("PrerequisiteNotMet")
			local data = profiles:getData(PLAYER_A)
			expect(Economy.balance(data)).toBe(0)
			expect(CosmeticRules.owns(data, "CSM-011")).toBe(false)
		end)

		t.it("pays exactly once even when the claim is repeated many times", function()
			local profiles = manager(InMemoryAdapter.new())
			profiles:load(PLAYER_A)
			local creature = giveCreature(profiles, PLAYER_A, "CRT-003")
			expect((solve(profiles, PLAYER_A, creature.id))).toBe(true)
			local successes = 0
			for _ = 1, 10 do
				if claim(profiles, PLAYER_A) then
					successes += 1
				end
			end
			expect(successes).toBe(1)
			expect(Economy.balance(profiles:getData(PLAYER_A))).toBe(REWARD.coins)
		end)

		t.it("one player's solve never unlocks another player's reward", function()
			local profiles = manager(InMemoryAdapter.new())
			profiles:load(PLAYER_A)
			profiles:load(PLAYER_B)
			local creature = giveCreature(profiles, PLAYER_A, "CRT-001")
			solve(profiles, PLAYER_A, creature.id)
			local ok, code = claim(profiles, PLAYER_B)
			expect(ok).toBe(false)
			expect(code).toBe("PrerequisiteNotMet")
			expect((claim(profiles, PLAYER_A))).toBe(true)
			-- B can still earn it legitimately afterwards.
			local own = giveCreature(profiles, PLAYER_B, "CRT-002")
			expect((solve(profiles, PLAYER_B, own.id))).toBe(true)
			expect((claim(profiles, PLAYER_B))).toBe(true)
		end)

		t.it("an ability with another player's creature is refused (ownership)", function()
			local profiles = manager(InMemoryAdapter.new())
			profiles:load(PLAYER_A)
			profiles:load(PLAYER_B)
			local creatureOfA = giveCreature(profiles, PLAYER_A, "CRT-001")
			local ok, code = solve(profiles, PLAYER_B, creatureOfA.id)
			expect(ok).toBe(false)
			expect(code).toBe("NotFound")
			expect(profiles:getData(PLAYER_B).puzzles["P-01"]).toBeNil()
			local _, equipCode = profiles:mutate(PLAYER_B, "equip", function(draft)
				return CreatureRules.equip(draft, creatureOfA.id, 1)
			end)
			expect(equipCode).toBe("NotFound")
			local _, auraCode = profiles:mutate(PLAYER_B, "aura", function(draft)
				CosmeticRules.unlock(draft, "CSM-011")
				return CosmeticRules.equip(draft, creatureOfA.id, "Aura", "CSM-011", ContentIndex.cosmetics)
			end)
			expect(auraCode).toBe("NotFound")
			-- The failed mutation was discarded entirely (no half-applied unlock).
			expect(CosmeticRules.owns(profiles:getData(PLAYER_B), "CSM-011")).toBe(false)
		end)
	end)

	t.describe("Concurrent and interrupted transactions", function()
		t.it("two hatch requests for one egg hatch exactly one creature", function()
			local profiles = manager(InMemoryAdapter.new())
			profiles:load(PLAYER_A)
			profiles:mutate(PLAYER_A, "eggs", function(draft)
				draft.eggs[MEADOW] = 1
				return true, nil
			end)
			local first = profiles:mutate(PLAYER_A, "hatch", function(draft)
				return HatchRules.hatch(draft, hatchContext(lowest))
			end)
			local second, code = profiles:mutate(PLAYER_A, "hatch", function(draft)
				return HatchRules.hatch(draft, hatchContext(lowest))
			end)
			expect(first).toBe(true)
			expect(second).toBe(false)
			expect(code).toBe("InsufficientFunds")
			local data = profiles:getData(PLAYER_A)
			local count = 0
			for _ in data.creatures do
				count += 1
			end
			expect(count).toBe(1)
			expect(data.eggs[MEADOW] or 0).toBe(0)
		end)

		t.it("a hatch interrupted by an error consumes no egg and creates no creature", function()
			local profiles = manager(InMemoryAdapter.new())
			profiles:load(PLAYER_A)
			profiles:mutate(PLAYER_A, "eggs", function(draft)
				draft.eggs[MEADOW] = 3
				return true, nil
			end)
			local ok, code = profiles:mutate(PLAYER_A, "hatch", function(draft)
				return HatchRules.hatch(
					draft,
					hatchContext(function()
						error("rng exploded mid-transaction")
					end)
				)
			end)
			expect(ok).toBe(false)
			expect(code).toBe("InternalError")
			local data = profiles:getData(PLAYER_A)
			expect(data.eggs[MEADOW]).toBe(3)
			expect(next(data.creatures)).toBeNil()
		end)

		t.it("players hatching at the same time do not affect each other", function()
			local profiles = manager(InMemoryAdapter.new())
			profiles:load(PLAYER_A)
			profiles:load(PLAYER_B)
			for _, userId in { PLAYER_A, PLAYER_B } do
				profiles:mutate(userId, "eggs", function(draft)
					draft.eggs[MEADOW] = 2
					return true, nil
				end)
			end
			-- Interleaved: A, B, A, B.
			for _ = 1, 2 do
				for _, userId in { PLAYER_A, PLAYER_B } do
					expect((profiles:mutate(userId, "hatch", function(draft)
						return HatchRules.hatch(draft, hatchContext(lowest))
					end))).toBe(true)
				end
			end
			for _, userId in { PLAYER_A, PLAYER_B } do
				local state = Projection.playerState(profiles:getData(userId))
				expect(#state.creatures).toBe(2)
				expect(state.eggTotal).toBe(0)
			end
		end)
	end)

	t.describe("Rejoin recovery", function()
		t.it("solved-but-unclaimed progress survives leave/rejoin and resumes at the chest", function()
			local adapter = InMemoryAdapter.new()
			local first = manager(adapter, "job-A")
			first:load(PLAYER_A)
			local creature = giveCreature(first, PLAYER_A, "CRT-002")
			first:mutate(PLAYER_A, "equip", function(draft)
				return CreatureRules.equip(draft, creature.id, 1)
			end)
			solve(first, PLAYER_A, creature.id)
			expect((first:save(PLAYER_A, true))).toBe(true) -- leave (release)

			local second = manager(adapter, "job-B")
			expect((second:load(PLAYER_A))).toBe(true)
			local state = Projection.playerState(second:getData(PLAYER_A))
			expect(state.puzzles["P-01"].solved).toBe(true)
			expect(state.puzzles["P-01"].rewardClaimed).toBe(false)
			expect(Objectives.current(state)).toBe("chest")
			expect((claim(second, PLAYER_A))).toBe(true)
			expect(Objectives.current(Projection.playerState(second:getData(PLAYER_A)))).toBe("cosmetic")
		end)

		t.it("an unsolved puzzle stays unsolved after rejoin (no partial credit)", function()
			local adapter = InMemoryAdapter.new()
			local first = manager(adapter, "job-A")
			first:load(PLAYER_A)
			local creature = giveCreature(first, PLAYER_A, "CRT-001")
			first:mutate(PLAYER_A, "equip", function(draft)
				return CreatureRules.equip(draft, creature.id, 1)
			end)
			first:save(PLAYER_A, true)
			local second = manager(adapter, "job-B")
			second:load(PLAYER_A)
			local state = Projection.playerState(second:getData(PLAYER_A))
			expect(state.puzzles["P-01"]).toBeNil()
			expect(Objectives.current(state)).toBe("puzzle")
			expect((claim(second, PLAYER_A))).toBe(false)
		end)
	end)

	t.describe("Failed saves", function()
		t.it("a failed save keeps the profile dirty and a later save persists the change", function()
			local adapter = InMemoryAdapter.new()
			local profiles = manager(adapter)
			profiles:load(PLAYER_A)
			profiles:mutate(PLAYER_A, "coins", function(draft)
				return Economy.credit(draft, 40, "test")
			end)
			adapter:failNext(1, "throttled")
			local ok = profiles:save(PLAYER_A, false)
			expect(ok).toBe(false)
			expect(profiles:isDirty(PLAYER_A)).toBe(true)
			expect(profiles:isLoaded(PLAYER_A)).toBe(true)
			local retried, code = profiles:save(PLAYER_A, false)
			expect(retried).toBe(true)
			expect(code).toBe("Saved")
			expect(profiles:isDirty(PLAYER_A)).toBe(false)
			expect(adapter:peek("player_" .. PLAYER_A).data.wallet.coins).toBe(40)
		end)
	end)
end
