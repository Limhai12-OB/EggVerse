--!strict
-- Source: docs/02-game-design/CREATURE_CATALOG.md (EV-GD-004). Public data.

local DeepFreeze = require(script.Parent.Parent.Util.DeepFreeze)
local ContentTypes = require(script.Parent.Parent.Types.Content)

type SpeciesDefinition = ContentTypes.SpeciesDefinition

local species: { SpeciesDefinition } = {
	{
		id = "CRT-001",
		name = "Sproutling",
		element = "Nature",
		rarity = "Common",
		base = { power = 9, agility = 9, spirit = 12 },
		abilityId = "ABL-001",
		isStarter = true,
	},
	{
		id = "CRT-002",
		name = "Emberpup",
		element = "Fire",
		rarity = "Common",
		base = { power = 12, agility = 10, spirit = 8 },
		abilityId = "ABL-002",
		isStarter = true,
	},
	{
		id = "CRT-003",
		name = "Puddlet",
		element = "Water",
		rarity = "Common",
		base = { power = 8, agility = 10, spirit = 12 },
		abilityId = "ABL-003",
		isStarter = true,
	},
	{
		id = "CRT-004",
		name = "Pebblit",
		element = "Earth",
		rarity = "Common",
		base = { power = 12, agility = 7, spirit = 11 },
		abilityId = "ABL-004",
		isStarter = false,
	},
	{
		id = "CRT-005",
		name = "Breezle",
		element = "Air",
		rarity = "Common",
		base = { power = 7, agility = 14, spirit = 9 },
		abilityId = "ABL-005",
		isStarter = false,
	},
	{
		id = "CRT-006",
		name = "Zappip",
		element = "Electric",
		rarity = "Uncommon",
		base = { power = 11, agility = 15, spirit = 10 },
		abilityId = "ABL-006",
		isStarter = false,
	},
	{
		id = "CRT-007",
		name = "Frostling",
		element = "Ice",
		rarity = "Uncommon",
		base = { power = 10, agility = 10, spirit = 16 },
		abilityId = "ABL-007",
		isStarter = false,
	},
	{
		id = "CRT-008",
		name = "Mossback",
		element = "Earth",
		rarity = "Uncommon",
		base = { power = 16, agility = 7, spirit = 13 },
		abilityId = "ABL-008",
		isStarter = false,
	},
	{
		id = "CRT-009",
		name = "Glowcap",
		element = "Nature",
		rarity = "Uncommon",
		base = { power = 9, agility = 11, spirit = 16 },
		abilityId = "ABL-009",
		isStarter = false,
	},
	{
		id = "CRT-010",
		name = "Gliderwing",
		element = "Air",
		rarity = "Rare",
		base = { power = 11, agility = 18, spirit = 13 },
		abilityId = "ABL-010",
		isStarter = false,
	},
	{
		id = "CRT-011",
		name = "Rivertail",
		element = "Water",
		rarity = "Rare",
		base = { power = 13, agility = 15, spirit = 14 },
		abilityId = "ABL-011",
		isStarter = false,
	},
	{
		id = "CRT-012",
		name = "Cindermole",
		element = "Fire",
		rarity = "Rare",
		base = { power = 18, agility = 10, spirit = 14 },
		abilityId = "ABL-012",
		isStarter = false,
	},
	{
		id = "CRT-013",
		name = "Voltstag",
		element = "Electric",
		rarity = "Epic",
		base = { power = 18, agility = 18, spirit = 12 },
		abilityId = "ABL-013",
		isStarter = false,
	},
	{
		id = "CRT-014",
		name = "Lumiwisp",
		element = "Light",
		rarity = "Epic",
		base = { power = 12, agility = 16, spirit = 20 },
		abilityId = "ABL-014",
		isStarter = false,
	},
	{
		id = "CRT-015",
		name = "Verdantis",
		element = "Nature",
		rarity = "Legendary",
		base = { power = 20, agility = 16, spirit = 20 },
		abilityId = "ABL-015",
		isStarter = false,
	},
}

-- Attribute budget per rarity (CREATURE_SYSTEM §5).
local attributeBudget: { [ContentTypes.Rarity]: number } = {
	Common = 30,
	Uncommon = 36,
	Rare = 42,
	Epic = 48,
	Legendary = 56,
	Mythical = 64,
	Secret = 64,
}

return DeepFreeze({
	list = species,
	attributeBudget = attributeBudget,
	-- Species granted deterministically at the 14-species collection milestone (EGG_SYSTEM §9).
	collectionRewardSpeciesId = "CRT-015",
})
