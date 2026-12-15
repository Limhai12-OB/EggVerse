--!strict
--[[
	EggController — renders THIS player's personal egg spawns (WORLD_ARCHITECTURE §6) and requests
	collection through a ProximityPrompt (keyboard E, gamepad ButtonX, touch tap — all built in).

	Eggs are client-local instances created from the server's PersonalWorldSync push; other players
	never see them. The client sends only the opaque spawn token; the server validates ownership,
	distance and capacity and decides the reward.

	Presentation (Prompt 04): soft ground ring under each egg (interaction indicator that stays on
	the ground), gentle bob + wobble instead of spinning, pop-in when an egg (re)spawns, sound +
	burst on pick-up, "Bag full" prompt text when the inventory is full.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Accessibility = require(script.Parent.Parent.Accessibility)
local ClientContext = require(script.Parent.Parent.ClientContext)
local ContentIndex = require(ReplicatedStorage.Shared.Content.ContentIndex)
local EggModels = require(script.Parent.Parent.Art.EggModels)
local Effects = require(script.Parent.Parent.Art.Effects)
local Remote = require(script.Parent.Parent.Net.Remote)
local Sfx = require(script.Parent.Parent.Art.Sfx)
local State = require(ReplicatedStorage.Shared.Types.State)

type ClientContext = ClientContext.ClientContext

local EggController = {
	name = "EggController",
	dependencies = { "HudController", "StateController" },
}

type EggEntry = { model: Model, ring: BasePart, prompt: ProximityPrompt, base: CFrame, phase: number, born: number }

local POP_SECONDS = 0.45
local bagFull = false

local eggs: { [string]: EggEntry } = {}
local folder: Folder? = nil
local collecting: { [string]: boolean } = {}

local function getFolder(): Folder
	if folder == nil or folder.Parent == nil then
		local created = Instance.new("Folder")
		created.Name = "EggVerseEggs"
		created.Parent = workspace
		folder = created
	end
	return folder :: Folder
end

-- Nearest personal egg to a position (objective beacon).
function EggController.nearestEgg(_self: any, position: Vector3): Vector3?
	local best: Vector3? = nil
	local bestDistance = math.huge
	for _, entry in eggs do
		local distance = (entry.base.Position - position).Magnitude
		if distance < bestDistance then
			bestDistance = distance
			best = entry.base.Position
		end
	end
	return best
end

local function makeRing(position: Vector3): Part
	local ring = Instance.new("Part")
	ring.Name = "EggRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.12, 3.2, 3.2)
	ring.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90))
	ring.Color = Color3.fromHex("#FFE08A")
	ring.Material = Enum.Material.SmoothPlastic
	ring.Transparency = 0.45
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.CastShadow = false
	return ring
end

local function applyBagState(ctx: ClientContext)
	for _, entry in eggs do
		entry.prompt.ActionText = ctx.localizer:format(if bagFull then "prompt.bagFull" else "prompt.collect")
	end
end

local function sync(ctx: ClientContext, payload: any, initial: boolean)
	if type(payload) ~= "table" or type(payload.eggs) ~= "table" then
		return
	end
	local hud = ctx.get("HudController")
	local seen: { [string]: boolean } = {}
	for _, spawn: State.EggSpawnView in payload.eggs do
		if type(spawn.token) ~= "string" or type(spawn.position) ~= "table" then
			continue
		end
		seen[spawn.token] = true
		if eggs[spawn.token] == nil then
			local model = EggModels.build(spawn.eggTypeId)
			local base = CFrame.new(spawn.position.x, spawn.position.y + 1.2, spawn.position.z)
			model:PivotTo(base)
			local ring = makeRing(Vector3.new(spawn.position.x, spawn.position.y + 0.08, spawn.position.z))
			ring.Parent = getFolder()
			local egg = ContentIndex.eggs[spawn.eggTypeId]
			local prompt = Instance.new("ProximityPrompt")
			prompt.ActionText = ctx.localizer:format(if bagFull then "prompt.bagFull" else "prompt.collect")
			prompt.ObjectText = if egg then egg.name else spawn.eggTypeId
			prompt.HoldDuration = 0.4
			prompt.MaxActivationDistance = 10
			prompt.RequiresLineOfSight = false
			prompt.Parent = model.PrimaryPart
			local token = spawn.token
			prompt.Triggered:Connect(function()
				if collecting[token] then
					return
				end
				if bagFull then
					hud:toast(ctx.localizer:format("toast.bagFull"), "error")
					return
				end
				collecting[token] = true
				local response = Remote.request("RequestCollectEgg", { spawnToken = token })
				collecting[token] = nil
				if response.ok then
					local entry = eggs[token]
					if entry then
						Effects.burst(entry.base.Position, { "#FFF4DC", "#7BC86C" }, Accessibility.reducedMotion())
						entry.model:Destroy()
						entry.ring:Destroy()
						eggs[token] = nil
					end
					Sfx.play("eggCollect")
					hud:toast(ctx.localizer:format("toast.eggCollected", { coins = response.data.coins }), "success")
				elseif response.code == "InventoryFull" then
					hud:toast(ctx.localizer:format("toast.bagFull"), "error")
				else
					hud:toast(ctx.localizer:format("error." .. response.code), "error")
				end
			end)
			model.Parent = getFolder()
			-- Eggs present at join appear immediately; respawns pop in (unless reduced motion).
			local born = if initial or Accessibility.reducedMotion() then 0 else os.clock()
			if born > 0 then
				model:ScaleTo(0.2)
			end
			eggs[token] = {
				model = model,
				ring = ring,
				prompt = prompt,
				base = base,
				phase = math.random() * 6,
				born = born,
			}
		end
	end
	for token, entry in eggs do
		if not seen[token] then
			entry.model:Destroy()
			entry.ring:Destroy()
			eggs[token] = nil
		end
	end
end

function EggController.init(_self: any, _ctx: ClientContext) end

function EggController.start(_self: any, ctx: ClientContext)
	local synced = false
	Remote.onEvent("PersonalWorldSync", function(payload: any)
		sync(ctx, payload, not synced)
		synced = true
	end)
	ctx.get("StateController").changed:connect(function(state: State.PlayerState)
		local full = state.eggTotal >= state.eggCapacity
		if full ~= bagFull then
			bagFull = full
			applyBagState(ctx)
		end
	end)
	RunService.RenderStepped:Connect(function()
		local now = os.clock()
		local reduced = Accessibility.reducedMotion()
		for _, entry in eggs do
			if entry.born > 0 then
				local alpha = math.min(1, (now - entry.born) / POP_SECONDS)
				entry.model:ScaleTo(0.2 + 0.8 * alpha)
				if alpha >= 1 then
					entry.born = 0
				end
			end
			if reduced then
				continue
			end
			-- Gentle bob + side-to-side wobble (the ground ring stays put).
			local bob = math.sin(now * 2 + entry.phase) * 0.18
			local wobble = math.sin(now * 1.6 + entry.phase) * math.rad(6)
			local cframe = entry.base * CFrame.new(0, bob, 0) * CFrame.Angles(0, entry.phase, wobble)
			entry.model:PivotTo(cframe)
		end
	end)
end

return EggController
