--!strict
--[[
	AssetManifest — how gameplay content ids map to visual assets (docs/06-architecture/ASSET_PIPELINE.md §8).

	Gameplay never references a model, mesh, texture or sound directly: it uses content ids
	(CRT-###, EGG-*, CSM-###). This table maps those ids to presentation assets, so procedural
	placeholders can be swapped for imported Blender models later WITHOUT touching ownership,
	persistence or server logic (a creature instance stores only its speciesId).

	Model conventions (every creature model, procedural or imported):
	- A Model whose PrimaryPart is "Root": a 1×1×1 invisible part at the feet centre, facing -Z.
	- Height `heightStuds` at scale 1 (the follower scale is applied on top).
	- Attachments on Root named exactly CREATURE_ATTACHMENTS (aura centre, overhead UI, ability origin).
	- Every BasePart anchored, CanCollide/CanTouch/CanQuery = false, Massless (client-only visuals).
	- Imported models live in ReplicatedStorage.EggVerseAssets.<folder>.<modelName> (Studio-managed;
	  CRT-001 and EGG-MEADOW since Prompt 06.2). If the template is missing (e.g. a Rojo-only build)
	  the code builder in src/client/Art is used instead.
	- Animations are referenced by slot name; an empty table means "procedural bob/hop only".
	- Missing imported model at runtime -> the procedural builder -> a neutral placeholder.
	- `pipelineId` links an entry to its Blender source manifest
	  (assets/blender/manifests/<pipelineId>.asset.json, docs/08-art-production/ASSET_PIPELINE_BLENDER.md);
	  tests/specs/AssetPipeline.spec.luau keeps the two in sync. Flipping `source` to "Imported" is an
	  owner decision made only after the model is imported into Studio (ROBLOX_ASSET_IMPORT.md).

	Sounds: slots referenced by gameplay presentation. Values are placeholders using Roblox's built-in
	engine sounds (rbxasset://) until original audio is commissioned and approved by the owner (D-047).
]]

local DeepFreeze = require(script.Parent.Parent.Util.DeepFreeze)

export type Source = "Procedural" | "Imported"

export type ModelAsset = {
	assetKey: string, -- stable visual id, e.g. "creature.sproutling"
	source: Source,
	folder: string, -- ReplicatedStorage.EggVerseAssets.<folder>
	modelName: string, -- <folder>.<modelName> when imported
	heightStuds: number,
	animations: { [string]: string }, -- slot -> rbxassetid (Idle, Walk, Ability, Celebrate)
	textures: { [string]: string }, -- slot -> rbxassetid (optional; low-poly vertex colours preferred)
	pipelineId: string?, -- Blender pipeline asset id (assets/blender/manifests/<id>.asset.json), if any
}

export type SoundAsset = { asset: string, volume: number, speed: number }

local CREATURE_ATTACHMENTS = { "Aura", "Overhead", "Mouth" }
-- Attachment offsets on Root (studs, model space: +Y up, front -Z) used by the procedural builder and
-- for imported models that arrive without these attachments. Blender manifests use the same values
-- (RootAttachment/OverheadAttachment/MouthAttachment, D-056 aliases).
local ATTACHMENT_OFFSETS: { [string]: { number } } = {
	Aura = { 0, 1.1, 0 },
	Overhead = { 0, 3.0, 0 },
	Mouth = { 0, 1.3, -1.1 },
}
local ANIMATION_SLOTS = { "Idle", "Walk", "Ability", "Celebrate" }

local function creature(
	key: string,
	modelName: string,
	height: number,
	pipelineId: string?,
	source: Source?,
	animations: { [string]: string }?
): ModelAsset
	return {
		pipelineId = pipelineId,
		assetKey = "creature." .. key,
		source = source or "Procedural",
		folder = "Creatures",
		modelName = modelName,
		heightStuds = height,
		animations = animations or {},
		textures = {},
	}
end

-- Owner-published Animation assets (Prompt 06.2, D-080): verified by playback on the imported skeleton.
local SPROUTLING_CLIPS = {
	Idle = "rbxassetid://140125951536232", -- Sproutling_Idle, 2.0 s loop
	Walk = "rbxassetid://96425174223682", -- Sproutling_Walk, 1.0 s loop
}

local creatures: { [string]: ModelAsset } = {
	["CRT-001"] = creature("sproutling", "Sproutling", 2.4, "CRT-001_S1", "Imported", SPROUTLING_CLIPS),
	["CRT-002"] = creature("emberpup", "Emberpup", 2.4),
	["CRT-003"] = creature("puddlet", "Puddlet", 2.4),
}

local eggs: { [string]: ModelAsset } = {
	["EGG-MEADOW"] = {
		assetKey = "egg.meadow",
		source = "Imported",
		folder = "Eggs",
		modelName = "MeadowEgg",
		heightStuds = 2.2,
		pipelineId = "EGG-MEADOW",
		animations = {},
		textures = {},
	},
}

local cosmetics: { [string]: ModelAsset } = {
	["CSM-011"] = {
		assetKey = "cosmetic.leafSwirl",
		source = "Procedural",
		folder = "Cosmetics",
		modelName = "LeafSwirl",
		heightStuds = 0.6,
		animations = {},
		textures = {},
	},
}

local BUILTIN_TICK = "rbxasset://sounds/volume_slider.ogg"

local sounds: { [string]: SoundAsset } = {
	eggCollect = { asset = BUILTIN_TICK, volume = 0.6, speed = 1.5 },
	hatchCrack = { asset = BUILTIN_TICK, volume = 0.5, speed = 0.8 },
	hatchReveal = { asset = BUILTIN_TICK, volume = 0.7, speed = 1.9 },
	reward = { asset = BUILTIN_TICK, volume = 0.7, speed = 1.7 },
	ability = { asset = BUILTIN_TICK, volume = 0.5, speed = 1.2 },
	error = { asset = BUILTIN_TICK, volume = 0.4, speed = 0.6 },
	uiClick = { asset = BUILTIN_TICK, volume = 0.3, speed = 1 },
}

local function placeholderCreature(speciesId: string): ModelAsset
	return {
		assetKey = "creature.placeholder." .. speciesId,
		source = "Procedural",
		folder = "Creatures",
		modelName = "Placeholder",
		heightStuds = 2,
		animations = {},
		textures = {},
	}
end

local AssetManifest = DeepFreeze({
	CREATURE_ATTACHMENTS = CREATURE_ATTACHMENTS,
	ATTACHMENT_OFFSETS = ATTACHMENT_OFFSETS,
	ANIMATION_SLOTS = ANIMATION_SLOTS,
	ROOT_PART_NAME = "Root",
	ASSET_ROOT = "EggVerseAssets",
	creatures = creatures,
	eggs = eggs,
	cosmetics = cosmetics,
	sounds = sounds,
})

-- Manifest entry for a species; unknown species get a neutral placeholder (never an error).
local function creatureAsset(speciesId: string): ModelAsset
	return AssetManifest.creatures[speciesId] or placeholderCreature(speciesId)
end

return {
	CREATURE_ATTACHMENTS = AssetManifest.CREATURE_ATTACHMENTS,
	ATTACHMENT_OFFSETS = AssetManifest.ATTACHMENT_OFFSETS,
	ANIMATION_SLOTS = AssetManifest.ANIMATION_SLOTS,
	ROOT_PART_NAME = AssetManifest.ROOT_PART_NAME,
	ASSET_ROOT = AssetManifest.ASSET_ROOT,
	creatures = AssetManifest.creatures,
	eggs = AssetManifest.eggs,
	cosmetics = AssetManifest.cosmetics,
	sounds = AssetManifest.sounds,
	creatureAsset = creatureAsset,
}
