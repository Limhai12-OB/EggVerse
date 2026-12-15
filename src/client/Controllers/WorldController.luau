--!strict
--[[
	WorldController — world interaction presentation (CLIENT_ARCHITECTURE §5 WorldInteractionController).

	- Station / chest ProximityPrompts on tagged objects (EV_Station "Hatchery", EV_RewardChest).
	- Ability use (InputController "UseAbility"): picks the nearest unsolved EV_Interactable the
	  equipped creature can affect (computed from public content), asks the server, then plays the
	  effect. The server decides; the client only presents the answer.
	- Personal puzzle visuals: when the server state says P-01 is solved, the local copy of the
	  Bramble Knot dissolves and stops colliding for THIS player only (WORLD_ARCHITECTURE §9).
	- Context highlight on an interactable the equipped creature can affect, and a labelled goal
	  marker ("Hatchery · 24 m") over the current objective's target. Tagged objects are tracked
	  with CollectionService signals so streaming in/out is handled.
	- Reward chest: shows "Locked" until THIS player's puzzle is solved (server state) and explains
	  why instead of sending a request that can only fail. The server re-checks regardless
	  (RewardRules: PrerequisiteNotMet) — reaching the chest physically never grants anything.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Accessibility = require(script.Parent.Parent.Accessibility)
local ClientContext = require(script.Parent.Parent.ClientContext)
local ContentIndex = require(ReplicatedStorage.Shared.Content.ContentIndex)
local Effects = require(script.Parent.Parent.Art.Effects)
local Objectives = require(script.Parent.Parent.Objectives)
local HudViewModel = require(script.Parent.Parent.UI.HudViewModel)
local Remote = require(script.Parent.Parent.Net.Remote)
local Sfx = require(script.Parent.Parent.Art.Sfx)
local State = require(ReplicatedStorage.Shared.Types.State)

type ClientContext = ClientContext.ClientContext

local WorldController = {
	name = "WorldController",
	dependencies = { "StateController", "InputController", "HudController", "FollowerController", "EggController" },
}

local TARGET_SEARCH_SLACK = 6
-- Marker height above each target (clears the Hatchery roof and the Bramble arch).
local MARKER_HEIGHT: { [string]: number } = { collect = 4, hatch = 21, puzzle = 14, chest = 7 }

local interactables: { [Instance]: boolean } = {}
local dissolved: { [Instance]: boolean } = {}
local busy = false
local highlight: Highlight? = nil
local beacon: BillboardGui? = nil
local beaconLabel: TextLabel? = nil
local localizer: any = nil

local function positionOf(instance: Instance): Vector3?
	if instance:IsA("BasePart") then
		return instance.Position
	elseif instance:IsA("Model") then
		return instance:GetPivot().Position
	end
	return nil
end

local function promptParent(instance: Instance): BasePart?
	if instance:IsA("BasePart") then
		return instance
	elseif instance:IsA("Model") then
		local primary = instance.PrimaryPart
		if primary then
			return primary
		end
		return instance:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function rootPosition(): Vector3?
	local character = Players.LocalPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root.Position else nil
end

local function firstTagged(tag: string, attribute: string?, value: string?): Instance?
	for _, instance in CollectionService:GetTagged(tag) do
		if attribute == nil or instance:GetAttribute(attribute) == value then
			return instance
		end
	end
	return nil
end

local function equippedCreature(state: State.PlayerState): State.CreatureView?
	local id = state.equipped[1]
	for _, creature in state.creatures do
		if creature.id == id then
			return creature
		end
	end
	return nil
end

-- Interactable the equipped creature can affect and that is still unsolved for this player.
local function bestTarget(state: State.PlayerState, maxExtra: number): (Instance?, string?, any?)
	local creature = equippedCreature(state)
	if creature == nil then
		return nil, nil, nil
	end
	local species = ContentIndex.species[creature.speciesId]
	local ability = if species then ContentIndex.abilities[species.abilityId] else nil
	local position = rootPosition()
	if ability == nil or position == nil then
		return nil, nil, ability
	end
	local best: Instance? = nil
	local bestVerb: string? = nil
	local bestDistance = math.huge
	for instance in interactables do
		local puzzleId = instance:GetAttribute("PuzzleId")
		if type(puzzleId) == "string" and state.puzzles[puzzleId] ~= nil then
			continue
		end
		local definition = ContentIndex.interactables[instance:GetAttribute("InteractableType") :: any]
		local target = positionOf(instance)
		if definition == nil or target == nil then
			continue
		end
		local verb: string? = nil
		for _, candidate in ability.verbs do
			for _, requirement in definition.accepts do
				if requirement.verb == candidate and creature.stage >= requirement.minRank then
					verb = candidate
				end
			end
		end
		local distance = (target - position).Magnitude
		if verb and distance <= ability.rangeStuds + maxExtra and distance < bestDistance then
			best, bestVerb, bestDistance = instance, verb, distance
		end
	end
	return best, bestVerb, ability
end

local function dissolve(instance: Instance)
	if dissolved[instance] then
		return
	end
	dissolved[instance] = true
	instance.DescendantAdded:Connect(function(descendant: Instance)
		if descendant:IsA("BasePart") then
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.Transparency = 1
		end
	end)
	local reduced = Accessibility.reducedMotion()
	for _, descendant in instance:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.CanCollide = false
			descendant.CanQuery = false
			if reduced then
				descendant.Transparency = 1
			else
				TweenService:Create(descendant, TweenInfo.new(0.9), { Transparency = 1, Size = descendant.Size * 0.2 })
					:Play()
			end
		end
	end
	if instance:IsA("BasePart") then
		instance.CanCollide = false
		instance.Transparency = 1
	end
end

local function applyPersonalState(state: State.PlayerState)
	for instance in interactables do
		local puzzleId = instance:GetAttribute("PuzzleId")
		if type(puzzleId) == "string" and state.puzzles[puzzleId] ~= nil then
			dissolve(instance)
		end
	end
	local claimed = state.puzzles[Objectives.PUZZLE_ID]
	local chest = firstTagged("EV_RewardChest")
	if chest and localizer then
		for _, prompt in chest:GetDescendants() do
			if prompt:IsA("ProximityPrompt") then
				prompt.ActionText = localizer:format(if claimed then "prompt.chest" else "prompt.chestLocked")
			end
		end
	end
	if chest and claimed and claimed.rewardClaimed then
		local lid = chest:FindFirstChild("Lid", true)
		if lid and lid:IsA("BasePart") and lid:GetAttribute("Opened") ~= true then
			lid:SetAttribute("Opened", true)
			lid.CFrame = lid.CFrame * CFrame.new(0, 0.6, 0.9) * CFrame.Angles(math.rad(-70), 0, 0)
		end
		local glow = chest:FindFirstChildWhichIsA("PointLight", true)
		if glow then
			glow.Enabled = false
		end
		for _, prompt in chest:GetDescendants() do
			if prompt:IsA("ProximityPrompt") then
				prompt.Enabled = false
			end
		end
	end
end

local addPrompt: (Instance, string, string, () -> (), ClientContext) -> ()
function addPrompt(instance: Instance, actionKey: string, objectKey: string, onTriggered: () -> (), ctx: ClientContext)
	local parent = promptParent(instance)
	if parent == nil then
		-- Streaming: the tagged model can arrive before its parts. Retry when a part streams in.
		local connection: RBXScriptConnection? = nil
		connection = instance.DescendantAdded:Connect(function(descendant: Instance)
			if descendant:IsA("BasePart") then
				(connection :: RBXScriptConnection):Disconnect()
				task.defer(addPrompt, instance, actionKey, objectKey, onTriggered, ctx)
			end
		end)
		return
	end
	if parent:FindFirstChild("EggVersePrompt") then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "EggVersePrompt"
	prompt.ActionText = ctx.localizer:format(actionKey)
	prompt.ObjectText = ctx.localizer:format(objectKey)
	prompt.HoldDuration = 0.25
	-- Stations are wide (Hatchery pedestal radius 7), so their prompt reaches further. Server-side
	-- distance checks (WorldService/EggService radius + slack) stay authoritative and are larger.
	prompt.MaxActivationDistance = if instance:GetAttribute("StationId") ~= nil then 16 else 10
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(onTriggered)
	prompt.Parent = parent
end

local function useAbility(ctx: ClientContext)
	local hud = ctx.get("HudController")
	local state = ctx.get("StateController"):get()
	if state == nil or busy then
		return
	end
	local creature = equippedCreature(state)
	if creature == nil then
		hud:toast(ctx.localizer:format("toast.needCreature"), "error")
		return
	end
	local target, verb, ability = bestTarget(state, TARGET_SEARCH_SLACK)
	local followers = ctx.get("FollowerController")
	local origin = followers:getFollowerPosition(Players.LocalPlayer) or rootPosition() or Vector3.zero
	if target == nil or verb == nil then
		local abilityName = if ability then ability.name else ""
		hud:toast(ctx.localizer:format("toast.noTarget", { ability = abilityName }), "info")
		Effects.burst(origin, { "#FFFFFF", "#C9F2E8" }, true)
		return
	end
	busy = true
	local response = Remote.request("RequestUseAbility", {
		instanceId = creature.id,
		targetId = target:GetAttribute("InteractableId") :: any,
	})
	busy = false
	if response.ok then
		local targetPosition = positionOf(target) or origin
		Effects.ability(
			response.data.verb,
			origin,
			targetPosition + Vector3.new(0, 2, 0),
			Accessibility.reducedMotion()
		)
		followers:celebrate(Players.LocalPlayer)
		hud:setCooldown(response.data.cooldownEndsAt)
		Sfx.play("ability")
		local species = ContentIndex.species[creature.speciesId]
		hud:toast(
			ctx.localizer:format("toast.ability", {
				name = if species then species.name else "",
				ability = if ability then ability.name else "",
			}),
			"success"
		)
	else
		hud:toast(ctx.localizer:format("error." .. response.code), "error")
	end
end

local beaconAnchor: Part? = nil

local function ensureBeacon(): BillboardGui
	if beacon == nil then
		local anchorPart = Instance.new("Part")
		anchorPart.Name = "EggVerseGoalMarker"
		anchorPart.Size = Vector3.one * 0.2
		anchorPart.Transparency = 1
		anchorPart.Anchored = true
		anchorPart.CanCollide = false
		anchorPart.CanQuery = false
		anchorPart.CanTouch = false
		anchorPart.Parent = workspace
		beaconAnchor = anchorPart
		local gui = Instance.new("BillboardGui")
		gui.Name = "EggVerseGoalBeacon"
		gui.Size = UDim2.fromOffset(240, 86)
		gui.AlwaysOnTop = true
		gui.LightInfluence = 0
		gui.Adornee = anchorPart
		-- Destination label ("Hatchery · 24 m") above a diamond pin.
		local label = Instance.new("TextLabel")
		label.Name = "Label"
		label.AnchorPoint = Vector2.new(0.5, 0)
		label.Position = UDim2.fromScale(0.5, 0)
		label.Size = UDim2.fromOffset(0, 34)
		label.AutomaticSize = Enum.AutomaticSize.X
		label.BackgroundColor3 = Color3.fromHex("#1B2635")
		label.BackgroundTransparency = 0.1
		label.TextColor3 = Color3.fromHex("#FFFFFF")
		label.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json")
		label.TextSize = 20
		local labelPadding = Instance.new("UIPadding")
		labelPadding.PaddingLeft = UDim.new(0, 12)
		labelPadding.PaddingRight = UDim.new(0, 12)
		labelPadding.Parent = label
		local labelCorner = Instance.new("UICorner")
		labelCorner.CornerRadius = UDim.new(0, 12)
		labelCorner.Parent = label
		local labelStroke = Instance.new("UIStroke")
		labelStroke.Color = Color3.fromHex("#F2C94C")
		labelStroke.Thickness = 2
		labelStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		labelStroke.Parent = label
		label.Parent = gui
		beaconLabel = label
		-- A rotated square (diamond) instead of a text glyph: no font/asset dependency.
		local diamond = Instance.new("Frame")
		diamond.Name = "Diamond"
		diamond.AnchorPoint = Vector2.new(0.5, 1)
		diamond.Position = UDim2.new(0.5, 0, 1, -10)
		diamond.Size = UDim2.fromOffset(30, 30)
		diamond.Rotation = 45
		diamond.BackgroundColor3 = Color3.fromHex("#F2C94C")
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 3
		stroke.Color = Color3.fromHex("#1B2635")
		stroke.Parent = diamond
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 4)
		corner.Parent = diamond
		diamond.Parent = gui
		gui.Parent = anchorPart
		beacon = gui
	end
	return beacon :: BillboardGui
end

local function objectiveTarget(ctx: ClientContext, state: State.PlayerState): Vector3?
	local objective = Objectives.current(state)
	if objective == "collect" then
		local position = rootPosition()
		return if position then ctx.get("EggController"):nearestEgg(position) else nil
	elseif objective == "hatch" then
		local station = firstTagged("EV_Station", "StationId", "Hatchery")
		return if station then positionOf(station) else nil
	elseif objective == "puzzle" then
		local knot = firstTagged("EV_Interactable", "PuzzleId", Objectives.PUZZLE_ID)
		return if knot then positionOf(knot) else nil
	elseif objective == "chest" then
		local chest = firstTagged("EV_RewardChest")
		return if chest then positionOf(chest) else nil
	end
	return nil
end

function WorldController.init(_self: any, ctx: ClientContext)
	localizer = ctx.localizer
end

function WorldController.start(_self: any, ctx: ClientContext)
	local stateController = ctx.get("StateController")
	local hud = ctx.get("HudController")

	local function trackInteractable(instance: Instance)
		interactables[instance] = true
		local state = stateController:get()
		if state then
			applyPersonalState(state)
		end
	end
	for _, instance in CollectionService:GetTagged("EV_Interactable") do
		trackInteractable(instance)
	end
	CollectionService:GetInstanceAddedSignal("EV_Interactable"):Connect(trackInteractable)
	CollectionService:GetInstanceRemovedSignal("EV_Interactable"):Connect(function(instance: Instance)
		interactables[instance] = nil
		dissolved[instance] = nil
	end)

	local function trackStation(instance: Instance)
		if instance:GetAttribute("StationId") == "Hatchery" then
			addPrompt(instance, "prompt.hatchery", "prompt.hatcheryObject", function()
				hud:openHatch()
			end, ctx)
		end
	end
	for _, instance in CollectionService:GetTagged("EV_Station") do
		trackStation(instance)
	end
	CollectionService:GetInstanceAddedSignal("EV_Station"):Connect(trackStation)

	local function trackChest(instance: Instance)
		addPrompt(instance, "prompt.chest", "prompt.chestObject", function()
			if busy then
				return
			end
			local current = stateController:get()
			if current and current.puzzles[Objectives.PUZZLE_ID] == nil then
				hud:toast(ctx.localizer:format("toast.chestLocked"), "info")
				return
			end
			busy = true
			local response = Remote.request("RequestWorldInteraction", {
				targetId = instance:GetAttribute("ChestId") :: any,
				action = "Loot",
			})
			busy = false
			if response.ok then
				local position = positionOf(instance)
				if position then
					Effects.burst(
						position + Vector3.new(0, 2, 0),
						{ "#F2C94C", "#5CC85C" },
						Accessibility.reducedMotion()
					)
				end
				Sfx.play("reward")
				hud:toast(ctx.localizer:format("toast.reward", { coins = response.data.coins }), "success")
			else
				hud:toast(ctx.localizer:format("error." .. response.code), "error")
			end
		end, ctx)
		local state = stateController:get()
		if state then
			applyPersonalState(state)
		end
	end
	for _, instance in CollectionService:GetTagged("EV_RewardChest") do
		trackChest(instance)
	end
	CollectionService:GetInstanceAddedSignal("EV_RewardChest"):Connect(trackChest)

	stateController.changed:connect(applyPersonalState)
	ctx.get("InputController").pressed:connect(function(action: string)
		if action == "UseAbility" then
			task.spawn(useAbility, ctx)
		end
	end)

	-- Context highlight + goal beacon (cheap: a handful of tagged objects, updated 5x per second).
	local accumulator = 0
	RunService.Heartbeat:Connect(function(dt: number)
		accumulator += dt
		if accumulator < 0.2 then
			return
		end
		accumulator = 0
		local state = stateController:get()
		if state == nil then
			return
		end
		local target = bestTarget(state, TARGET_SEARCH_SLACK + 10)
		hud:setAbilityTargetReady(bestTarget(state, 0) ~= nil)
		if target then
			if highlight == nil then
				local created = Instance.new("Highlight")
				created.Name = "EggVerseAbilityHighlight"
				created.FillColor = Color3.fromHex("#F2C94C") -- default red read as "danger"
				created.FillTransparency = 0.8
				created.OutlineColor = Color3.fromHex("#F2C94C")
				highlight = created
			end
			local current = highlight :: Highlight
			current.Adornee = target
			current.Parent = workspace
		elseif highlight then
			highlight.Parent = nil
		end

		local goal = objectiveTarget(ctx, state)
		local gui = ensureBeacon()
		local anchorPart = beaconAnchor
		local guidance = Objectives.describe(state)
		if goal and anchorPart and guidance.marker then
			gui.Enabled = true
			local here = rootPosition()
			local label = beaconLabel :: TextLabel
			label.Text = ctx.localizer:format("marker.distance", {
				name = ctx.localizer:format(guidance.marker),
				distance = HudViewModel.metres(if here then (goal - here).Magnitude else 0),
			})
			local bob = if Accessibility.reducedMotion() then 0 else math.sin(os.clock() * 3) * 0.6
			anchorPart.CFrame = CFrame.new(goal + Vector3.new(0, (MARKER_HEIGHT[guidance.objective] or 6) + bob, 0))
		else
			gui.Enabled = false
		end
	end)
end

return WorldController
