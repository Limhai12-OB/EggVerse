--!strict
--[[
	GreenValleyBuilder — reproducible construction of the vertical-slice Green Valley area.

	DEV TOOL, EDIT MODE ONLY. Lives in ServerStorage.EggVerseDevTools (never required by game code,
	never replicated to clients). Run from Studio (command bar or Studio MCP `execute_luau`, Edit):

		require(game.ServerStorage.EggVerseDevTools.GreenValleyBuilder:Clone()).build()

	Why: world content is Studio-managed (ADR-0002) and the place file is git-ignored, so the world
	must be recoverable from Git. This module is the source of truth for the slice world; the saved
	place is a convenience copy. Re-running is idempotent: it rebuilds Workspace.World.GreenValley,
	the terrain inside the play area, the spawn and the lighting.

	Layout (forward = -Z, ground top at y = 0, ~180 × 210 studs):
	- Z-01 Sunrise Village plaza + spawn ............. (0, 0, 0)
	- Hatchery (EV_Station "Hatchery") ............... (34, 0, -12)
	- Egg Meadow, 5 personal Meadow Egg spawns ....... z -26 … -66
	- Sprout Path between rock ridges ................ z -78 … -100
	- P-01 Bramble Knot (EV_Interactable) ............ (0, 0, -100), fills the only doorway (KnotArch)
	- Reward glade + Reward Chest (EV_RewardChest) ... (0, 0, -128)
	Boundaries: sheer rock cliffs (22 studs) + invisible walls flush with the arch pillars + a cap
	wall above the arch, so the glade is sealed on the z = -100 plane except through the knot
	(D-045; verified by the geometric seal test in AI_AGENT_WORKFLOW §9).
	Art direction: bright stylised low-poly (ART_DIRECTION): saturated greens, warm path, soft light.
]]

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local GreenValleyBuilder = {}

-- Terrain surface height. Smooth-terrain voxel rounding puts the grass surface above the filled
-- block, so build() measures it with a raycast after filling terrain (it is y = 2 in practice).
local GROUND = 0
local BOUNDS = { minX = -90, maxX = 90, minZ = -158, maxZ = 40 }

local rng = Random.new(20261215) -- fixed seed: identical layout every build

local function hex(value: string): Color3
	return Color3.fromHex(value)
end

local function part(props: {
	name: string,
	parent: Instance,
	size: Vector3,
	cframe: CFrame,
	color: string,
	material: Enum.Material?,
	shape: Enum.PartType?,
	collide: boolean?,
	transparency: number?,
}): Part
	local p = Instance.new("Part")
	p.Name = props.name
	p.Anchored = true
	p.Size = props.size
	p.CFrame = props.cframe
	p.Color = hex(props.color)
	p.Material = props.material or Enum.Material.SmoothPlastic
	p.Shape = props.shape or Enum.PartType.Block
	p.CanCollide = if props.collide == nil then true else props.collide
	p.Transparency = props.transparency or 0
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = props.parent
	return p
end

local function model(name: string, parent: Instance): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

local function sign(parent: Instance, name: string, signKey: string, cframe: CFrame, width: number)
	local signModel = model(name, parent)
	for _, x in { -width / 2 + 0.4, width / 2 - 0.4 } do
		part({
			name = "Post",
			parent = signModel,
			size = Vector3.new(0.6, 5, 0.6),
			cframe = cframe * CFrame.new(x, 2.5, 0),
			color = "#8A5A3B",
			material = Enum.Material.Wood,
		})
	end
	local board = part({
		name = "Board",
		parent = signModel,
		size = Vector3.new(width, 2.4, 0.5),
		cframe = cframe * CFrame.new(0, 4.4, 0),
		color = "#E9C98B",
		material = Enum.Material.Wood,
	})
	board:SetAttribute("SignKey", signKey)
	CollectionService:AddTag(board, "EV_Sign")
	signModel.PrimaryPart = board
end

