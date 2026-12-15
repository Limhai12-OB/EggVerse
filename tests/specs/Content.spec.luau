return function(t, shim)
	local ContentValidator = shim.module("ReplicatedStorage/Shared/Content/ContentValidator")
	local Creatures = shim.module("ReplicatedStorage/Shared/Content/Creatures")
	local Abilities = shim.module("ReplicatedStorage/Shared/Content/Abilities")
	local Eggs = shim.module("ReplicatedStorage/Shared/Content/Eggs")
	local World = shim.module("ReplicatedStorage/Shared/Content/World")
	local Quests = shim.module("ReplicatedStorage/Shared/Content/Quests")
	local expect = t.expect

	local function deepCopy(value)
		if type(value) ~= "table" then
			return value
		end
		local copy = {}
		for key, child in value do
			copy[key] = deepCopy(child)
		end
		return copy
	end

	local function bundle()
		return {
			creatures = deepCopy(Creatures),
			abilities = deepCopy(Abilities),
			eggs = deepCopy(Eggs),
			world = deepCopy(World),
			quests = deepCopy(Quests),
		}
	end

	local function find(list, id)
		for _, item in list do
			if item.id == id then
				return item
			end
		end
		return nil
	end

	t.describe("MVP content matches the Phase 1 design", function()
		t.it("passes every validation rule", function()
			local errors = ContentValidator.validate(bundle())
			if #errors > 0 then
				error(table.concat(errors, "\n"))
			end
		end)

		t.it("has the MVP counts: 15 species, 5 eggs, 10 quests, 20 puzzles", function()
			expect(#Creatures.list).toBe(15)
			expect(#Eggs.list).toBe(5)
			expect(#Quests.list).toBe(10)
			expect(#World.puzzles).toBe(20)
		end)

		t.it("has the documented rarity distribution 5/4/3/2/1", function()
			local counts = {}
			for _, species in Creatures.list do
				counts[species.rarity] = (counts[species.rarity] or 0) + 1
			end
			expect(counts).toEqual({ Common = 5, Uncommon = 4, Rare = 3, Epic = 2, Legendary = 1 })
		end)

		t.it("lists the solvers of the tutorial Bramble Knot", function()
			local knot = find(World.interactables, "BrambleKnot")
			local solvers = ContentValidator.solversFor(bundle(), knot, 1)
			for _, starter in Eggs.starterSpeciesIds do
				expect(solvers).toContain(starter)
			end
		end)
	end)

	t.describe("validator catches design regressions", function()
		t.it("detects tier weights that do not sum to 100", function()
			local content = bundle()
			find(content.eggs.list, "EGG-MEADOW").tierWeights.Epic = 2
			expect(table.concat(ContentValidator.validate(content), "\n")).toContain(
				"EGG-MEADOW (base): tier weights sum to 101"
			)
		end)

		t.it("detects a broken first-clear variant", function()
			local content = bundle()
			find(content.eggs.list, "EGG-GUARDIAN").variants.FirstClear.Epic = 80
			expect(table.concat(ContentValidator.validate(content), "\n")).toContain("EGG-GUARDIAN (FirstClear)")
		end)

		t.it("detects a species pooled under the wrong rarity and unknown references", function()
			local content = bundle()
			local meadow = find(content.eggs.list, "EGG-MEADOW")
			table.insert(meadow.pools.Common, "CRT-010")
			table.insert(meadow.pools.Rare, "CRT-999")
			local report = table.concat(ContentValidator.validate(content), "\n")
			expect(report).toContain("CRT-010 is Rare but pooled as Common")
			expect(report).toContain("unknown species CRT-999")
		end)

		t.it("detects a legendary outside Glimmer/Guardian eggs", function()
			local content = bundle()
			local burrow = find(content.eggs.list, "EGG-BURROW")
			burrow.pools.Legendary = { "CRT-015" }
			burrow.tierWeights.Legendary = 0
			expect(table.concat(ContentValidator.validate(content), "\n")).toContain("legendary CRT-015 not allowed")
		end)

		t.it("detects an unobtainable species", function()
			local content = bundle()
			for _, egg in content.eggs.list do
				for rarity, pool in egg.pools do
					local index = table.find(pool, "CRT-004")
					if index then
						table.remove(pool, index)
					end
				end
			end
			expect(table.concat(ContentValidator.validate(content), "\n")).toContain("CRT-004: not obtainable")
		end)

		t.it("detects attribute budget mismatches", function()
			local content = bundle()
			find(content.creatures.list, "CRT-001").base.power = 99
			expect(table.concat(ContentValidator.validate(content), "\n")).toContain("CRT-001: attributes sum")
		end)

		t.it("enforces the Two-Solution Rule on main-path puzzles", function()
			local content = bundle()
			find(content.world.interactables, "SoftEarth").accepts = { { verb = "Dig", minRank = 1 } }
			expect(table.concat(ContentValidator.validate(content), "\n")).toContain(
				"P-07: main-path puzzle solvable by only 1 element"
			)
		end)

		t.it("requires a Common solver on the main path", function()
			local content = bundle()
			find(content.world.interactables, "ConduitGate").accepts = { { verb = "Activate", minRank = 1 } }
			expect(table.concat(ContentValidator.validate(content), "\n")).toContain(
				"P-13: main-path puzzle has no Common solver"
			)
		end)

		t.it("detects quest prerequisite cycles and unknown prerequisites", function()
			local content = bundle()
			find(content.quests.list, "Q-001").prerequisites = { "Q-003" }
			find(content.quests.list, "Q-002").prerequisites = { "Q-001", "Q-404" }
			local report = table.concat(ContentValidator.validate(content), "\n")
			expect(report).toContain("prerequisite cycle")
			expect(report).toContain("unknown prerequisite Q-404")
		end)
	end)
end
