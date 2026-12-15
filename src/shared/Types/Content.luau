--!strict
--[[
	Typed contracts for configuration-driven content. Identifiers are the stable IDs from the
	Phase 1 design documents (CRT-###, EGG-*, Q-###, P-##) and must never be renumbered.
]]

export type Rarity = "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary" | "Mythical" | "Secret"

export type Element = "Fire" | "Water" | "Ice" | "Earth" | "Nature" | "Electric" | "Air" | "Light" | "Shadow" | "Cosmic"

-- Functional ability verbs (docs/06-architecture/ABILITY_FRAMEWORK.md §3).
export type Verb =
	"Burn"
	| "Melt"
	| "Soak"
	| "Freeze"
	| "Push"
	| "Dig"
	| "Grow"
	| "Activate"
	| "Gust"
	| "Fly"
	| "Swim"
	| "Illuminate"
	| "Reveal"
	| "Dash"
	| "Span"

export type Attributes = { power: number, agility: number, spirit: number }

export type SpeciesDefinition = {
	id: string,
	name: string,
	element: Element,
	rarity: Rarity,
	base: Attributes,
	abilityId: string,
	isStarter: boolean,
}

export type AbilityDefinition = {
	id: string,
	name: string,
	verbs: { Verb },
	baseCooldownSeconds: number,
	rangeStuds: number,
	baseDurationSeconds: number?,
}

export type TierWeights = { [Rarity]: number }

export type EggDefinition = {
	id: string,
	name: string,
	-- Integer percentages; each table must sum to 100.
	tierWeights: TierWeights,
	variants: { [string]: TierWeights }?,
	pools: { [Rarity]: { string } },
	countsTowardHatchLuck: boolean,
}

export type EggOverride = {
	tierWeights: TierWeights,
	pools: { [Rarity]: { string } },
}

export type CosmeticSlot = "Skin" | "Color" | "Aura" | "Trail" | "Accessory" | "Wings" | "HatchEffect"

export type CosmeticDefinition = {
	id: string,
	name: string,
	slot: CosmeticSlot,
	-- Cosmetics never change gameplay power (D-010); visual parameters only.
	visual: { kind: string, colorHex: string, accentHex: string? },
}

export type VerbRequirement = { verb: Verb, minRank: number }

export type InteractableDefinition = {
	id: string,
	accepts: { VerbRequirement },
	acceptsAnyVerb: boolean?,
}

export type PuzzleDefinition = {
	id: string,
	zoneId: string,
	interactableId: string,
	mainPath: boolean,
	requiresAllStarters: boolean?,
	shared: boolean?,
}

export type QuestKind = "Tutorial" | "Main" | "Side"

export type QuestDefinition = {
	id: string,
	name: string,
	kind: QuestKind,
	prerequisites: { string },
	minPlayerLevel: number,
}

return {}