-- Three tree silhouettes (rounded oak cluster, tiered pine, slim birch) so the tree line does not
-- read as repeated spheres (Prompt 04 owner feedback). Style is chosen by the seeded rng.
local function trunk(parent: Instance, position: Vector3, height: number, width: number, color: string)
	part({
		name = "Trunk",
		parent = parent,
		size = Vector3.new(height, width, width),
		cframe = CFrame.new(position + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		color = color,
		material = Enum.Material.Wood,
		shape = Enum.PartType.Cylinder,
	})
end

local function oak(treeModel: Model, position: Vector3, scale: number)
	local trunkHeight = 5 * scale
	trunk(treeModel, position, trunkHeight, 1.7 * scale, "#7A4E2D")
	local greens = { "#4FB847", "#5CC85C", "#3E9E43", "#6FD35A" }
	-- A wide, flattened cluster: one big crown plus 3 offset lobes of different sizes.
	local lobes = {
		{ offset = Vector3.new(0, 1.6, 0), size = Vector3.new(7.5, 5.2, 7.5) },
		{ offset = Vector3.new(2.6, 0.6, 1.2), size = Vector3.new(4.6, 3.6, 4.6) },
		{ offset = Vector3.new(-2.4, 0.9, -1.4), size = Vector3.new(5, 3.8, 5) },
		{ offset = Vector3.new(0.4, 3.6, -0.6), size = Vector3.new(4.2, 3.2, 4.2) },
	}
	for _, lobe in lobes do
		part({
			name = "Canopy",
			parent = treeModel,
			size = lobe.size * scale,
			cframe = CFrame.new(position + Vector3.new(0, trunkHeight, 0) + lobe.offset * scale)
				* CFrame.Angles(0, rng:NextNumber(0, math.pi), 0),
			color = greens[rng:NextInteger(1, #greens)],
			shape = Enum.PartType.Ball,
		})
	end
end

local function pine(treeModel: Model, position: Vector3, scale: number)
	local trunkHeight = 3 * scale
	trunk(treeModel, position, trunkHeight + 2 * scale, 1.2 * scale, "#6B4226")
	local greens = { "#2F7D46", "#3B8F50", "#2C6E40" }
	local color = greens[rng:NextInteger(1, #greens)]
	local turn = rng:NextNumber(0, math.pi / 2)
	-- Low-poly tiers: square slabs turned 45° and tapering upward.
	for tier = 0, 3 do
		local width = (7 - tier * 1.6) * scale
		part({
			name = "Tier",
			parent = treeModel,
			size = Vector3.new(width, 2.2 * scale, width),
			cframe = CFrame.new(position + Vector3.new(0, trunkHeight + tier * 2 * scale, 0))
				* CFrame.Angles(0, turn + tier * math.rad(45), 0),
			color = color,
		})
	end
end

local function birch(treeModel: Model, position: Vector3, scale: number)
	local trunkHeight = 7 * scale
	trunk(treeModel, position, trunkHeight, 1 * scale, "#EDE6DA")
	part({
		name = "Canopy",
		parent = treeModel,
		size = Vector3.new(4.2, 6.5, 4.2) * scale,
		cframe = CFrame.new(position + Vector3.new(0, trunkHeight + 1.5 * scale, 0)),
		color = if rng:NextNumber() < 0.5 then "#9BD65B" else "#B5E06A",
		shape = Enum.PartType.Ball,
	})
end

local function tree(parent: Instance, position: Vector3, scale: number)
	local treeModel = model("Tree", parent)
	local roll = rng:NextNumber()
	if roll < 0.45 then
		oak(treeModel, position, scale)
	elseif roll < 0.8 then
		pine(treeModel, position, scale)
	else
		birch(treeModel, position, scale)
	end
end

-- A low cluster of 2–3 squashed lobes instead of one ball.
local function bush(parent: Instance, position: Vector3, scale: number)
	local colors = { "#3E9E43", "#58B84E", "#4CAF50" }
	for index = 1, rng:NextInteger(2, 3) do
		local width = rng:NextNumber(2.4, 3.6) * scale
		part({
			name = "Bush",
			parent = parent,
			size = Vector3.new(width, width * 0.7, width),
			cframe = CFrame.new(
				position
					+ Vector3.new(rng:NextNumber(-1.3, 1.3) * scale, width * 0.3, rng:NextNumber(-1.3, 1.3) * scale)
			),
			color = colors[(index % #colors) + 1],
			shape = Enum.PartType.Ball,
		})
	end
end

local function flowers(parent: Instance, centre: Vector3, count: number, radius: number)
	local colors = { "#FF7EB6", "#FFD23F", "#FFFFFF", "#B58CFF", "#FF9F45" }
	for _ = 1, count do
		local angle = rng:NextNumber(0, math.pi * 2)
		local distance = rng:NextNumber(0, radius)
		local position = centre + Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
		part({
			name = "Flower",
			parent = parent,
			size = Vector3.new(0.9, 0.5, 0.9),
			cframe = CFrame.new(position + Vector3.new(0, 0.6, 0)),
			color = colors[rng:NextInteger(1, #colors)],
			shape = Enum.PartType.Ball,
			collide = false,
		})
	end
end

local function rock(parent: Instance, position: Vector3, size: Vector3)
	part({
		name = "Rock",
		parent = parent,
		size = size,
		cframe = CFrame.new(position)
			* CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, math.pi), rng:NextNumber(-0.3, 0.3)),
		color = if rng:NextNumber() < 0.5 then "#8C96A3" else "#A3ADB8",
		material = Enum.Material.Slate,
	})
end

local function buildTerrain()
	local terrain = workspace.Terrain
	-- Tall animated grass hides eggs and followers and is off-style for the low-poly look.
	terrain.Decoration = false
	local centre = Vector3.new((BOUNDS.minX + BOUNDS.maxX) / 2, 0, (BOUNDS.minZ + BOUNDS.maxZ) / 2)
	local width = BOUNDS.maxX - BOUNDS.minX + 80
	local depth = BOUNDS.maxZ - BOUNDS.minZ + 80
	-- Clear the area (idempotent), then lay grass with its top at y = 0.
	terrain:FillBlock(CFrame.new(centre + Vector3.new(0, 20, 0)), Vector3.new(width, 80, depth), Enum.Material.Air)
	terrain:FillBlock(CFrame.new(centre + Vector3.new(0, -8, 0)), Vector3.new(width, 16, depth), Enum.Material.Grass)
	task.wait()
	-- Warm dirt paths: plaza -> meadow -> Sprout Path -> glade, and plaza -> Hatchery.
	local paths: { { cframe: CFrame, size: Vector3 } } = {
		{ cframe = CFrame.new(0, -2, -40), size = Vector3.new(10, 4, 84) },
		{ cframe = CFrame.new(0, -2, -112), size = Vector3.new(10, 4, 40) },
		{ cframe = CFrame.new(17, -2, -6) * CFrame.Angles(0, math.rad(-20), 0), size = Vector3.new(8, 4, 34) },
	}
	for _, path in paths do
		terrain:FillBlock(path.cframe, path.size, Enum.Material.Ground)
	end
	terrain:FillCylinder(CFrame.new(0, -2, 0), 4, 20, Enum.Material.Pavement)
	-- Sheer rock cliffs (22 studs above the grass) with a single 14-stud gateway at the Bramble Knot
	-- (z = -100). No sloped mounds next to the gap: in Prompt 03 the rounded rock beside the gap let
	-- players climb onto the knot barrier and drop into the glade (Prompt 04 bypass fix, D-045).
	terrain:FillBlock(CFrame.new(-50, 12, -100), Vector3.new(86, 24, 10), Enum.Material.Rock)
	terrain:FillBlock(CFrame.new(50, 12, -100), Vector3.new(86, 24, 10), Enum.Material.Rock)
	-- Rolling hills along the outer edge (visual boundary).
	for x = BOUNDS.minX, BOUNDS.maxX, 24 do
		terrain:FillBall(Vector3.new(x, -2, BOUNDS.minZ - 6), 20, Enum.Material.Grass)
		terrain:FillBall(Vector3.new(x, -2, BOUNDS.maxZ + 6), 20, Enum.Material.Grass)
	end
	for z = BOUNDS.minZ, BOUNDS.maxZ, 24 do
		terrain:FillBall(Vector3.new(BOUNDS.minX - 6, -2, z), 20, Enum.Material.Grass)
		terrain:FillBall(Vector3.new(BOUNDS.maxX + 6, -2, z), 20, Enum.Material.Grass)
	end
	-- Small pond beside the meadow.
	terrain:FillCylinder(CFrame.new(-52, -3, -30), 6, 12, Enum.Material.Water)
	task.wait()
end

local function buildBoundaries(root: Instance)
	local walls = Instance.new("Folder")
	walls.Name = "Boundaries"
	walls.Parent = root
	local height = 60
	local specs = {
		{ Vector3.new(0, height / 2, BOUNDS.minZ), Vector3.new(BOUNDS.maxX - BOUNDS.minX, height, 2) },
		{ Vector3.new(0, height / 2, BOUNDS.maxZ), Vector3.new(BOUNDS.maxX - BOUNDS.minX, height, 2) },
		{
			Vector3.new(BOUNDS.minX, height / 2, (BOUNDS.minZ + BOUNDS.maxZ) / 2),
			Vector3.new(2, height, BOUNDS.maxZ - BOUNDS.minZ),
		},
		{
			Vector3.new(BOUNDS.maxX, height / 2, (BOUNDS.minZ + BOUNDS.maxZ) / 2),
			Vector3.new(2, height, BOUNDS.maxZ - BOUNDS.minZ),
		},
		-- Ridge walls either side of the Sprout Path gateway (no walking around the Bramble Knot).
		-- Their inner edges (x = ±7) overlap the knot barrier (x = ±9): no corner gap to squeeze or climb.
		{ Vector3.new(-48.5, height / 2, -100), Vector3.new(83, height, 6) },
		{ Vector3.new(48.5, height / 2, -100), Vector3.new(83, height, 6) },
		-- Above the stone arch: the gateway can only be passed underneath, through the knot.
		{ Vector3.new(0, GROUND + 20 + (height - GROUND - 20) / 2, -100), Vector3.new(18, height - GROUND - 20, 6) },
	}
	for index, spec in specs do
		part({
			name = "Wall" .. index,
			parent = walls,
			size = spec[2],
			cframe = CFrame.new(spec[1]),
			color = "#FFFFFF",
			transparency = 1,
		})
	end
end

local function buildPlaza(root: Instance)
	local plaza = model("Z01_SunriseVillage", root)
	plaza:SetAttribute("ZoneId", "Z-01")
	part({
		name = "PlazaStone",
		parent = plaza,
		size = Vector3.new(0.6, 30, 30),
		cframe = CFrame.new(0, GROUND + 0.3, 0) * CFrame.Angles(0, 0, math.rad(90)),
		color = "#E7DCC8",
		material = Enum.Material.Cobblestone,
		shape = Enum.PartType.Cylinder,
	})
	local spawnLocation = Instance.new("SpawnLocation")
	spawnLocation.Name = "GreenValleySpawn"
	spawnLocation.Anchored = true
	spawnLocation.Size = Vector3.new(8, 1, 8)
	spawnLocation.CFrame = CFrame.lookAt(Vector3.new(0, GROUND + 0.6, 4), Vector3.new(0, GROUND + 0.6, -10))
	spawnLocation.Color = hex("#F6E7B0")
	spawnLocation.Material = Enum.Material.SmoothPlastic
	spawnLocation.Duration = 0
	spawnLocation.Neutral = true
	spawnLocation.TopSurface = Enum.SurfaceType.Smooth
	local decal = spawnLocation:FindFirstChildWhichIsA("Decal")
	if decal then
		decal:Destroy()
	end
	spawnLocation.Parent = plaza
	-- Great Oak landmark behind the spawn.
	tree(plaza, Vector3.new(-14, GROUND, 10), 1.8)
	tree(plaza, Vector3.new(15, GROUND, 12), 1.3)
	sign(plaza, "WelcomeSign", "sign.welcome", CFrame.new(-7, GROUND, -12) * CFrame.Angles(0, math.rad(20), 0), 12)
	flowers(plaza, Vector3.new(0, GROUND, 0), 18, 14)
	-- Lanterns around the plaza.
	for index = 0, 5 do
		local angle = index / 6 * math.pi * 2 + 0.3
		local position = Vector3.new(math.cos(angle) * 16, GROUND, math.sin(angle) * 16)
		part({
			name = "LanternPost",
			parent = plaza,
			size = Vector3.new(0.5, 6, 0.5),
			cframe = CFrame.new(position + Vector3.new(0, 3, 0)),
			color = "#5B4636",
			material = Enum.Material.Wood,
		})
		local lamp = part({
			name = "Lamp",
			parent = plaza,
			size = Vector3.new(1.2, 1.2, 1.2),
			cframe = CFrame.new(position + Vector3.new(0, 6.4, 0)),
			color = "#FFE59E",
			material = Enum.Material.Glass,
			shape = Enum.PartType.Ball,
		})
		local light = Instance.new("PointLight")
		light.Range = 10
		light.Brightness = 0.5
		light.Color = hex("#FFE2A0")
		light.Parent = lamp
	end
end

local function buildHatchery(root: Instance)
	local hatchery = model("Hatchery", root)
	local centre = Vector3.new(34, GROUND, -12)
	local base = part({
		name = "Pedestal",
		parent = hatchery,
		size = Vector3.new(2, 14, 14),
		cframe = CFrame.new(centre + Vector3.new(0, 1, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		color = "#D9CBB0",
		material = Enum.Material.Limestone,
		shape = Enum.PartType.Cylinder,
	})
	part({
		name = "Nest",
		parent = hatchery,
		size = Vector3.new(1.4, 9, 9),
		cframe = CFrame.new(centre + Vector3.new(0, 2.6, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		color = "#B9853F",
		material = Enum.Material.WoodPlanks,
		shape = Enum.PartType.Cylinder,
	})
	-- Carved stone egg statue (not a collectible: stone material, banded, much larger than a
	-- Meadow Egg, fixed on the nest) so decoration is never confused with pick-ups.
	local display = part({
		name = "EggStatue",
		parent = hatchery,
		size = Vector3.new(4.4, 5.8, 4.4),
		cframe = CFrame.new(centre + Vector3.new(0, 5.9, 0)),
		color = "#D8CFC0",
		material = Enum.Material.Limestone,
		shape = Enum.PartType.Ball,
	})
	for _, band in { { y = 5.2, width = 4.5, color = "#E9B949" }, { y = 6.9, width = 3.9, color = "#5CC85C" } } do
		part({
			name = "StatueBand",
			parent = hatchery,
			size = Vector3.new(0.45, band.width, band.width),
			cframe = CFrame.new(centre + Vector3.new(0, band.y, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			color = band.color,
			material = Enum.Material.SmoothPlastic,
			shape = Enum.PartType.Cylinder,
		})
	end
	for index = 0, 7 do
		local angle = index / 8 * math.pi * 2
		part({
			name = "Crystal",
			parent = hatchery,
			size = Vector3.new(0.8, 2.6, 0.8),
			cframe = CFrame.new(centre + Vector3.new(math.cos(angle) * 6, 3, math.sin(angle) * 6))
				* CFrame.Angles(0, angle, math.rad(12)),
			color = if index % 2 == 0 then "#9BE7FF" else "#B8F08A",
			material = Enum.Material.Glass,
			transparency = 0.15,
		})
	end
	local glow = Instance.new("PointLight")
	glow.Range = 14
	glow.Brightness = 0.6
	glow.Color = hex("#FFF1B0")
	glow.Parent = display
	-- Canopy roof on four posts: a readable landmark from the plaza.
	for _, offset in { Vector3.new(-7, 0, -7), Vector3.new(7, 0, -7), Vector3.new(-7, 0, 7), Vector3.new(7, 0, 7) } do
		part({
			name = "RoofPost",
			parent = hatchery,
			size = Vector3.new(1, 12, 1),
			cframe = CFrame.new(centre + offset + Vector3.new(0, 6, 0)),
			color = "#8A5A3B",
			material = Enum.Material.Wood,
		})
	end
	-- Two-tone tiered roof with an egg finial and pennants: a silhouette unique to the Hatchery.
	part({
		name = "Roof",
		parent = hatchery,
		size = Vector3.new(18, 1.2, 18),
		cframe = CFrame.new(centre + Vector3.new(0, 12.6, 0)),
		color = "#E76F51",
		material = Enum.Material.SmoothPlastic,
	})
	part({
		name = "RoofTrim",
		parent = hatchery,
		size = Vector3.new(18.6, 0.5, 18.6),
		cframe = CFrame.new(centre + Vector3.new(0, 12, 0)),
		color = "#FFF4DC",
	})
	part({
		name = "RoofTop",
		parent = hatchery,
		size = Vector3.new(12, 2, 12),
		cframe = CFrame.new(centre + Vector3.new(0, 14, 0)) * CFrame.Angles(0, math.rad(45), 0),
		color = "#F4A261",
	})
	part({
		name = "RoofCrown",
		parent = hatchery,
		size = Vector3.new(6, 1.6, 6),
		cframe = CFrame.new(centre + Vector3.new(0, 15.8, 0)),
		color = "#E76F51",
	})
	part({
		name = "Finial",
		parent = hatchery,
		size = Vector3.new(1.8, 2.4, 1.8),
		cframe = CFrame.new(centre + Vector3.new(0, 17.8, 0)),
		color = "#F2C94C",
		shape = Enum.PartType.Ball,
	})
	local pennantColors = { "#5CC85C", "#3DA5FF", "#FF7A3D", "#F2C94C" }
	for index, offset in { Vector3.new(-7, 0, -7), Vector3.new(7, 0, -7), Vector3.new(-7, 0, 7), Vector3.new(7, 0, 7) } do
		local pennant = Instance.new("WedgePart")
		pennant.Name = "Pennant"
		pennant.Anchored = true
		pennant.Size = Vector3.new(0.2, 1.6, 2.4)
		pennant.CFrame = CFrame.new(centre + offset + Vector3.new(0, 11, 0))
			* CFrame.Angles(0, math.atan2(offset.X, offset.Z), 0)
			* CFrame.new(0, 0, 1.2)
		pennant.Color = hex(pennantColors[index])
		pennant.Material = Enum.Material.Fabric
		pennant.CanCollide = false
		pennant.Parent = hatchery
	end
	hatchery.PrimaryPart = base
	hatchery.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	hatchery:SetAttribute("StationId", "Hatchery")
	CollectionService:AddTag(hatchery, "EV_Station")
	sign(
		root,
		"HatcherySign",
		"sign.hatchery",
		CFrame.new(centre + Vector3.new(-11, 0, 4)) * CFrame.Angles(0, math.rad(-70), 0),
		10
	)
	-- Name board under the roof edge facing the plaza (readable from spawn).
	local towardPlaza = (Vector3.new(0, centre.Y, 0) - centre).Unit
	local boardPosition = centre + towardPlaza * 9.4 + Vector3.new(0, 10.6, 0)
	local board = part({
		name = "NameBoard",
		parent = hatchery,
		size = Vector3.new(11, 2.6, 0.5),
		cframe = CFrame.lookAt(boardPosition, boardPosition + towardPlaza),
		color = "#FFF4DC",
		material = Enum.Material.Wood,
	})
	board:SetAttribute("SignKey", "sign.hatchery")
	CollectionService:AddTag(board, "EV_Sign")
end

local EGG_SPAWNS = {
	{ id = "GV-EGG-01", position = Vector3.new(-20, 0, -30) },
	{ id = "GV-EGG-02", position = Vector3.new(18, 0, -36) },
	{ id = "GV-EGG-03", position = Vector3.new(-32, 0, -52) },
	{ id = "GV-EGG-04", position = Vector3.new(28, 0, -56) },
	{ id = "GV-EGG-05", position = Vector3.new(-6, 0, -66) },
}

local function buildMeadow(root: Instance)
	local meadow = model("Z03_EggMeadow", root)
	meadow:SetAttribute("ZoneId", "Z-03")
	local spawns = Instance.new("Folder")
	spawns.Name = "EggSpawns"
	spawns.Parent = meadow
	for _, entry in EGG_SPAWNS do
		local spec = { id = entry.id, position = entry.position + Vector3.new(0, GROUND, 0) }
		local marker = part({
			name = spec.id,
			parent = spawns,
			size = Vector3.new(1, 1, 1),
			cframe = CFrame.new(spec.position + Vector3.new(0, 0.5, 0)),
			color = "#FFFFFF",
			transparency = 1,
			collide = false,
		})
		marker.CanQuery = false
		marker.CanTouch = false
		marker:SetAttribute("SpawnId", spec.id)
		marker:SetAttribute("EggTypeId", "EGG-MEADOW")
		marker:SetAttribute("ZoneId", "Z-03")
		CollectionService:AddTag(marker, "EV_EggSpawnPoint")
		-- Soft grass nest so the spot reads as "an egg goes here".
		part({
			name = "Nest",
			parent = meadow,
			size = Vector3.new(0.4, 4, 4),
			cframe = CFrame.new(spec.position + Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			color = "#C9A66B",
			material = Enum.Material.Grass,
			shape = Enum.PartType.Cylinder,
			collide = false,
		})
		flowers(meadow, spec.position, 6, 5)
	end
	sign(meadow, "MeadowSign", "sign.meadow", CFrame.new(8, GROUND, -22) * CFrame.Angles(0, math.rad(-15), 0), 10)
	for _ = 1, 10 do
		bush(meadow, Vector3.new(rng:NextNumber(-70, 70), GROUND, rng:NextNumber(-80, -24)), rng:NextNumber(0.7, 1.3))
	end
end

local function buildSproutPath(root: Instance)
	local path = model("Z02_SproutPath", root)
	path:SetAttribute("ZoneId", "Z-02")
	sign(path, "PathSign", "sign.sproutPath", CFrame.new(9, GROUND, -86) * CFrame.Angles(0, math.rad(-10), 0), 10)
	for _, x in { -20, -28, 20, 28 } do
		rock(path, Vector3.new(x, GROUND + 2, -94 + rng:NextNumber(-3, 3)), Vector3.new(6, 5, 5))
	end

	-- Stone gateway arch over the gap: makes the puzzle entrance readable from the meadow and closes
	-- the top of the gap (with the invisible cap in Boundaries). Not part of the knot, so it stays.
	local centre = Vector3.new(0, GROUND, -100)
	local arch = model("KnotArch", path)
	part({
		name = "Lintel",
		parent = arch,
		size = Vector3.new(22, 4, 7),
		cframe = CFrame.new(centre + Vector3.new(0, 18, 0)),
		color = "#8C96A3",
		material = Enum.Material.Slate,
	})
	for _, x in { -8.2, 8.2 } do
		part({
			name = "Pillar",
			parent = arch,
			size = Vector3.new(2.4, 16, 7.4),
			cframe = CFrame.new(centre + Vector3.new(x, 8, 0)),
			color = "#A3ADB8",
			material = Enum.Material.Slate,
		})
	end
	part({
		name = "Keystone",
		parent = arch,
		size = Vector3.new(3, 3, 0.6),
		cframe = CFrame.new(centre + Vector3.new(0, 18, -3.8)),
		color = "#5CC85C",
		material = Enum.Material.Slate,
	})

	-- P-01 Bramble Knot: a wall of thorny vines filling the whole gateway, with an invisible barrier
	-- from the ground to the arch (16 studs; Prompt 03's 12-stud barrier could be jumped over).
	local knot = model("BrambleKnot", path)
	local barrier = part({
		name = "Barrier",
		parent = knot,
		size = Vector3.new(18, 16, 4),
		cframe = CFrame.new(centre + Vector3.new(0, 8, 0)),
		color = "#2F5D2A",
		transparency = 1,
	})
	local vineColors = { "#2F5D2A", "#3B6E2F", "#5A3A22", "#466B2C" }
	for index = 1, 20 do
		local y = rng:NextNumber(1, 15)
		local tilt = rng:NextNumber(-0.9, 0.9)
		part({
			name = "Vine" .. index,
			parent = knot,
			size = Vector3.new(rng:NextNumber(12, 16), rng:NextNumber(0.9, 1.6), rng:NextNumber(0.9, 1.6)),
			cframe = CFrame.new(centre + Vector3.new(rng:NextNumber(-1.5, 1.5), y, rng:NextNumber(-1, 1)))
				* CFrame.Angles(rng:NextNumber(-0.4, 0.4), rng:NextNumber(-0.5, 0.5), tilt),
			color = vineColors[rng:NextInteger(1, #vineColors)],
			material = Enum.Material.Grass,
			shape = Enum.PartType.Cylinder,
			collide = false,
		})
	end
	for index = 1, 24 do
		part({
			name = "Thorn" .. index,
			parent = knot,
			size = Vector3.new(0.4, 1.4, 0.4),
			cframe = CFrame.new(
				centre + Vector3.new(rng:NextNumber(-6.5, 6.5), rng:NextNumber(1, 15), rng:NextNumber(-1.5, 1.5))
			) * CFrame.Angles(rng:NextNumber(-1.2, 1.2), 0, rng:NextNumber(-1.2, 1.2)),
			color = "#C9B27C",
			collide = false,
		})
	end
	for index = 1, 4 do
		part({
			name = "Berry" .. index,
			parent = knot,
			size = Vector3.one * 0.9,
			cframe = CFrame.new(centre + Vector3.new(rng:NextNumber(-6, 6), rng:NextNumber(2, 14), -1.6)),
			color = "#D7263D",
			shape = Enum.PartType.Ball,
			collide = false,
		})
	end
	knot.PrimaryPart = barrier
	knot.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	knot:SetAttribute("InteractableId", "P01-BRAMBLE")
	knot:SetAttribute("InteractableType", "BrambleKnot")
	knot:SetAttribute("PuzzleId", "P-01")
	knot:SetAttribute("ZoneId", "Z-02")
	CollectionService:AddTag(knot, "EV_Interactable")
	for _, x in { -12, 12 } do
		rock(path, Vector3.new(x, GROUND + 1, -94), Vector3.new(3.2, 2.4, 3))
	end
	sign(path, "KnotSign", "sign.bramble", CFrame.new(-11, GROUND, -88) * CFrame.Angles(0, math.rad(15), 0), 12)
end

local function buildGlade(root: Instance)
	local glade = model("RewardGlade", root)
	glade:SetAttribute("ZoneId", "Z-02")
	local centre = Vector3.new(0, GROUND, -130)
	flowers(glade, centre, 30, 18)
	for _, offset in
		{ Vector3.new(-22, 0, 6), Vector3.new(22, 0, 2), Vector3.new(-16, 0, -18), Vector3.new(18, 0, -16) }
	do
		tree(glade, centre + offset, rng:NextNumber(1, 1.4))
	end

	local chest = model("RewardChest", glade)
	local base = part({
		name = "Base",
		parent = chest,
		size = Vector3.new(5, 3, 3.4),
		cframe = CFrame.new(centre + Vector3.new(0, 1.5, 0)),
		color = "#9C6B3F",
		material = Enum.Material.WoodPlanks,
	})
	part({
		name = "Lid",
		parent = chest,
		size = Vector3.new(5.2, 1.2, 3.6),
		cframe = CFrame.new(centre + Vector3.new(0, 3.6, 0)),
		color = "#B07A47",
		material = Enum.Material.WoodPlanks,
	})
	for _, x in { -2.1, 2.1 } do
		part({
			name = "Trim",
			parent = chest,
			size = Vector3.new(0.4, 4.4, 3.7),
			cframe = CFrame.new(centre + Vector3.new(x, 2.2, 0)),
			color = "#F2C94C",
			material = Enum.Material.Metal,
		})
	end
	part({
		name = "Lock",
		parent = chest,
		size = Vector3.new(0.8, 1, 0.3),
		cframe = CFrame.new(centre + Vector3.new(0, 2.8, -1.85)),
		color = "#F2C94C",
		material = Enum.Material.Metal,
	})
	local glow = Instance.new("PointLight")
	glow.Range = 12
	glow.Brightness = 0.6
	glow.Color = hex("#FFE59E")
	glow.Parent = base
	chest.PrimaryPart = base
	chest.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	chest:SetAttribute("ChestId", "CHEST-P01")
	chest:SetAttribute("RewardId", "RWD-P01")
	CollectionService:AddTag(chest, "EV_RewardChest")
	sign(glade, "GladeSign", "sign.glade", CFrame.new(9, GROUND, -114) * CFrame.Angles(0, math.rad(-12), 0), 11)
end

local function buildScenery(root: Instance)
	local scenery = model("Scenery", root)
	-- Tree line along the edges, leaving the play spaces open.
	for _ = 1, 26 do
		local side = rng:NextInteger(1, 4)
		local position: Vector3
		if side == 1 then
			position = Vector3.new(
				rng:NextNumber(BOUNDS.minX + 6, BOUNDS.minX + 22),
				GROUND,
				rng:NextNumber(BOUNDS.minZ + 8, BOUNDS.maxZ - 8)
			)
		elseif side == 2 then
			position = Vector3.new(
				rng:NextNumber(BOUNDS.maxX - 22, BOUNDS.maxX - 6),
				GROUND,
				rng:NextNumber(BOUNDS.minZ + 8, BOUNDS.maxZ - 8)
			)
		elseif side == 3 then
			position = Vector3.new(
				rng:NextNumber(BOUNDS.minX + 8, BOUNDS.maxX - 8),
				GROUND,
				rng:NextNumber(BOUNDS.maxZ - 16, BOUNDS.maxZ - 6)
			)
		else
			position = Vector3.new(
				rng:NextNumber(BOUNDS.minX + 8, BOUNDS.maxX - 8),
				GROUND,
				rng:NextNumber(BOUNDS.minZ + 6, BOUNDS.minZ + 16)
			)
		end
		tree(scenery, position, rng:NextNumber(0.9, 1.5))
	end
	for _ = 1, 8 do
		rock(
			scenery,
			Vector3.new(rng:NextNumber(-80, 80), GROUND + 1, rng:NextNumber(-150, 30)),
			Vector3.new(4, 3, 4) * rng:NextNumber(0.6, 1.4)
		)
	end
end

local function buildLighting()
	Lighting.ClockTime = 14.5
	Lighting.Brightness = 2.2
	Lighting.Ambient = hex("#6E7A8A")
	Lighting.OutdoorAmbient = hex("#9FB3C8")
	Lighting.EnvironmentDiffuseScale = 0.6
	Lighting.EnvironmentSpecularScale = 0.4
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosphere.Density = 0.28
	atmosphere.Offset = 0.15
	atmosphere.Color = hex("#C7E3FF")
	atmosphere.Decay = hex("#93B7D9")
	atmosphere.Glare = 0
	atmosphere.Haze = 1.2
	atmosphere.Parent = Lighting
	local grade = Lighting:FindFirstChild("EggVerseGrade")
	if grade == nil then
		local created = Instance.new("ColorCorrectionEffect")
		created.Name = "EggVerseGrade"
		created.Parent = Lighting
		grade = created
	end
	local correction = grade :: ColorCorrectionEffect
	correction.Saturation = 0.12
	correction.Contrast = 0.05
	correction.Brightness = 0
	-- Keep any bloom (template places may ship one) subtle: only very bright pixels bloom.
	for _, effect in Lighting:GetChildren() do
		if effect:IsA("BloomEffect") then
			effect.Intensity = math.min(effect.Intensity, 0.4)
			effect.Threshold = math.max(effect.Threshold, 1.4)
			effect.Size = math.min(effect.Size, 24)
		end
	end
end

-- Removes the default template Baseplate/SpawnLocation (only exact template defaults).
local function removeTemplateDefaults(): { string }
	local removed = {}
	local baseplate = workspace:FindFirstChild("Baseplate")
	if baseplate and baseplate:IsA("BasePart") and baseplate.Size.X >= 512 then
		baseplate:Destroy()
		table.insert(removed, "Baseplate")
	end
	local spawnLocation = workspace:FindFirstChild("SpawnLocation")
	if spawnLocation and spawnLocation:IsA("SpawnLocation") then
		spawnLocation:Destroy()
		table.insert(removed, "SpawnLocation")
	end
	return removed
end

export type Summary = {
	removedDefaults: { string },
	parts: number,
	eggSpawns: number,
	tagged: { [string]: number },
	ground: number,
}

function GreenValleyBuilder.build(): Summary
	assert(not RunService:IsRunning(), "GreenValleyBuilder runs in Edit mode only")
	rng = Random.new(20261215)
	local worldFolder = workspace:FindFirstChild("World")
	if worldFolder == nil then
		local created = Instance.new("Folder")
		created.Name = "World"
		created.Parent = workspace
		worldFolder = created
	end
	local existing = (worldFolder :: Instance):FindFirstChild("GreenValley")
	if existing then
		existing:Destroy()
	end
	local removed = removeTemplateDefaults()

	buildTerrain()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { workspace.Terrain }
	local hit = workspace:Raycast(Vector3.new(0, 60, -40), Vector3.new(0, -120, 0), params)
	GROUND = if hit then hit.Position.Y else 0
	local root = Instance.new("Model")
	root.Name = "GreenValley"
	root:SetAttribute("WorldId", "GreenValley")
	root:SetAttribute("BuiltBy", "src/devtools/GreenValleyBuilder.luau")

	-- Build each section unparented, then parent it (small subtrees, short frames).
	local sections =
		{ buildPlaza, buildHatchery, buildMeadow, buildSproutPath, buildGlade, buildScenery, buildBoundaries }
	for _, buildSection in sections do
		buildSection(root)
	end
	root.Parent = worldFolder
	task.wait()
	buildLighting()

	local parts = 0
	for _, descendant in root:GetDescendants() do
		if descendant:IsA("BasePart") then
			parts += 1
		end
	end
	local tagged: { [string]: number } = {}
	for _, tag in { "EV_Interactable", "EV_EggSpawnPoint", "EV_Station", "EV_RewardChest", "EV_Sign" } do
		tagged[tag] = #CollectionService:GetTagged(tag)
	end
	return { removedDefaults = removed, parts = parts, eggSpawns = #EGG_SPAWNS, tagged = tagged, ground = GROUND }
end

return GreenValleyBuilder
