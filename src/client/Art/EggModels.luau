--!strict
--[[
	Procedural egg visuals (original). Meadow Egg: cream shell with leaf-green spots and a soft glow,
	so it reads clearly against grass on small screens. Anchored, non-colliding, no textures.
]]

local EggModels = {}

local function part(model: Model, name: string, shape: Enum.PartType, size: Vector3, cframe: CFrame, color: string)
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
	p.CanQuery = true -- ProximityPrompt line-of-sight / clicks
	p.Parent = model
	return p
end

-- Returns a Model whose PrimaryPart "Shell" is centred at the origin (bottom at y = -1).
function EggModels.build(eggTypeId: string): Model
	local model = Instance.new("Model")
	model.Name = "Egg_" .. eggTypeId
	model:SetAttribute("EggTypeId", eggTypeId)
	local shell = part(model, "Shell", Enum.PartType.Ball, Vector3.new(1.5, 2, 1.5), CFrame.identity, "#FFF4DC")
	model.PrimaryPart = shell
	local spots: { { offset: Vector3, diameter: number } } = {
		{ offset = Vector3.new(0.55, 0.35, -0.45), diameter = 0.42 },
		{ offset = Vector3.new(-0.6, -0.1, -0.35), diameter = 0.36 },
		{ offset = Vector3.new(0.05, 0.75, -0.5), diameter = 0.3 },
		{ offset = Vector3.new(-0.2, -0.45, 0.65), diameter = 0.4 },
		{ offset = Vector3.new(0.6, -0.3, 0.45), diameter = 0.32 },
	}
	for index, spot in spots do
		part(
			model,
			"Spot" .. index,
			Enum.PartType.Ball,
			Vector3.new(spot.diameter, spot.diameter, spot.diameter * 0.4),
			CFrame.lookAt(spot.offset, spot.offset * 2),
			"#7BC86C"
		)
	end
	local light = Instance.new("PointLight")
	light.Color = Color3.fromHex("#FFF1B0")
	light.Brightness = 1.2
	light.Range = 8
	light.Parent = shell
	return model
end

return EggModels
