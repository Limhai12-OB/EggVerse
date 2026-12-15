--!strict
--[[
	HatchPanel — Hatchery presentation (Prompt 04 §7). Pure presentation: the controller sends the
	request and passes the SERVER's result in; the reveal always shows the server-selected creature.

	Flow: idle -> pending (request in flight, button locked) -> animating (egg wobble, crack, pop;
	skippable; instant with reduced motion) -> revealed (name, NEW badge, rarity · element, ability,
	"Equip <name>" + "Hatch another"/"Close"). A failed request returns to idle.
	One transaction at a time: the Hatch button is inert outside `idle`/`revealed`.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local AssetManifest = require(ReplicatedStorage.Shared.Content.AssetManifest)
local Components = require(script.Parent.Components)
local ContentIndex = require(ReplicatedStorage.Shared.Content.ContentIndex)
local CreatureAnimator = require(script.Parent.Parent.Art.CreatureAnimator)
local CreatureModels = require(script.Parent.Parent.Art.CreatureModels)
local EggModels = require(script.Parent.Parent.Art.EggModels)
local HudViewModel = require(script.Parent.HudViewModel)
local State = require(ReplicatedStorage.Shared.Types.State)
local Theme = require(script.Parent.Theme)
local ViewportFraming = require(script.Parent.Parent.Art.ViewportFraming)

local HatchPanel = {}

export type Phase = "idle" | "pending" | "animating" | "revealed"

export type HatchResult = { instanceId: string, speciesId: string, isNew: boolean }

export type Props = {
	t: (key: string, params: { [string]: any }?) -> string,
	eggTypeId: string,
	reducedMotion: () -> boolean,
	sfx: (slot: string) -> (),
	onHatch: () -> (),
	onEquip: (instanceId: string) -> (),
}

export type HatchPanel = {
	root: Frame,
	setState: (state: State.PlayerState) -> (),
	setOpen: (open: boolean) -> (),
	isOpen: () -> boolean,
	phase: () -> Phase,
	setPending: () -> (),
	fail: () -> (),
	showResult: (result: HatchResult) -> (),
}

function HatchPanel.new(parent: Instance, props: Props): HatchPanel
	local t = props.t
	local root, body, close = Components.modal(parent, "HatchPanel", t("panel.hatch.title"), t("panel.close"))
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, Theme.spacing.s)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Parent = body

	-- Header: which egg + how many.
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.LayoutOrder = 1
	header.BackgroundTransparency = 1
	header.Size = UDim2.new(1, 0, 0, 64)
	header.Parent = body
	local icon = Components.eggIcon(header, props.eggTypeId, 64)
	icon.BackgroundTransparency = 1
	local eggName = Theme.label({
		name = "EggName",
		text = t("panel.hatch.eggName"),
		size = UDim2.new(1, -80, 0, 30),
		textSize = Theme.text.title,
		parent = header,
	})
	eggName.Position = UDim2.fromOffset(76, 2)
	local owned = Theme.label({
		name = "Owned",
		text = "",
		size = UDim2.new(1, -80, 0, 26),
		textSize = Theme.text.body,
		parent = header,
	})
	owned.Position = UDim2.fromOffset(76, 34)
	owned.TextColor3 = Theme.colors.accent

	local odds = Theme.label({
		name = "Odds",
		text = "",
		size = UDim2.new(1, 0, 0, 24),
		textSize = Theme.text.caption,
		parent = body,
	})
	odds.LayoutOrder = 2
	odds.TextColor3 = Theme.colors.textMuted

	-- Stage: animation + reveal.
	local stage = Instance.new("Frame")
	stage.Name = "Stage"
	stage.LayoutOrder = 3
	stage.Size = UDim2.new(1, 0, 1, -190)
	stage.BackgroundColor3 = Theme.colors.panelSoft
	stage.ClipsDescendants = true
	Theme.corner(stage, Theme.radius.m)
	stage.Parent = body
	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "Viewport"
	viewport.Size = UDim2.fromScale(1, 1)
	viewport.BackgroundTransparency = 1
	viewport.Ambient = Color3.fromRGB(210, 210, 210)
	viewport.LightDirection = Vector3.new(-1, -1, -1)
	viewport.Parent = stage
	local STAGE_CAMERA = CFrame.lookAt(Vector3.new(0, 1.6, -7), Vector3.new(0, 1.1, 0))
	local camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.CFrame = STAGE_CAMERA
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	-- Procedural models keep the hand-tuned stage camera; imported ones are fitted (wobble/sway room).
	local function frameStage()
		camera.CFrame = STAGE_CAMERA
		local size = viewport.AbsoluteSize
		local aspect = if size.Y > 0 then size.X / size.Y else 2
		ViewportFraming.fitImported(camera, viewport, aspect, 1.15)
	end
	local flash = Instance.new("Frame")
	flash.Name = "Flash"
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundColor3 = Color3.new(1, 1, 1)
	flash.BackgroundTransparency = 1
	flash.ZIndex = 3
	flash.Parent = stage
	local resultName = Theme.label({
		name = "ResultName",
		text = "",
		size = UDim2.new(1, -24, 0, 34),
		textSize = Theme.text.heading,
		parent = stage,
	})
	resultName.Position = UDim2.fromOffset(12, 8)
	resultName.ZIndex = 4
	local badge = Theme.label({
		name = "NewBadge",
		text = t("panel.hatch.newBadge"),
		size = UDim2.fromOffset(80, 28),
		textSize = Theme.text.caption,
		parent = stage,
	})
	badge.AnchorPoint = Vector2.new(1, 0)
	badge.Position = UDim2.new(1, -12, 0, 12)
	badge.BackgroundTransparency = 0
	badge.BackgroundColor3 = Theme.colors.accent
	badge.TextColor3 = Theme.colors.keyCapText
	badge.TextXAlignment = Enum.TextXAlignment.Center
	badge.ZIndex = 4
	badge.Visible = false
	Theme.corner(badge, 14)
	local details = Theme.label({
		name = "Details",
		text = "",
		size = UDim2.new(1, -24, 0, 24),
		textSize = Theme.text.body,
		parent = stage,
	})
	details.Position = UDim2.fromOffset(12, 42)
	details.TextColor3 = Theme.colors.textMuted
	details.ZIndex = 4
	local abilityText = Theme.label({
		name = "Ability",
		text = "",
		size = UDim2.new(1, -24, 0, 48),
		textSize = Theme.text.body,
		parent = stage,
	})
	abilityText.AnchorPoint = Vector2.new(0, 1)
	abilityText.Position = UDim2.new(0, 12, 1, -8)
	abilityText.TextYAlignment = Enum.TextYAlignment.Bottom
	abilityText.ZIndex = 4
	local skip = Theme.button({
		name = "Skip",
		text = t("panel.hatch.skip"),
		size = UDim2.fromOffset(96, Theme.touch.min),
		color = Theme.colors.secondary,
		parent = stage,
	})
	skip.AnchorPoint = Vector2.new(1, 1)
	skip.Position = UDim2.new(1, -10, 1, -10)
	skip.ZIndex = 5
	skip.Visible = false

	-- Actions.
	local actions = Instance.new("Frame")
	actions.Name = "Actions"
	actions.LayoutOrder = 4
	actions.BackgroundTransparency = 1
	actions.Size = UDim2.new(1, 0, 0, 60)
	actions.Parent = body
	local primary = Theme.button({
		name = "HatchButton",
		text = "",
		size = UDim2.new(0.6, -6, 1, 0),
		textSize = Theme.text.bodyLarge,
		parent = actions,
	})
	local secondary = Theme.button({
		name = "Secondary",
		text = "",
		size = UDim2.new(0.4, -6, 1, 0),
		color = Theme.colors.secondary,
		textSize = Theme.text.body,
		parent = actions,
	})
	secondary.AnchorPoint = Vector2.new(1, 0)
	secondary.Position = UDim2.fromScale(1, 0)

	local phase: Phase = "idle"
	local current: State.PlayerState? = nil
	local revealed: HatchResult? = nil
	local skipRequested = false
	local spin: RBXScriptConnection? = nil

	local function clearStage()
		if spin then
			spin:Disconnect()
			spin = nil
		end
		for _, child in viewport:GetChildren() do
			if child:IsA("Model") then
				child:Destroy()
			end
		end
		resultName.Text = ""
		details.Text = ""
		abilityText.Text = ""
		badge.Visible = false
		skip.Visible = false
		flash.BackgroundTransparency = 1
	end

	-- Idle: the egg about to be hatched sits in the stage (what you will hatch, at a glance).
	local function showIdleEgg()
		clearStage()
		local state = current
		if state == nil or (state.eggs[props.eggTypeId] or 0) <= 0 then
			return
		end
		local egg = EggModels.build(props.eggTypeId)
		egg:ScaleTo(1.4)
		egg:PivotTo(CFrame.new(0, 1.2, 0))
		egg.Parent = viewport
		frameStage()
	end

	local function setButton(button: TextButton, text: string, enabled: boolean, color: Color3)
		button.Text = text
		button.Active = enabled
		button.AutoButtonColor = enabled
		button.BackgroundColor3 = if enabled then color else Theme.colors.disabled
	end

	local function isEquipped(instanceId: string): boolean
		local state = current
		return state ~= nil and state.equipped[1] == instanceId
	end

	local function speciesName(speciesId: string): string
		local species = ContentIndex.species[speciesId]
		return if species then species.name else speciesId
	end

	local function refresh()
		local state = current
		if state == nil then
			return
		end
		local view = HudViewModel.hatch(state, props.eggTypeId)
		-- While a hatch is in flight or animating, keep the count and odds as they were: the new
		-- state (a just-discovered species changes the odds) would spoil the reveal.
		if phase == "idle" or phase == "revealed" then
			owned.Text = t("panel.hatch.owned", { count = view.count })
			local parts = {}
			for _, line in view.odds do
				table.insert(parts, t("panel.hatch.odds", { name = line.name, percent = line.percent }))
			end
			odds.Text = t("panel.hatch.oddsTitle") .. " " .. table.concat(parts, "  ·  ")
		end
		secondary.Visible = phase == "revealed"
		primary.Size = if phase == "revealed" then UDim2.new(0.6, -6, 1, 0) else UDim2.fromScale(1, 1)
		local result = revealed
		if phase == "idle" then
			setButton(
				primary,
				if view.canHatch then t("panel.hatch.button") else t("panel.hatch.none"),
				view.canHatch,
				Theme.colors.primary
			)
			setButton(secondary, t("panel.close"), true, Theme.colors.secondary)
		elseif phase == "pending" or phase == "animating" then
			setButton(primary, t("panel.hatch.pending"), false, Theme.colors.primary)
			setButton(secondary, t("panel.close"), true, Theme.colors.secondary)
		elseif phase == "revealed" and result then
			if isEquipped(result.instanceId) then
				setButton(primary, t("panel.hatch.equipped"), false, Theme.colors.primary)
			else
				setButton(
					primary,
					t("panel.hatch.equip", { name = speciesName(result.speciesId) }),
					true,
					Theme.colors.primary
				)
			end
			if view.canHatch then
				setButton(secondary, t("panel.hatch.again"), true, Theme.colors.secondary)
			else
				setButton(secondary, t("panel.close"), true, Theme.colors.secondary)
			end
		end
	end

	local function waitOrSkip(seconds: number)
		local started = os.clock()
		while os.clock() - started < seconds and not skipRequested do
			task.wait()
		end
	end

	local function present(result: HatchResult)
		clearStage()
		local reduced = props.reducedMotion()
		skipRequested = false
		if not reduced then
			skip.Visible = true
			local egg = EggModels.build(props.eggTypeId)
			egg:ScaleTo(1.4)
			egg:PivotTo(CFrame.new(0, 1.2, 0))
			egg.Parent = viewport
			frameStage()
			-- Three wobbles of growing strength, then a crack flash.
			for index = 1, 6 do
				if skipRequested then
					break
				end
				local angle = math.rad((if index % 2 == 0 then 1 else -1) * (6 + index * 3))
				egg:PivotTo(CFrame.new(0, 1.2, 0) * CFrame.Angles(0, 0, angle))
				waitOrSkip(0.14)
			end
			props.sfx("hatchCrack")
			egg:Destroy()
			if not skipRequested then
				flash.BackgroundTransparency = 0.1
				TweenService:Create(flash, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
			end
		end
		skip.Visible = false

		local creature = CreatureModels.build(result.speciesId, 1.3)
		creature:PivotTo(CFrame.identity) -- faces -Z, i.e. the stage camera
		-- Inside a WorldModel so an imported creature's Animator runs in the ViewportFrame
		-- (clearStage removes it with the creature: WorldModel is a Model).
		local world = Instance.new("WorldModel")
		world.Parent = viewport
		creature.Parent = world
		frameStage()
		CreatureAnimator.attach(creature, AssetManifest.creatureAsset(result.speciesId).animations)
			:setMoving(false, reduced)
		if not reduced and not skipRequested then
			creature:ScaleTo(0.4)
			local started = os.clock()
			while os.clock() - started < 0.25 do
				creature:ScaleTo(0.4 + 0.9 * math.min(1, (os.clock() - started) / 0.25))
				task.wait()
			end
			creature:ScaleTo(1.3)
		end
		props.sfx("hatchReveal")

		local species = ContentIndex.species[result.speciesId]
		local ability = if species then ContentIndex.abilities[species.abilityId] else nil
		resultName.Text = speciesName(result.speciesId)
		badge.Visible = result.isNew
		details.Text = if species
			then t("panel.hatch.details", {
				rarity = t("rarity." .. species.rarity),
				element = t("element." .. species.element),
			})
			else ""
		abilityText.Text = if ability
			then t("panel.creatures.ability", {
				ability = ability.name,
				description = t("ability." .. ability.id .. ".desc"),
			})
			else ""
		if not reduced then
			local angle = 0
			spin = RunService.RenderStepped:Connect(function(dt: number)
				if creature.Parent == nil then
					return
				end
				angle += dt * 0.9
				-- Gentle sway around facing the camera rather than a full spin.
				creature:PivotTo(CFrame.Angles(0, math.sin(angle) * math.rad(35), 0))
			end)
		end
		phase = "revealed"
		revealed = result
		refresh()
	end

	local panel: HatchPanel
	panel = {
		root = root,
		setState = function(state: State.PlayerState)
			local hadEggs = current ~= nil and ((current :: State.PlayerState).eggs[props.eggTypeId] or 0) > 0
			current = state
			local hasEggs = (state.eggs[props.eggTypeId] or 0) > 0
			if phase == "idle" and root.Visible and hadEggs ~= hasEggs then
				showIdleEgg()
			end
			refresh()
		end,
		setOpen = function(open: boolean)
			root.Visible = open
			if open and phase == "revealed" then
				-- Re-opening starts fresh (the last reveal was already seen).
				phase = "idle"
				revealed = nil
			end
			if open and phase == "idle" then
				showIdleEgg()
			end
			refresh()
		end,
		isOpen = function()
			return root.Visible
		end,
		phase = function()
			return phase
		end,
		setPending = function()
			phase = "pending"
			clearStage()
			refresh()
		end,
		fail = function()
			phase = "idle"
			showIdleEgg()
			refresh()
		end,
		showResult = function(result: HatchResult)
			phase = "animating"
			refresh()
			task.spawn(present, result)
		end,
	}

	primary.Activated:Connect(function()
		if phase == "idle" then
			local state = current
			if state and (state.eggs[props.eggTypeId] or 0) > 0 then
				props.onHatch()
			end
		elseif phase == "revealed" and revealed and not isEquipped(revealed.instanceId) then
			props.onEquip(revealed.instanceId)
		end
	end)
	secondary.Activated:Connect(function()
		local state = current
		if phase == "revealed" and state and (state.eggs[props.eggTypeId] or 0) > 0 then
			phase = "idle"
			revealed = nil
			clearStage()
			props.onHatch()
		else
			panel.setOpen(false)
		end
	end)
	skip.Activated:Connect(function()
		skipRequested = true
	end)
	close.Activated:Connect(function()
		panel.setOpen(false)
	end)
	return panel
end

return HatchPanel
