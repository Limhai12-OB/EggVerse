--!strict
--[[
	FollowerController — renders every player's equipped creature locally (CLIENT_ARCHITECTURE §5,
	assumption A-CLI-1). Source of truth: server-owned Player attributes EV_FollowerSpecies /
	EV_FollowerAura. No physics, no server replication per frame.

	Behaviour: smooth follow behind the owner (exponential smoothing), ground snap via one raycast,
	imported Idle/Walk clips via CreatureAnimator when the model has them, otherwise the procedural
	idle bob / walking hop (disabled with reduced motion), Leaf Swirl aura orbit around the Root.Aura
	attachment, distance LOD
	(update every 3rd frame beyond 80 studs from the camera, hidden beyond 220), teleport snap,
	cleanup on unequip, character respawn and player leave.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Accessibility = require(script.Parent.Parent.Accessibility)
local AssetManifest = require(ReplicatedStorage.Shared.Content.AssetManifest)
local ClientContext = require(script.Parent.Parent.ClientContext)
local ContentIndex = require(ReplicatedStorage.Shared.Content.ContentIndex)
local CreatureAnimator = require(script.Parent.Parent.Art.CreatureAnimator)
local CreatureModels = require(script.Parent.Parent.Art.CreatureModels)

type ClientContext = ClientContext.ClientContext

local ATTRIBUTE_SPECIES = "EV_FollowerSpecies"
local ATTRIBUTE_AURA = "EV_FollowerAura"
local NEAR_DISTANCE = 80
local HIDE_DISTANCE = 220
local SNAP_DISTANCE = 40
-- Followers render a bit larger than portraits so they read above terrain grass decoration.
local FOLLOWER_SCALE = 1.35

type Follower = {
	player: Player,
	speciesId: string,
	model: Model,
	animator: CreatureAnimator.Handle,
	aura: Model?,
	auraId: string?,
	cframe: CFrame,
	phase: number,
	frame: number,
	hopUntil: number,
}

local FollowerController = {
	name = "FollowerController",
	dependencies = {} :: { string },
}

local followers: { [Player]: Follower } = {}
local connections: { [Player]: { RBXScriptConnection } } = {}
local container: Folder? = nil
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function getContainer(): Folder
	if container == nil or container.Parent == nil then
		local folder = Instance.new("Folder")
		folder.Name = "EggVerseFollowers"
		folder.Parent = workspace
		container = folder
	end
	return container :: Folder
end

local function destroyFollower(player: Player)
	local follower = followers[player]
	if follower then
		follower.animator:destroy()
		follower.model:Destroy()
		if follower.aura then
			follower.aura:Destroy()
		end
		followers[player] = nil
	end
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root else nil
end

local function refresh(player: Player)
	local speciesId = player:GetAttribute(ATTRIBUTE_SPECIES)
	local auraId = player:GetAttribute(ATTRIBUTE_AURA)
	local existing = followers[player]
	if type(speciesId) ~= "string" then
		destroyFollower(player)
		return
	end
	if existing == nil or existing.speciesId ~= speciesId then
		destroyFollower(player)
		local model = CreatureModels.build(speciesId, FOLLOWER_SCALE)
		model.Name = "Follower_" .. player.Name
		local root = rootOf(player)
		local start = if root then root.CFrame * CFrame.new(3, -2.5, 3) else CFrame.new(0, -500, 0)
		model:PivotTo(start)
		model.Parent = getContainer()
		existing = {
			player = player,
			speciesId = speciesId,
			model = model,
			animator = CreatureAnimator.attach(model, AssetManifest.creatureAsset(speciesId).animations),
			cframe = start,
			phase = math.random() * 10,
			frame = 0,
			hopUntil = 0,
		}
		followers[player] = existing
	end
	local follower = existing :: Follower
	local wantAura = if type(auraId) == "string" then auraId else nil
	if follower.auraId ~= wantAura then
		if follower.aura then
			follower.aura:Destroy()
			follower.aura = nil
		end
		local definition = if wantAura then ContentIndex.cosmetics[wantAura] else nil
		if definition then
			local aura =
				CreatureModels.buildAura(definition.id, definition.visual.colorHex, definition.visual.accentHex)
			aura.Parent = follower.model
			follower.aura = aura
		end
		follower.auraId = wantAura
	end
end

local function watch(player: Player)
	local list = {
		player:GetAttributeChangedSignal(ATTRIBUTE_SPECIES):Connect(function()
			refresh(player)
		end),
		player:GetAttributeChangedSignal(ATTRIBUTE_AURA):Connect(function()
			refresh(player)
		end),
	}
	connections[player] = list
	refresh(player)
end

local function unwatch(player: Player)
	local list: { RBXScriptConnection } = connections[player] or {}
	for _, connection in list do
		connection:Disconnect()
	end
	connections[player] = nil
	destroyFollower(player)
end

-- World position of a player's follower (ability effect origin), if rendered.
function FollowerController.getFollowerPosition(_self: any, player: Player): Vector3?
	local follower = followers[player]
	return if follower then follower.cframe.Position + Vector3.new(0, 1.3 * FOLLOWER_SCALE, 0) else nil
end

-- Small celebratory hop (ability use / equip).
function FollowerController.celebrate(_self: any, player: Player)
	local follower = followers[player]
	if follower and not Accessibility.reducedMotion() then
		follower.hopUntil = os.clock() + 0.6
	end
end

local function step(dt: number)
	local camera = workspace.CurrentCamera
	local cameraPosition = if camera then camera.CFrame.Position else Vector3.zero
	local now = os.clock()
	local reduced = Accessibility.reducedMotion()
	for player, follower in followers do
		local root = rootOf(player)
		if root == nil then
			follower.model.Parent = nil
			continue
		end
		local distance = (root.Position - cameraPosition).Magnitude
		if distance > HIDE_DISTANCE then
			follower.model.Parent = nil
			continue
		end
		follower.model.Parent = getContainer()
		follower.frame += 1
		if distance > NEAR_DISTANCE and follower.frame % 3 ~= 0 then
			continue
		end

		-- Target: behind and to the right of the owner, on the ground.
		local behind = root.CFrame * CFrame.new(2.6, 0, 3.2)
		rayParams.FilterDescendantsInstances = { getContainer(), player.Character :: any }
		local hit = workspace:Raycast(behind.Position + Vector3.new(0, 4, 0), Vector3.new(0, -14, 0), rayParams)
		local groundY = if hit then hit.Position.Y else root.Position.Y - 3
		local target = Vector3.new(behind.Position.X, groundY, behind.Position.Z)

		local current = follower.cframe.Position
		local nextPosition: Vector3
		if (target - current).Magnitude > SNAP_DISTANCE then
			nextPosition = target
		else
			local alpha = 1 - math.exp(-dt * 7)
			nextPosition = current:Lerp(target, alpha)
		end
		local travel = nextPosition - current
		local moving = travel.Magnitude / math.max(dt, 1 / 240) > 2
		-- Face the way it walks while moving, the owner's facing at rest; turn smoothly.
		local facing = if moving then Vector3.new(travel.X, 0, travel.Z) else root.CFrame.LookVector
		facing = Vector3.new(facing.X, 0, facing.Z)
		if facing.Magnitude < 1e-3 then
			facing = follower.cframe.LookVector
		end
		local desired = CFrame.lookAt(nextPosition, nextPosition + facing.Unit)
		local turnAlpha = if (target - current).Magnitude > SNAP_DISTANCE then 1 else 1 - math.exp(-dt * 10)
		local rotation = follower.cframe.Rotation:Lerp(desired.Rotation, turnAlpha)
		follower.cframe = CFrame.new(nextPosition) * rotation

		-- Imported clips drive the body (Idle <-> Walk); the procedural bob/hop is only the fallback.
		follower.animator:setMoving(moving, reduced)
		local offsetY = 0
		if not reduced then
			if now < follower.hopUntil then
				offsetY = math.abs(math.sin((follower.hopUntil - now) * 10)) * 0.9
			elseif follower.animator.animated then
				offsetY = 0
			elseif moving then
				offsetY = math.abs(math.sin(now * 11 + follower.phase)) * 0.35
			else
				offsetY = math.sin(now * 2.6 + follower.phase) * 0.12 + 0.12
			end
		end
		follower.model:PivotTo(follower.cframe + Vector3.new(0, offsetY, 0))

		local aura = follower.aura
		if aura then
			local modelRoot = follower.model.PrimaryPart
			local anchor = if modelRoot then modelRoot:FindFirstChild("Aura") else nil
			local centre = if anchor and anchor:IsA("Attachment")
				then anchor.WorldPosition
				else follower.cframe.Position + Vector3.new(0, 1.2 * FOLLOWER_SCALE + offsetY, 0)
			local speed = if reduced then 0.4 else 1.6
			local leaves = aura:GetChildren()
			for index, child in leaves do
				if child:IsA("BasePart") then
					local angle = now * speed + (index / #leaves) * math.pi * 2
					local wave = if reduced then 0 else math.sin(now * 2 + index) * 0.35
					local position = centre
						+ Vector3.new(math.cos(angle), 0, math.sin(angle)) * (1.6 * FOLLOWER_SCALE)
						+ Vector3.new(0, wave, 0)
					child.CFrame = CFrame.lookAt(position, centre) * CFrame.Angles(0, 0, angle)
				end
			end
		end
	end
end

function FollowerController.init(_self: any, _ctx: ClientContext) end

function FollowerController.start(_self: any, _ctx: ClientContext)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(unwatch)
	RunService.RenderStepped:Connect(step)
end

return FollowerController
