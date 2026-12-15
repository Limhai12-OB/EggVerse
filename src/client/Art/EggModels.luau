--!strict
--[[
	Procedural egg visuals (original; AssetManifest "egg.meadow").

	Meadow Egg silhouette (Prompt 04 — "eggs looked like plain white spheres"):
	- egg profile: a wide lower shell plus a narrower crown, so the top is visibly pointed;
	- a leaf-green zig-zag band around the middle and a two-leaf sprout on top (meadow identity);
	- warm cream shell with a soft peach underside: reads against grass, distinct from the grey
	  stone egg statue at the Hatchery (decoration must never look collectible);
	- no PointLight or neon (the old glow was too bright); EggController adds a soft ground ring.
	Model pivot: shell centre at the origin, bottom at y ≈ -1.05. Anchored, non-colliding parts.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AssetManifest = require(ReplicatedStorage.Shared.Content.AssetManifest)
local AssetResolver = require(script.Parent.AssetResolver)

local EggModels = {}

local function part(
	model: Model,
	name: string,
	shape: Enum.PartType,
	size: Vector3,
	cframe: CFrame,
	color: string
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape
	p.Size = size
	p.CFrame = cframe
	p.Color = Color3.fromHex(color)
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = true -- ProximityPrompt raycasts
	p.CastShadow = false
	p.Parent = model
	return p
end

local BALL = Enum.PartType.Ball

-- Imported egg (Root at the base centre, as exported by the Blender pipeline), re-pivoted so it
-- behaves exactly like the procedural egg: the model pivot is the shell centre, at the origin.
local function importedEgg(eggTypeId: string): Model?
	local asset = AssetManifest.eggs[eggTypeId]
	if asset == nil then
		return nil
	end
	local model = AssetResolver.instantiate(asset, nil)
	if model == nil then
		return nil
	end
	local root = model.PrimaryPart :: BasePart
	root.PivotOffset = CFrame.new(0, asset.heightStuds / 2, 0)
	model:PivotTo(CFrame.identity)
	model.Name = "Egg_" .. eggTypeId
	model:SetAttribute("EggTypeId", eggTypeId)
	return model
end

-- Returns a Model whose pivot (PrimaryPart "Shell", or "Root" for an imported egg) is the shell
-- centre at the origin.
function EggModels.build(eggTypeId: string): Model
	local imported = importedEgg(eggTypeId)
	if imported then
		return imported
	end
	local model = Instance.new("Model")
	model.Name = "Egg_" .. eggTypeId
	model:SetAttribute("EggTypeId", eggTypeId)
	model:SetAttribute("AssetKey", "egg.meadow")

	local shell = part(model, "Shell", BALL, Vector3.new(1.7, 1.75, 1.7), CFrame.new(0, -0.18, 0), "#FFF1D6")
	model.PrimaryPart = shell
	part(model, "Crown", BALL, Vector3.new(1.3, 1.6, 1.3), CFrame.new(0, 0.38, 0), "#FFF1D6")
	part(model, "Underside", BALL, Vector3.new(1.62, 0.9, 1.62), CFrame.new(0, -0.62, 0), "#FFD9B8")

	-- Zig-zag band: small diamonds alternating up/down around the widest part of the shell.
	local count = 10
	for index = 0, count - 1 do
		local angle = index / count * math.pi * 2
		local y = if index % 2 == 0 then 0.02 else -0.22
		local radius = 0.84
		local position = Vector3.new(math.cos(angle) * radius, y, math.sin(angle) * radius)
		part(
			model,
			"Band" .. index,
			Enum.PartType.Block,
			Vector3.new(0.34, 0.34, 0.12),
			CFrame.lookAt(position, position * 2) * CFrame.Angles(0, 0, math.rad(45)),
			"#5DBB4F"
		)
	end

	-- Two-leaf sprout on the crown.
	part(
		model,
		"Stem",
		Enum.PartType.Cylinder,
		Vector3.new(0.35, 0.12, 0.12),
		CFrame.new(0, 1.18, 0) * CFrame.Angles(0, 0, math.rad(90)),
		"#3E8E3A"
	)
	for _, side in { -1, 1 } do
		part(
			model,
			"Leaf",
			BALL,
			Vector3.new(0.5, 0.14, 0.28),
			CFrame.new(side * 0.24, 1.36, 0) * CFrame.Angles(0, 0, math.rad(side * 25)),
			"#6FD35A"
		)
	end
	return model
end

return EggModels
