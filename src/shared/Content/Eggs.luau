--!strict
--[[
	Source: docs/02-game-design/EGG_SYSTEM.md §4–§6 (EV-GD-002).
	Odds are PUBLIC by design (shown to players). The server performs every roll.
	All eggs are earned through play; none are purchasable (D-002).
]]

local DeepFreeze = require(script.Parent.Parent.Util.DeepFreeze)
local ContentTypes = require(script.Parent.Parent.Types.Content)

type EggDefinition = ContentTypes.EggDefinition

local guardianFirstClear: ContentTypes.TierWeights = { Epic = 90, Legendary = 10 }

local eggs: { EggDefinition } = {
	{
		id = "EGG-MEADOW",
		name = "Meadow Egg",
		tierWeights = { Common = 60, Uncommon = 30, Rare = 9, Epic = 1 },
		pools = {
			Common = { "CRT-001", "CRT-005" },
			Uncommon = { "CRT-009", "CRT-008" },
			Rare = { "CRT-010" },
			Epic = { "CRT-014" },
		},
		countsTowardHatchLuck = true,
	},
	{
		id = "EGG-BROOK",
		name = "Brook Egg",
		tierWeights = { Common = 60, Uncommon = 30, Rare = 9, Epic = 1 },
		pools = {
			Common = { "CRT-003", "CRT-005" },
			Uncommon = { "CRT-007", "CRT-006" },
			Rare = { "CRT-011" },
			Epic = { "CRT-013" },
		},
		countsTowardHatchLuck = true,
	},
	{
		id = "EGG-BURROW",
		name = "Burrow Egg",
		tierWeights = { Common = 55, Uncommon = 32, Rare = 11, Epic = 2 },
		pools = {
			Common = { "CRT-004", "CRT-002" },
			Uncommon = { "CRT-008", "CRT-006" },
			Rare = { "CRT-012" },
			Epic = { "CRT-013" },
		},
		countsTowardHatchLuck = true,
	},
	{
		id = "EGG-GLIMMER",
		name = "Glimmer Egg",
		tierWeights = { Uncommon = 45, Rare = 40, Epic = 13, Legendary = 2 },
		pools = {
			Uncommon = { "CRT-006", "CRT-007", "CRT-008", "CRT-009" },
			Rare = { "CRT-010", "CRT-011", "CRT-012" },
			Epic = { "CRT-013", "CRT-014" },
			Legendary = { "CRT-015" },
		},
		countsTowardHatchLuck = false,
	},
	{
		id = "EGG-GUARDIAN",
		name = "Guardian Egg",
		tierWeights = { Rare = 60, Epic = 32, Legendary = 8 },
		variants = {
			FirstClear = guardianFirstClear,
		},
		pools = {
			Rare = { "CRT-010", "CRT-011", "CRT-012" },
			Epic = { "CRT-013", "CRT-014" },
			Legendary = { "CRT-015" },
		},
		countsTowardHatchLuck = false,
	},
}

return DeepFreeze({
	list = eggs,
	hatchLuck = {
		rarePlusGuaranteeAt = 10,
		epicGuaranteeAt = 50,
	},
	newSpeciesWeight = 2,
	knownSpeciesWeight = 1,
	starterSpeciesIds = { "CRT-001", "CRT-002", "CRT-003" },
	--[[
		Vertical slice (M0.5) override, docs/07-engineering/VERTICAL_SLICE_PLAN.md §2 and D-035:
		the Meadow Egg hatches only the three starters while the slice has no other species art.
		Odds stay public and are validated like any egg table (weights sum to 100, species exist,
		and every species here must solve the tutorial puzzle P-01 so hatching can never block it).
		Remove this table to restore the full MVP Meadow pool.
	]]
	verticalSlice = {
		["EGG-MEADOW"] = {
			tierWeights = { Common = 100 },
			pools = { Common = { "CRT-001", "CRT-002", "CRT-003" } },
		},
	},
})
