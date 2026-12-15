--!strict
--[[
	Source: docs/02-game-design/CREATURE_CATALOG.md + docs/06-architecture/ABILITY_FRAMEWORK.md.
	Rank effects (R2/R3) and passives are added when the ability framework is implemented.
]]

local DeepFreeze = require(script.Parent.Parent.Util.DeepFreeze)
local ContentTypes = require(script.Parent.Parent.Types.Content)

type AbilityDefinition = ContentTypes.AbilityDefinition

local abilities: { AbilityDefinition } = {
	{
		id = "ABL-001",
		name = "Vine Call",
		verbs = { "Grow" },
		baseCooldownSeconds = 6,
		rangeStuds = 12,
		baseDurationSeconds = 30,
	},
	{ id = "ABL-002", name = "Ember Snap", verbs = { "Burn" }, baseCooldownSeconds = 5, rangeStuds = 10 },
	{ id = "ABL-003", name = "Splash Jet", verbs = { "Soak" }, baseCooldownSeconds = 5, rangeStuds = 14 },
	{ id = "ABL-004", name = "Dig", verbs = { "Dig" }, baseCooldownSeconds = 6, rangeStuds = 6 },
	{ id = "ABL-005", name = "Gust", verbs = { "Gust" }, baseCooldownSeconds = 4, rangeStuds = 16 },
	{
		id = "ABL-006",
		name = "Spark Link",
		verbs = { "Activate" },
		baseCooldownSeconds = 8,
		rangeStuds = 12,
		baseDurationSeconds = 20,
	},
	{
		id = "ABL-007",
		name = "Frost Step",
		verbs = { "Freeze" },
		baseCooldownSeconds = 7,
		rangeStuds = 14,
		baseDurationSeconds = 20,
	},
	{ id = "ABL-008", name = "Heave", verbs = { "Push" }, baseCooldownSeconds = 7, rangeStuds = 8 },
	{
		id = "ABL-009",
		name = "Lumen Spores",
		verbs = { "Illuminate" },
		baseCooldownSeconds = 9,
		rangeStuds = 25,
		baseDurationSeconds = 30,
	},
	{ id = "ABL-010", name = "Updraft", verbs = { "Fly" }, baseCooldownSeconds = 10, rangeStuds = 0 },
	{
		id = "ABL-011",
		name = "Dive Bubble",
		verbs = { "Swim" },
		baseCooldownSeconds = 12,
		rangeStuds = 0,
		baseDurationSeconds = 30,
	},
	{ id = "ABL-012", name = "Burrow Blaze", verbs = { "Melt" }, baseCooldownSeconds = 8, rangeStuds = 6 },
	{ id = "ABL-013", name = "Thunder Dash", verbs = { "Dash", "Activate" }, baseCooldownSeconds = 9, rangeStuds = 30 },
	{
		id = "ABL-014",
		name = "Truthlight",
		verbs = { "Reveal", "Illuminate" },
		baseCooldownSeconds = 10,
		rangeStuds = 30,
		baseDurationSeconds = 20,
	},
	{
		id = "ABL-015",
		name = "Bloom Bridge",
		verbs = { "Span", "Grow" },
		baseCooldownSeconds = 12,
		rangeStuds = 60,
		baseDurationSeconds = 60,
	},
}

return DeepFreeze({ list = abilities })
