--!strict
--[[
	Procedural, original vertical-slice creature models (docs/06-architecture/ASSET_PIPELINE.md).

	Built from primitive parts at runtime, so the art is version-controlled as code, needs no uploads
	or Toolbox assets, and is cheap on mobile (≈ 15–25 parts per creature, no textures).

	Conventions (shared by all species, used by FollowerController / hatch reveal):
	- Model.PrimaryPart = "Root": invisible 1×1×1 part at the creature's feet-centre; facing -Z.
	- Height ≈ 2.4 studs at scale 1. All parts anchored, CanCollide/CanQuery/CanTouch off, Massless.
	- Attachments on Root: "Aura" (body centre), "Overhead" (above head), "Mouth" (ability origin).
	- Model attribute SpeciesId.

	Designs (original):
	- Sproutling (Nature): round leaf-green body, pale belly, two-leaf sprout on its head, leaf tail.
	- Emberpup (Fire): warm orange pup, cream muzzle, pointed ears, glowing flame tuft and tail tip.
	- Puddlet (Water): blue droplet body with a curled top, pale belly, fin ears, floating bubbles.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AssetManifest = require(ReplicatedStorage.Shared.Content.AssetManifest)

local CreatureModels = {}

type PartSpec = {
	name: string,
	shape: Enum.PartType?,
	size: Vector3,
	cframe: CFrame, -- relative to Root (feet centre)
	color: string,
	material: Enum.Material?,
	transparency: number?,
}

local function makePart(model: Model, root: BasePart, spec: PartSpec): Part
	local part = Instance.new("Part")
	part.Name = spec.name
	part.Shape = spec.shape or Enum.PartType.Block
	part.Size = spec.size
	part.Color = Color3.fromHex(spec.color)
	part.Material = spec.material or Enum.Material.SmoothPlastic
	part.Transparency = spec.transparency or 0
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CFrame = root.CFrame * spec.cframe
	part.Parent = model
	return part
end

local BALL = Enum.PartType.Ball
local CYL = Enum.PartType.Cylinder
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass

-- Two eyes with highlights, placed on the front (-Z) of a body centred at `centre` with radius r.
local function eyes(y: number, z: number, spacing: number, size: number): { PartSpec }
	local list: { PartSpec } = {}
	for _, side in { -1, 1 } do
		table.insert(list, {
			name = "Eye",
			shape = BALL,
			size = Vector3.one * size,
			cframe = CFrame.new(side * spacing, y, z),
			color = "#1E2230",
		})
		table.insert(list, {
			name = "EyeShine",
			shape = BALL,
			size = Vector3.one * size * 0.38,
			cframe = CFrame.new(side * spacing + 0.06, y + size * 0.18, z - size * 0.42),
			color = "#FFFFFF",
			material = NEON,
		})
	end
	return list
end

local function feet(color: string, spread: number): { PartSpec }
	local list: { PartSpec } = {}
	for _, side in { -1, 1 } do
		table.insert(list, {
			name = "Foot",
			shape = BALL,
			size = Vector3.new(0.55, 0.32, 0.7),
			cframe = CFrame.new(side * spread, 0.16, -0.15),
			color = color,
		})
	end
	return list
end

local function leaf(name: string, cframe: CFrame, length: number, color: string): PartSpec
	return { name = name, shape = BALL, size = Vector3.new(0.18, length * 0.45, length), cframe = cframe, color = color }
end

local SPECIES: { [string]: () -> { PartSpec } } = {
	-- Sproutling (CRT-001)
	["CRT-001"] = function(): { PartSpec }
		local parts: { PartSpec } = {
			{
				name = "Body",
				shape = BALL,
				size = Vector3.new(1.9, 1.75, 1.8),
				cframe = CFrame.new(0, 1.05, 0),
				color = "#5CC85C",
			},
			{
				name = "Belly",
				shape = BALL,
				size = Vector3.new(1.25, 1.15, 0.6),
				cframe = CFrame.new(0, 0.9, -0.62),
				color = "#D9F5B8",
			},
			{
				name = "Cheek",
				shape = BALL,
				size = Vector3.new(0.3, 0.2, 0.1),
				cframe = CFrame.new(-0.55, 1.12, -0.82),
				color = "#F5A6B8",
			},
			{
				name = "Cheek",
				shape = BALL,
				size = Vector3.new(0.3, 0.2, 0.1),
				cframe = CFrame.new(0.55, 1.12, -0.82),
				color = "#F5A6B8",
			},
			{
				name = "Stem",
				shape = CYL,
				size = Vector3.new(0.5, 0.14, 0.14),
				cframe = CFrame.new(0, 2.05, 0) * CFrame.Angles(0, 0, math.rad(90)),
				color = "#3E8E41",
			},
			leaf(
				"LeafLeft",
				CFrame.new(-0.42, 2.32, 0) * CFrame.Angles(0, math.rad(90), math.rad(-35)),
				1.0,
				"#7EDB5F"
			),
			leaf("LeafRight", CFrame.new(0.42, 2.32, 0) * CFrame.Angles(0, math.rad(90), math.rad(35)), 1.0, "#4FB847"),
			leaf("LeafTail", CFrame.new(0, 0.75, 0.95) * CFrame.Angles(math.rad(-50), 0, 0), 0.8, "#3E8E41"),
		}
		for _, spec in eyes(1.35, -0.78, 0.36, 0.34) do
			table.insert(parts, spec)
		end
		for _, spec in feet("#3E8E41", 0.5) do
			table.insert(parts, spec)
		end
		return parts
	end,
	-- Emberpup (CRT-002)
	["CRT-002"] = function(): { PartSpec }
		local parts: { PartSpec } = {
			{
				name = "Body",
				shape = BALL,
				size = Vector3.new(1.55, 1.35, 1.9),
				cframe = CFrame.new(0, 0.85, 0.2),
				color = "#FF7A3D",
			},
			{
				name = "Head",
				shape = BALL,
				size = Vector3.new(1.45, 1.35, 1.35),
				cframe = CFrame.new(0, 1.65, -0.55),
				color = "#FF8A4C",
			},
			{
				name = "Muzzle",
				shape = BALL,
				size = Vector3.new(0.85, 0.6, 0.6),
				cframe = CFrame.new(0, 1.45, -1.15),
				color = "#FFE3C2",
			},
			{
				name = "Nose",
				shape = BALL,
				size = Vector3.new(0.22, 0.16, 0.16),
				cframe = CFrame.new(0, 1.6, -1.44),
				color = "#3A1E16",
			},
			{
				name = "Chest",
				shape = BALL,
				size = Vector3.new(0.9, 0.8, 0.5),
				cframe = CFrame.new(0, 0.95, -0.62),
				color = "#FFE3C2",
			},
			{
				name = "EarLeft",
				size = Vector3.new(0.18, 0.6, 0.42),
				cframe = CFrame.new(-0.5, 2.35, -0.45) * CFrame.Angles(0, 0, math.rad(18)),
				color = "#D9532B",
			},
			{
				name = "EarRight",
				size = Vector3.new(0.18, 0.6, 0.42),
				cframe = CFrame.new(0.5, 2.35, -0.45) * CFrame.Angles(0, 0, math.rad(-18)),
				color = "#D9532B",
			},
			{
				name = "Flame",
				shape = BALL,
				size = Vector3.new(0.55, 0.75, 0.55),
				cframe = CFrame.new(0, 2.45, -0.5),
				color = "#FFB238",
				material = NEON,
			},
			{
				name = "FlameCore",
				shape = BALL,
				size = Vector3.new(0.3, 0.45, 0.3),
				cframe = CFrame.new(0, 2.6, -0.55),
				color = "#FFF1A8",
				material = NEON,
			},
			{
				name = "Tail",
				shape = CYL,
				size = Vector3.new(0.8, 0.22, 0.22),
				cframe = CFrame.new(0, 1.15, 1.25) * CFrame.Angles(0, math.rad(90), math.rad(55)),
				color = "#D9532B",
			},
			{
				name = "TailFlame",
				shape = BALL,
				size = Vector3.new(0.42, 0.55, 0.42),
				cframe = CFrame.new(0, 1.55, 1.5),
				color = "#FFB238",
				material = NEON,
			},
		}
		for _, spec in eyes(1.82, -1.12, 0.32, 0.28) do
			table.insert(parts, spec)
		end
		for _, side in { -1, 1 } do
			for _, z in { -0.35, 0.75 } do
				table.insert(parts, {
					name = "Leg",
					shape = CYL,
					size = Vector3.new(0.45, 0.3, 0.3),
					cframe = CFrame.new(side * 0.42, 0.22, z) * CFrame.Angles(0, 0, math.rad(90)),
					color = "#D9532B",
				})
			end
		end
		return parts
	end,
	-- Puddlet (CRT-003)
	["CRT-003"] = function(): { PartSpec }
		local parts: { PartSpec } = {
			{
				name = "Body",
				shape = BALL,
				size = Vector3.new(1.85, 1.7, 1.8),
				cframe = CFrame.new(0, 0.95, 0),
				color = "#3DA5FF",
			},
			{
				name = "Top",
				shape = BALL,
				size = Vector3.new(0.9, 0.9, 0.9),
				cframe = CFrame.new(0, 1.85, 0.1),
				color = "#3DA5FF",
			},
			{
				name = "Curl",
				shape = BALL,
				size = Vector3.new(0.45, 0.55, 0.45),
				cframe = CFrame.new(0, 2.3, 0.3) * CFrame.Angles(math.rad(-30), 0, 0),
				color = "#7CC4FF",
			},
			{
				name = "Belly",
				shape = BALL,
				size = Vector3.new(1.2, 1.05, 0.6),
				cframe = CFrame.new(0, 0.82, -0.62),
				color = "#CDEBFF",
			},
			{
				name = "FinLeft",
				size = Vector3.new(0.12, 0.55, 0.7),
				cframe = CFrame.new(-0.95, 1.25, 0.1) * CFrame.Angles(0, 0, math.rad(35)),
				color = "#1F7FD1",
			},
			{
				name = "FinRight",
				size = Vector3.new(0.12, 0.55, 0.7),
				cframe = CFrame.new(0.95, 1.25, 0.1) * CFrame.Angles(0, 0, math.rad(-35)),
				color = "#1F7FD1",
			},
			{
				name = "TailFin",
				size = Vector3.new(0.7, 0.12, 0.5),
				cframe = CFrame.new(0, 0.45, 1.0) * CFrame.Angles(math.rad(25), 0, 0),
				color = "#1F7FD1",
			},
			{
				name = "Bubble",
				shape = BALL,
				size = Vector3.one * 0.32,
				cframe = CFrame.new(0.75, 2.2, -0.2),
				color = "#E6F6FF",
				material = GLASS,
				transparency = 0.35,
			},
			{
				name = "Bubble",
				shape = BALL,
				size = Vector3.one * 0.2,
				cframe = CFrame.new(0.95, 2.6, -0.1),
				color = "#E6F6FF",
				material = GLASS,
				transparency = 0.35,
			},
		}
		for _, spec in eyes(1.25, -0.8, 0.36, 0.34) do
			table.insert(parts, spec)
		end
		table.insert(parts, {
			name = "Mouth",
			shape = BALL,
			size = Vector3.new(0.32, 0.14, 0.1),
			cframe = CFrame.new(0, 0.98, -0.9),
			color = "#1E2230",
		})
		return parts
	end,
}

function CreatureModels.has(speciesId: string): boolean
	return SPECIES[speciesId] ~= nil
end

-- Prepares an imported model (AssetManifest source = "Imported") to the shared conventions: Root
-- pivot, attachments, non-physical parts. Returns nil when the asset is missing or malformed, so the
-- caller falls back to the procedural model (a missing upload never breaks gameplay).
local function importedModel(speciesId: string): Model?
	local asset = AssetManifest.creatureAsset(speciesId)
	if asset.source ~= "Imported" then
		return nil
	end
	local assets = ReplicatedStorage:FindFirstChild(AssetManifest.ASSET_ROOT)
	local folder = if assets then assets:FindFirstChild(asset.folder) else nil
	local template = if folder then folder:FindFirstChild(asset.modelName) else nil
	if template == nil or not template:IsA("Model") then
		return nil
	end
	local model = template:Clone()
	local root = model:FindFirstChild(AssetManifest.ROOT_PART_NAME)
	if root == nil or not root:IsA("BasePart") then
		model:Destroy()
		return nil
	end
	model.PrimaryPart = root
	model:PivotTo(CFrame.identity)
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
			descendant.Massless = true
		end
	end
	model:SetAttribute("SpeciesId", speciesId)
	model:SetAttribute("AssetKey", asset.assetKey)
	return model
end

-- Builds a model at the origin (Root at CFrame.identity): imported asset if present, otherwise the
-- procedural original, otherwise a neutral placeholder.
function CreatureModels.build(speciesId: string, scale: number?): Model
	local imported = importedModel(speciesId)
	if imported then
		if scale and scale ~= 1 then
			imported:ScaleTo(scale)
		end
		return imported
	end
	local model = Instance.new("Model")
	model.Name = "Creature_" .. speciesId
	model:SetAttribute("SpeciesId", speciesId)
	model:SetAttribute("AssetKey", AssetManifest.creatureAsset(speciesId).assetKey)

	local root = Instance.new("Part")
	root.Name = AssetManifest.ROOT_PART_NAME
	root.Size = Vector3.one
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.Massless = true
	root.CFrame = CFrame.identity
	root.Parent = model
	model.PrimaryPart = root

	local builder = SPECIES[speciesId]
	local specs: { PartSpec } = if builder
		then builder()
		else {
			{
				name = "Body",
				shape = BALL,
				size = Vector3.new(1.6, 1.6, 1.6),
				cframe = CFrame.new(0, 0.9, 0),
				color = "#9AA5B1",
			},
		}
	for _, spec in specs do
		makePart(model, root, spec)
	end

	local offsets: { [string]: Vector3 } =
		{ Aura = Vector3.new(0, 1.1, 0), Overhead = Vector3.new(0, 3.0, 0), Mouth = Vector3.new(0, 1.3, -1.1) }
	for _, name in AssetManifest.CREATURE_ATTACHMENTS do
		local attachment = Instance.new("Attachment")
		attachment.Name = name
		attachment.Position = offsets[name] or Vector3.zero
		attachment.Parent = root
	end

	if scale and scale ~= 1 then
		model:ScaleTo(scale)
	end
	return model
end

-- Leaf Swirl aura (CSM-011): small leaves that FollowerController orbits around the "Aura" attachment.
function CreatureModels.buildAura(cosmeticId: string, colorHex: string, accentHex: string?): Model
	local model = Instance.new("Model")
	model.Name = "Aura_" .. cosmeticId
	for index = 1, 5 do
		local leafPart = Instance.new("Part")
		leafPart.Name = "Leaf" .. index
		leafPart.Shape = Enum.PartType.Ball
		leafPart.Size = Vector3.new(0.12, 0.28, 0.55)
		leafPart.Color = Color3.fromHex(if index % 2 == 0 and accentHex then accentHex else colorHex)
		leafPart.Material = Enum.Material.Neon
		leafPart.Anchored = true
		leafPart.CanCollide = false
		leafPart.CanQuery = false
		leafPart.CanTouch = false
		leafPart.Massless = true
		leafPart.CastShadow = false
		leafPart.Parent = model
	end
	return model
end

return CreatureModels
