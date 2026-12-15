--!strict
--[[
	EggController — renders THIS player's personal egg spawns (WORLD_ARCHITECTURE §6) and requests
	collection through a ProximityPrompt (keyboard E, gamepad ButtonX, touch tap — all built in).

	Eggs are client-local instances created from the server's PersonalWorldSync push; other players
	never see them. The client sends only the opaque spawn token; the server validates ownership,
	distance and capacity and decides the reward.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Accessibility = require(script.Parent.Parent.Accessibility)
local ClientContext = require(script.Parent.Parent.ClientContext)
local ContentIndex = require(ReplicatedStorage.Shared.Content.ContentIndex)
local EggModels = require(script.Parent.Parent.Art.EggModels)
local Effects = require(script.Parent.Parent.Art.Effects)
local Remote = require(script.Parent.Parent.Net.Remote)
local State = require(ReplicatedStorage.Shared.Types.State)

type ClientContext = ClientContext.ClientContext

local EggController = {
	name = "EggController",
	dependencies = { "HudController" },
}

type EggEntry = { model: Model, base: CFrame, phase: number }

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

local function sync(ctx: ClientContext, payload: any)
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
			local egg = ContentIndex.eggs[spawn.eggTypeId]
			local prompt = Instance.new("ProximityPrompt")
			prompt.ActionText = ctx.localizer:format("prompt.collect")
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
				collecting[token] = true
				local response = Remote.request("RequestCollectEgg", { spawnToken = token })
				collecting[token] = nil
				if response.ok then
					local entry = eggs[token]
					if entry then
						Effects.burst(entry.base.Position, { "#FFF4DC", "#7BC86C" }, Accessibility.reducedMotion())
						entry.model:Destroy()
						eggs[token] = nil
					end
					hud:toast(ctx.localizer:format("toast.eggCollected", { coins = response.data.coins }))
				else
					hud:toast(ctx.localizer:format("error." .. response.code))
				end
			end)
			model.Parent = getFolder()
			eggs[token] = { model = model, base = base, phase = math.random() * 6 }
		end
	end
	for token, entry in eggs do
		if not seen[token] then
			entry.model:Destroy()
			eggs[token] = nil
		end
	end
end

function EggController.init(_self: any, _ctx: ClientContext) end

function EggController.start(_self: any, ctx: ClientContext)
	Remote.onEvent("PersonalWorldSync", function(payload: any)
		sync(ctx, payload)
	end)
	RunService.RenderStepped:Connect(function()
		if Accessibility.reducedMotion() then
			return
		end
		local now = os.clock()
		for _, entry in eggs do
			entry.model:PivotTo(
				entry.base * CFrame.new(0, math.sin(now * 2 + entry.phase) * 0.25, 0) * CFrame.Angles(0, now * 0.8, 0)
			)
		end
	end)
end

return EggController
