-- Client presentation RULES (pure modules only; no Instances): first-session objectives and
-- guidance, HUD view-model, notification stacking, the asset manifest conventions, and that every
-- localization key used in src/ exists. UI components themselves are verified in Studio playtests.
return function(t, shim)
	local fs = require("@lune/fs")
	local Objectives = shim.module("StarterPlayer/StarterPlayerScripts/Client/Objectives")
	local HudViewModel = shim.module("StarterPlayer/StarterPlayerScripts/Client/UI/HudViewModel")
	local ToastQueue = shim.module("StarterPlayer/StarterPlayerScripts/Client/UI/ToastQueue")
	local AssetManifest = shim.module("ReplicatedStorage/Shared/Content/AssetManifest")
	local ContentIndex = shim.module("ReplicatedStorage/Shared/Content/ContentIndex")
	local Strings = shim.module("ReplicatedStorage/Shared/Localization/Strings")
	local expect = t.expect

	local STARTERS = { "CRT-001", "CRT-002", "CRT-003" }

	local function state(overrides)
		local value = {
			ready = true,
			coins = 0,
			eggs = {},
			eggTotal = 0,
			eggCapacity = 50,
			creatures = {},
			creatureCapacity = 100,
			equipped = {},
			cosmeticsOwned = {},
			puzzles = {},
			speciesDiscovered = 0,
			stats = { eggsCollected = 0, eggsHatched = 0, abilitiesUsed = 0 },
			reducedMotion = false,
		}
		for key, v in overrides or {} do
			value[key] = v
		end
		return value
	end

	local function creature(id, speciesId, equipped, aura)
		return {
			id = id,
			speciesId = speciesId,
			level = 1,
			stage = 1,
			equipped = equipped,
			aura = aura,
			obtainedAt = 1,
		}
	end

	t.describe("First-session objectives", function()
		t.it("walks collect -> hatch -> equip -> puzzle -> chest -> cosmetic -> done", function()
			expect(Objectives.current(state())).toBe("collect")
			expect(Objectives.current(state({ eggTotal = 1, eggs = { ["EGG-MEADOW"] = 1 } }))).toBe("hatch")
			local owned = { creature("a", "CRT-001", false) }
			expect(Objectives.current(state({ creatures = owned }))).toBe("equip")
			local equipped = { creature("a", "CRT-001", true) }
			expect(Objectives.current(state({ creatures = equipped, equipped = { "a" } }))).toBe("puzzle")
			local solved = { ["P-01"] = { solved = true, rewardClaimed = false } }
			expect(Objectives.current(state({ creatures = equipped, equipped = { "a" }, puzzles = solved }))).toBe(
				"chest"
			)
			local claimed = { ["P-01"] = { solved = true, rewardClaimed = true } }
			expect(Objectives.current(state({
				creatures = equipped,
				equipped = { "a" },
				puzzles = claimed,
				cosmeticsOwned = { "CSM-011" },
			}))).toBe("cosmetic")
			expect(Objectives.current(state({
				creatures = { creature("a", "CRT-001", true, "CSM-011") },
				equipped = { "a" },
				puzzles = claimed,
				cosmeticsOwned = { "CSM-011" },
			}))).toBe("done")
		end)

		t.it("recovers from unusual states without blocking", function()
			-- Unequipped after solving: equip again first (needed to use abilities later).
			local solved = { ["P-01"] = { solved = true, rewardClaimed = false } }
			expect(Objectives.current(state({ creatures = { creature("a", "CRT-002", false) }, puzzles = solved }))).toBe(
				"equip"
			)
			-- Eggs left over after hatching do not send the player back to the Hatchery.
			expect(Objectives.current(state({
				eggTotal = 3,
				creatures = { creature("a", "CRT-003", true) },
				equipped = { "a" },
			}))).toBe("puzzle")
		end)

		t.it("guidance names the equipped ability and points markers / highlights correctly", function()
			for _, speciesId in STARTERS do
				local guidance = Objectives.describe(state({
					creatures = { creature("a", speciesId, true) },
					equipped = { "a" },
				}))
				local ability = ContentIndex.abilities[ContentIndex.species[speciesId].abilityId]
				expect(guidance.objective).toBe("puzzle")
				expect(guidance.params.ability).toBe(ability.name)
				expect(guidance.marker).toBe("marker.puzzle")
				expect(guidance.highlight).toBe("ability")
			end
			expect(Objectives.describe(state()).marker).toBe("marker.collect")
			local equipGuidance = Objectives.describe(state({ creatures = { creature("a", "CRT-001", false) } }))
			expect(equipGuidance.marker).toBeNil()
			expect(equipGuidance.highlight).toBe("creatures")
		end)
	end)

	t.describe("HUD view-model", function()
		t.it("ability button: disabled without a creature, cooldown, then ready", function()
			local none = HudViewModel.ability(state(), 100, 0)
			expect(none.enabled).toBe(false)
			expect(none.reason).toBe("noCreature")
			local s = state({ creatures = { creature("a", "CRT-002", true) }, equipped = { "a" } })
			local cooling = HudViewModel.ability(s, 100, 103.5)
			expect(cooling.enabled).toBe(false)
			expect(cooling.reason).toBe("cooldown")
			expect(cooling.remaining).toBeCloseTo(3.5, 1e-9)
			expect(cooling.name).toBe("Ember Snap")
			local ready = HudViewModel.ability(s, 104, 103.5)
			expect(ready.enabled).toBe(true)
			expect(ready.element).toBe("Fire")
		end)

		t.it("hatch view shows the count and the same odds the server uses", function()
			local view = HudViewModel.hatch(state({ eggs = { ["EGG-MEADOW"] = 2 } }), "EGG-MEADOW")
			expect(view.count).toBe(2)
			expect(view.canHatch).toBe(true)
			expect(#view.odds).toBe(3)
			local total = 0
			for _, line in view.odds do
				total += line.percent
			end
			expect(total).toBeCloseTo(100, 0.2)
			local afterDiscovery =
				HudViewModel.hatch(state({ creatures = { creature("a", "CRT-001", false) } }), "EGG-MEADOW")
			expect(afterDiscovery.canHatch).toBe(false)
			expect(afterDiscovery.odds[1].speciesId).toBe("CRT-001")
			expect(afterDiscovery.odds[1].percent).toBe(20)
			expect(afterDiscovery.odds[2].percent).toBe(40)
		end)

		t.it("marker distance is in whole metres and never zero", function()
			expect(HudViewModel.metres(0)).toBe(1)
			expect(HudViewModel.metres(100)).toBe(28)
		end)
	end)

	t.describe("Notification stacking", function()
		t.it("shows at most two, queues the rest, and drops duplicates", function()
			local queue = ToastQueue.new(2, 4)
			expect(ToastQueue.push(queue, "a", "info")).toBe(true)
			expect(ToastQueue.push(queue, "a", "info")).toBe(false)
			ToastQueue.push(queue, "b", "info")
			ToastQueue.push(queue, "c", "info")
			local shown = ToastQueue.take(queue)
			expect(#shown).toBe(2)
			expect(shown[1].text).toBe("a")
			expect(#ToastQueue.take(queue)).toBe(0)
			expect(ToastQueue.push(queue, "b", "info")).toBe(false) -- still on screen
			ToastQueue.finish(queue, shown[1].id)
			local next = ToastQueue.take(queue)
			expect(#next).toBe(1)
			expect(next[1].text).toBe("c")
		end)

		t.it("errors jump ahead of waiting info and the queue is bounded", function()
			local queue = ToastQueue.new(1, 3)
			ToastQueue.push(queue, "on screen", "info")
			ToastQueue.take(queue)
			ToastQueue.push(queue, "i1", "info")
			ToastQueue.push(queue, "i2", "info")
			ToastQueue.push(queue, "e1", "error")
			ToastQueue.push(queue, "i3", "info") -- over capacity: oldest info (i1) is dropped
			expect(#queue.waiting).toBe(3)
			expect(queue.waiting[1].text).toBe("e1")
			expect(queue.waiting[2].text).toBe("i2")
			expect(queue.waiting[3].text).toBe("i3")
		end)
	end)

	t.describe("Asset manifest (Blender-ready conventions)", function()
		t.it("every starter has a creature entry with the shared conventions", function()
			for _, speciesId in STARTERS do
				local asset = AssetManifest.creatures[speciesId]
				expect(asset).toBeTruthy()
				expect(string.match(asset.assetKey, "^creature%.%a+$")).toBeTruthy()
				expect(asset.heightStuds > 0).toBe(true)
				expect(asset.source == "Procedural" or asset.source == "Imported").toBe(true)
				expect(asset.folder).toBe("Creatures")
				expect(#asset.modelName > 0).toBe(true)
				for slot in asset.animations do
					expect(table.find(AssetManifest.ANIMATION_SLOTS, slot) ~= nil).toBe(true)
				end
			end
		end)

		t.it("ids map to real content and unknown species fall back to a placeholder", function()
			for speciesId in AssetManifest.creatures do
				expect(ContentIndex.species[speciesId]).toBeTruthy()
			end
			for eggId in AssetManifest.eggs do
				expect(ContentIndex.eggs[eggId]).toBeTruthy()
			end
			for cosmeticId in AssetManifest.cosmetics do
				expect(ContentIndex.cosmetics[cosmeticId]).toBeTruthy()
			end
			-- Every slice asset is listed (starters, the Meadow Egg, the Leaf Swirl reward).
			for _, speciesId in { "CRT-001", "CRT-002", "CRT-003" } do
				expect(AssetManifest.creatures[speciesId]).toBeTruthy()
			end
			expect(AssetManifest.eggs["EGG-MEADOW"]).toBeTruthy()
			expect(AssetManifest.cosmetics["CSM-011"]).toBeTruthy()
			local placeholder = AssetManifest.creatureAsset("CRT-999")
			expect(placeholder.source).toBe("Procedural")
			expect(placeholder.modelName).toBe("Placeholder")
			expect(table.concat(AssetManifest.CREATURE_ATTACHMENTS, ",")).toBe("Aura,Overhead,Mouth")
			expect(AssetManifest.ROOT_PART_NAME).toBe("Root")
		end)

		t.it("asset keys are unique and sounds use engine or asset ids only", function()
			local seen = {}
			for _, group in { AssetManifest.creatures, AssetManifest.eggs, AssetManifest.cosmetics } do
				for _, asset in group do
					expect(seen[asset.assetKey]).toBeNil()
					seen[asset.assetKey] = true
				end
			end
			for slot, sound in AssetManifest.sounds do
				local valid = sound.asset == ""
					or string.match(sound.asset, "^rbxasset://") ~= nil
					or string.match(sound.asset, "^rbxassetid://%d+$") ~= nil
				expect(valid).toBe(true)
				expect(sound.volume > 0 and sound.volume <= 1).toBe(true)
				expect(type(slot)).toBe("string")
			end
		end)
	end)

	t.describe("Localization coverage", function()
		local en = Strings.tables.en
		local PREFIXES = {
			"hud",
			"objective",
			"prompt",
			"panel",
			"sign",
			"marker",
			"toast",
			"error",
			"kick",
			"ability",
			"rarity",
			"element",
			"dev",
		}

		local function scan(dir, found)
			for _, entry in fs.readDir(dir) do
				local path = dir .. "/" .. entry
				if fs.isDir(path) then
					scan(path, found)
				elseif string.match(entry, "%.luau$") and entry ~= "Strings.luau" then
					local source = fs.readFile(path)
					for literal in string.gmatch(source, '"([%w%._%-]+)"') do
						local prefix = string.match(literal, "^(%a+)%.")
						if prefix and table.find(PREFIXES, prefix) and not string.match(literal, "%.$") then
							found[literal] = path
						end
					end
				end
			end
			return found
		end

		t.it("every literal key used in src/ exists in the English table", function()
			local missing = {}
			for key, path in scan("src", {}) do
				if en[key] == nil then
					table.insert(missing, key .. " (" .. path .. ")")
				end
			end
			table.sort(missing)
			expect(table.concat(missing, ", ")).toBe("")
		end)

		t.it("dynamic keys exist: objectives, markers, starter abilities, rarity and element", function()
			for _, objective in { "collect", "hatch", "equip", "puzzle", "chest", "cosmetic", "done" } do
				expect(en["objective." .. objective]).toBeTruthy()
			end
			for _, marker in { "collect", "hatch", "puzzle", "chest" } do
				expect(en["marker." .. marker]).toBeTruthy()
			end
			for _, speciesId in STARTERS do
				local species = ContentIndex.species[speciesId]
				expect(en["ability." .. species.abilityId .. ".desc"]).toBeTruthy()
				expect(en["rarity." .. species.rarity]).toBeTruthy()
				expect(en["element." .. species.element]).toBeTruthy()
			end
		end)
	end)
end
