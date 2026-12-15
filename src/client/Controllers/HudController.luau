--!strict
--[[
	HudController — composes the HUD from UI components and wires them to state and requests
	(UI_UX_REQUIREMENTS §4.2, CLIENT_ARCHITECTURE §7, docs/06-architecture/UI_ARCHITECTURE.md).

	Separation (Prompt 04 §13):
	- UI/Theme (tokens), UI/Components (primitives), UI/CreaturesPanel, UI/HatchPanel,
	  UI/ObjectiveTracker, UI/Notifications (+ pure UI/ToastQueue): presentation only.
	- UI/HudViewModel + Objectives: pure rules from PlayerState to what is shown (unit-tested).
	- This controller: subscribes to StateController, sends requests (Net/Remote), passes results
	  into components. Everything shown comes from the authoritative server projection or a server
	  response; nothing is predicted.

	Layout (ScreenInsets.CoreUISafeInsets, UIScale for screen size):
	- top-right guide column: Goal card + toasts (top-left belongs to Roblox chat)
	- bottom-left: Coins · Eggs · follower (above the dev badge)
	- bottom-right: Creatures button and the round ability button (above the touch jump button),
	  each with a key cap at its top-left corner for the preferred input device (none on touch)
	- modal panels: Creatures, Hatchery
]]

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Accessibility = require(script.Parent.Parent.Accessibility)
local ClientContext = require(script.Parent.Parent.ClientContext)
local Components = require(script.Parent.Parent.UI.Components)
local ContentIndex = require(ReplicatedStorage.Shared.Content.ContentIndex)
local CreaturesPanel = require(script.Parent.Parent.UI.CreaturesPanel)
local HatchPanel = require(script.Parent.Parent.UI.HatchPanel)
local HudViewModel = require(script.Parent.Parent.UI.HudViewModel)
local Notifications = require(script.Parent.Parent.UI.Notifications)
local ObjectiveTracker = require(script.Parent.Parent.UI.ObjectiveTracker)
local Objectives = require(script.Parent.Parent.Objectives)
local Remote = require(script.Parent.Parent.Net.Remote)
local Sfx = require(script.Parent.Parent.Art.Sfx)
local State = require(ReplicatedStorage.Shared.Types.State)
local Theme = require(script.Parent.Parent.UI.Theme)
local ToastQueue = require(script.Parent.Parent.UI.ToastQueue)

type ClientContext = ClientContext.ClientContext

local HudController = {
	name = "HudController",
	dependencies = { "StateController", "InputController", "FollowerController" },
}

local ctxRef: ClientContext? = nil
local refs: { [string]: any } = {}
local notifications: Notifications.Notifications? = nil
local pendingToasts: { { text: string, kind: ToastQueue.Kind } } = {}
local creaturesPanel: CreaturesPanel.CreaturesPanel? = nil
local hatchPanel: HatchPanel.HatchPanel? = nil
local cooldownEndsAt = 0
local cooldownTotal = 1
local busy = false
local abilityTargetReady = false
local lastObjective = ""
local lastEggTotal: number? = nil
local lastCoins: number? = nil

local function t(key: string, params: { [string]: any }?): string
	return (ctxRef :: ClientContext).localizer:format(key, params)
end

local function speciesName(speciesId: string): string
	local species = ContentIndex.species[speciesId]
	return if species then species.name else speciesId
end

local function currentState(): State.PlayerState?
	return (ctxRef :: ClientContext).get("StateController"):get()
end

-- Toasts ------------------------------------------------------------------------------------------

function HudController.toast(_self: any, text: string, kind: ToastQueue.Kind?)
	local resolved: ToastQueue.Kind = kind or "info"
	if notifications then
		notifications.push(text, resolved)
	else
		table.insert(pendingToasts, { text = text, kind = resolved })
	end
	if resolved == "error" then
		Sfx.play("error")
	end
end

local function errorToast(code: string)
	HudController:toast(t("error." .. code), "error")
end

-- Requests (the only place the HUD talks to the server) --------------------------------------------

local function equip(instanceId: string)
	if busy then
		return
	end
	busy = true
	local response = Remote.request("RequestEquipCreature", { instanceId = instanceId })
	busy = false
	if not response.ok then
		errorToast(response.code)
		return
	end
	local state = currentState()
	local creature: State.CreatureView? = nil
	if state then
		for _, candidate in state.creatures do
			if candidate.id == instanceId then
				creature = candidate
			end
		end
	end
	local name = if creature then speciesName(creature.speciesId) else ""
	HudController:toast(t("toast.equipped", { name = name }), "success")
	local species = if creature then ContentIndex.species[creature.speciesId] else nil
	local ability = if species then ContentIndex.abilities[species.abilityId] else nil
	if ability then
		HudController:toast(
			t("toast.abilityTip", { ability = ability.name, description = t("ability." .. ability.id .. ".desc") }),
			"info"
		)
	end
	(ctxRef :: ClientContext).get("FollowerController"):celebrate(Players.LocalPlayer)
end

local function unequip(instanceId: string, speciesId: string)
	if busy then
		return
	end
	busy = true
	local response = Remote.request("RequestUnequipCreature", { instanceId = instanceId })
	busy = false
	if response.ok then
		HudController:toast(t("toast.unequipped", { name = speciesName(speciesId) }), "info")
	else
		errorToast(response.code)
	end
end

local function setAura(instanceId: string, enable: boolean)
	if busy then
		return
	end
	busy = true
	local response = Remote.request("RequestEquipCosmetic", {
		instanceId = instanceId,
		slot = "Aura",
		cosmeticId = if enable then Objectives.AURA_ID else nil,
	})
	busy = false
	if response.ok then
		HudController:toast(t(if enable then "toast.auraOn" else "toast.auraOff"), "success")
	else
		errorToast(response.code)
	end
end

local function hatch()
	local panel = hatchPanel :: HatchPanel.HatchPanel
	if busy or (panel.phase() ~= "idle" and panel.phase() ~= "revealed") then
		return
	end
	busy = true
	panel.setPending()
	local response = Remote.request("RequestHatchEgg", { eggTypeId = HudViewModel.MEADOW_EGG, count = 1 })
	busy = false
	if response.ok and type(response.data) == "table" and type(response.data.results) == "table" then
		local result = response.data.results[1]
		panel.showResult({ instanceId = result.instanceId, speciesId = result.speciesId, isNew = result.isNew })
		if not panel.isOpen() then
			HudController:toast(t("toast.hatched", { name = speciesName(result.speciesId) }), "success")
		end
	else
		panel.fail()
		errorToast(if response.ok then "InternalError" else response.code)
	end
end

-- Public API used by other controllers ------------------------------------------------------------

function HudController.abilityButton(_self: any): TextButton
	return refs.ability
end

function HudController.setCooldown(_self: any, endsAt: number)
	cooldownEndsAt = endsAt
	cooldownTotal = math.max(0.1, endsAt - workspace:GetServerTimeNow())
end

-- WorldController reports whether the equipped creature can affect something in range.
function HudController.setAbilityTargetReady(_self: any, ready: boolean)
	if ready ~= abilityTargetReady then
		abilityTargetReady = ready
		refs.renderAbility(currentState())
	end
end

function HudController.toggleCreatures(_self: any)
	local panel = creaturesPanel :: CreaturesPanel.CreaturesPanel
	(hatchPanel :: HatchPanel.HatchPanel).setOpen(false)
	panel.setOpen(not panel.isOpen())
	if panel.isOpen() then
		refs.selectFirst(panel.root)
	end
end

function HudController.openHatch(_self: any)
	(creaturesPanel :: CreaturesPanel.CreaturesPanel).setOpen(false)
	local panel = hatchPanel :: HatchPanel.HatchPanel
	panel.setOpen(true)
	refs.selectFirst(panel.root)
end

local function closePanels()
	(creaturesPanel :: CreaturesPanel.CreaturesPanel).setOpen(false);
	(hatchPanel :: HatchPanel.HatchPanel).setOpen(false)
end

-- Rendering -----------------------------------------------------------------------------------------

local function pop(guiObject: GuiObject)
	if Accessibility.reducedMotion() then
		return
	end
	local scale = guiObject:FindFirstChildOfClass("UIScale")
	if scale == nil then
		local created = Instance.new("UIScale")
		created.Parent = guiObject
		scale = created
	end
	local uiScale = scale :: UIScale
	uiScale.Scale = 1.18
	TweenService:Create(uiScale, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end

local function renderAbility(state: State.PlayerState?)
	local button = refs.ability :: TextButton
	local view: HudViewModel.AbilityView = if state
		then HudViewModel.ability(state, workspace:GetServerTimeNow(), cooldownEndsAt)
		else { enabled = false, reason = "noCreature", remaining = 0 }
	if view.reason == "noCreature" then
		button.BackgroundColor3 = Theme.colors.disabled
		button.AutoButtonColor = false
		refs.abilityName.Text = t("hud.abilityNone")
		refs.abilityName.TextColor3 = Theme.colors.textMuted
	else
		button.BackgroundColor3 = Theme.elementColors[view.element or ""] or Theme.colors.primary
		button.AutoButtonColor = view.enabled
		refs.abilityName.Text = view.name or ""
		refs.abilityName.TextColor3 = Theme.colors.text
	end
	refs.abilityTimer.Text = if view.reason == "cooldown"
		then t("hud.abilityCooldown", { seconds = math.ceil(view.remaining) })
		else ""
	local glow = refs.abilityGlow :: UIStroke
	glow.Enabled = view.enabled and abilityTargetReady
end
refs.renderAbility = renderAbility

local function renderHints()
	local input = (ctxRef :: ClientContext).get("InputController")
	refs.abilityKey(input:hint("UseAbility"))
	refs.creaturesKey(input:hint("ToggleCreatures"))
end

local function render(state: State.PlayerState)
	Accessibility.setProfileReducedMotion(state.reducedMotion)
	refs.loading.Visible = false
	refs.coins.Text = t("hud.coins", { count = state.coins })
	refs.eggs.Text = t("hud.eggs", { count = state.eggTotal, capacity = state.eggCapacity })
	if lastEggTotal ~= nil and state.eggTotal > lastEggTotal then
		pop(refs.eggs.Parent)
	end
	if lastCoins ~= nil and state.coins > lastCoins then
		pop(refs.coins.Parent)
	end
	lastEggTotal, lastCoins = state.eggTotal, state.coins
	refs.eggs.TextColor3 = if state.eggTotal >= state.eggCapacity then Theme.colors.danger else Theme.colors.text

	local equipped = HudViewModel.equipped(state)
	local species = if equipped then ContentIndex.species[equipped.speciesId] else nil
	local followerIcon = (refs.follower.Parent :: Instance):FindFirstChild("Icon")
	if followerIcon and followerIcon:IsA("Frame") then
		followerIcon.BackgroundColor3 = if species
			then Theme.elementColors[species.element] or Theme.colors.primary
			else Theme.colors.disabled
	end
	refs.follower.Text = if equipped
		then t("hud.follower", { name = speciesName(equipped.speciesId) })
		else t("hud.noFollower")

	local guidance = Objectives.describe(state)
	local changed = lastObjective ~= "" and guidance.objective ~= lastObjective
	refs.objective.set(t(guidance.textKey, guidance.params), changed, Accessibility.reducedMotion())
	lastObjective = guidance.objective
	refs.creaturesGlow.Enabled = guidance.highlight == "creatures"

	renderAbility(state)
	renderHints();
	(creaturesPanel :: CreaturesPanel.CreaturesPanel).setState(state);
	(hatchPanel :: HatchPanel.HatchPanel).setState(state)
end

local function build(ctx: ClientContext)
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local screen = Instance.new("ScreenGui")
	screen.Name = "EggVerseHud"
	screen.ResetOnSpawn = false
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	screen.DisplayOrder = 5

	local scale = Instance.new("UIScale")
	scale.Parent = screen
	local function rescale()
		local camera = workspace.CurrentCamera
		local viewport = if camera then camera.ViewportSize else Vector2.new(1280, 720)
		scale.Scale = math.clamp(math.min(viewport.X / 1280, viewport.Y / 720), 0.7, 1.25)
	end
	rescale()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
	end

	refs.selectFirst = function(container: Instance)
		if UserInputService.PreferredInput ~= Enum.PreferredInput.Gamepad then
			return
		end
		for _, descendant in container:GetDescendants() do
			if descendant:IsA("GuiButton") and descendant.Visible and descendant.Name ~= "Close" then
				GuiService.SelectedObject = descendant
				return
			end
		end
	end

	-- Bottom-left stats (above the dev badge).
	local stats = Instance.new("Frame")
	stats.Name = "Stats"
	stats.BackgroundTransparency = 1
	stats.AnchorPoint = Vector2.new(0, 1)
	stats.Position = UDim2.new(0, 16, 1, -64)
	stats.Size = UDim2.fromOffset(300, 170)
	stats.Parent = screen
	local statsLayout = Instance.new("UIListLayout")
	statsLayout.Padding = UDim.new(0, Theme.spacing.s)
	statsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	statsLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	statsLayout.Parent = stats
	refs.coins = Components.statPill(stats, "Coins", 1, Theme.colors.accent, "circle")
	refs.eggs = Components.statPill(stats, "Eggs", 2, Theme.colors.egg, "egg")
	refs.follower = Components.statPill(stats, "Follower", 3, Theme.colors.disabled, "circle")
	refs.follower.TextSize = 18

	-- Top-right guide column: goal + toasts.
	local guide = Instance.new("Frame")
	guide.Name = "Guide"
	guide.AnchorPoint = Vector2.new(1, 0)
	guide.Position = UDim2.new(1, -16, 0, 12)
	guide.Size = UDim2.fromOffset(340, 300)
	guide.BackgroundTransparency = 1
	guide.ZIndex = Theme.z.guide
	guide.Parent = screen
	local guideLayout = Instance.new("UIListLayout")
	guideLayout.Padding = UDim.new(0, Theme.spacing.s)
	guideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	guideLayout.SortOrder = Enum.SortOrder.LayoutOrder
	guideLayout.Parent = guide
	refs.objective = ObjectiveTracker.new(guide, t("objective.title"))
	local toasts = Instance.new("Frame")
	toasts.Name = "Toasts"
	toasts.LayoutOrder = 2
	toasts.BackgroundTransparency = 1
	toasts.Size = UDim2.new(1, 0, 0, 160)
	toasts.ZIndex = Theme.z.toast
	toasts.Parent = guide
	local toastLayout = Instance.new("UIListLayout")
	toastLayout.Padding = UDim.new(0, 6)
	toastLayout.SortOrder = Enum.SortOrder.LayoutOrder
	toastLayout.Parent = toasts
	notifications = Notifications.new(toasts)

	-- Creatures button (left of the ability button).
	local creaturesButton = Theme.button({
		name = "CreaturesButton",
		text = t("hud.creatures"),
		size = UDim2.fromOffset(136, 64),
		color = Theme.colors.secondary,
		textSize = Theme.text.bodyLarge,
		parent = screen,
	})
	creaturesButton.AnchorPoint = Vector2.new(1, 1)
	creaturesButton.Position = UDim2.new(1, -152, 1, -192)
	refs.creaturesKey = Components.keyCap(creaturesButton)
	local creaturesStroke = creaturesButton:FindFirstChildOfClass("UIStroke")
	local creaturesGlow = Instance.new("UIStroke")
	creaturesGlow.Name = "Glow"
	creaturesGlow.Thickness = 4
	creaturesGlow.Color = Theme.colors.accent
	creaturesGlow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	creaturesGlow.Enabled = false
	if creaturesStroke then
		-- One outline at a time: the glow replaces the dark border while highlighted.
		creaturesGlow:GetPropertyChangedSignal("Enabled"):Connect(function()
			creaturesStroke.Enabled = not creaturesGlow.Enabled
		end)
	end
	creaturesGlow.Parent = creaturesButton
	refs.creaturesGlow = creaturesGlow

	-- Ability button (bottom right, above the touch jump button).
	local ability =
		Theme.button({ name = "AbilityButton", text = "", size = UDim2.fromOffset(112, 112), parent = screen })
	ability.AnchorPoint = Vector2.new(1, 1)
	ability.Position = UDim2.new(1, -24, 1, -170)
	local abilityCorner = ability:FindFirstChildOfClass("UICorner")
	if abilityCorner then
		abilityCorner.CornerRadius = UDim.new(0.5, 0)
	end
	local abilityStroke = ability:FindFirstChildOfClass("UIStroke")
	local abilityGlow = Instance.new("UIStroke")
	abilityGlow.Name = "Glow"
	abilityGlow.Thickness = 4
	abilityGlow.Color = Theme.colors.accent
	abilityGlow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	abilityGlow.Enabled = false
	if abilityStroke then
		abilityGlow:GetPropertyChangedSignal("Enabled"):Connect(function()
			abilityStroke.Enabled = not abilityGlow.Enabled
		end)
	end
	abilityGlow.Parent = ability
	refs.abilityGlow = abilityGlow
	refs.ability = ability
	refs.abilityName = Theme.label({
		name = "AbilityName",
		text = "",
		size = UDim2.new(1, -16, 0, 48),
		textSize = Theme.text.body,
		parent = ability,
	})
	refs.abilityName.AnchorPoint = Vector2.new(0.5, 0.5)
	refs.abilityName.Position = UDim2.fromScale(0.5, 0.5)
	refs.abilityName.TextXAlignment = Enum.TextXAlignment.Center
	refs.abilityName.ZIndex = 4
	refs.abilityTimer = Theme.label({
		name = "Timer",
		text = "",
		size = UDim2.new(1, 0, 0, 22),
		textSize = Theme.text.caption,
		parent = ability,
	})
	refs.abilityTimer.AnchorPoint = Vector2.new(0.5, 1)
	refs.abilityTimer.Position = UDim2.new(0.5, 0, 1, -10)
	refs.abilityTimer.TextXAlignment = Enum.TextXAlignment.Center
	refs.abilityTimer.ZIndex = 4
	refs.abilityKey = Components.keyCap(ability)
	local cooldown = Instance.new("Frame")
	cooldown.Name = "Cooldown"
	cooldown.BackgroundColor3 = Color3.new(0, 0, 0)
	cooldown.BackgroundTransparency = 0.45
	cooldown.AnchorPoint = Vector2.new(0, 1)
	cooldown.Position = UDim2.fromScale(0, 1)
	cooldown.Size = UDim2.fromScale(1, 0)
	cooldown.ZIndex = 3
	local cooldownCorner = Instance.new("UICorner")
	cooldownCorner.CornerRadius = UDim.new(0.5, 0)
	cooldownCorner.Parent = cooldown
	cooldown.Parent = ability
	-- Cooldown overlay: only does work while a cooldown is running (or just ended).
	local wasCooling = false
	RunService.RenderStepped:Connect(function()
		local remaining = cooldownEndsAt - workspace:GetServerTimeNow()
		if remaining > 0 then
			wasCooling = true
			cooldown.Size = UDim2.fromScale(1, math.clamp(remaining / cooldownTotal, 0, 1))
			local seconds = t("hud.abilityCooldown", { seconds = math.ceil(remaining) })
			if refs.abilityTimer.Text ~= seconds then
				renderAbility(currentState())
			end
		elseif wasCooling then
			wasCooling = false
			cooldown.Size = UDim2.fromScale(1, 0)
			renderAbility(currentState())
		end
	end)

	-- Panels.
	creaturesPanel = CreaturesPanel.new(screen, {
		t = t,
		auraId = Objectives.AURA_ID,
		onEquip = function(creature: State.CreatureView)
			task.spawn(equip, creature.id)
		end,
		onUnequip = function(creature: State.CreatureView)
			task.spawn(unequip, creature.id, creature.speciesId)
		end,
		onAura = function(creature: State.CreatureView, enable: boolean)
			task.spawn(setAura, creature.id, enable)
		end,
	})
	hatchPanel = HatchPanel.new(screen, {
		t = t,
		eggTypeId = HudViewModel.MEADOW_EGG,
		reducedMotion = Accessibility.reducedMotion,
		sfx = Sfx.play,
		onHatch = function()
			task.spawn(hatch)
		end,
		onEquip = function(instanceId: string)
			task.spawn(equip, instanceId)
		end,
	})

	-- Panels are centred, but on narrower screens they shift left so the guide column (goal +
	-- toasts, drawn above panels) never covers a panel's Close button.
	local GUIDE_WIDTH = 340 + 32
	local PANEL_MAX_WIDTH = 620
	local function placePanels()
		local camera = workspace.CurrentCamera
		local viewport = if camera then camera.ViewportSize else Vector2.new(1280, 720)
		local logicalWidth = viewport.X / math.max(scale.Scale, 0.01)
		local panelWidth = math.min(PANEL_MAX_WIDTH, logicalWidth * 0.9)
		local overlap = (logicalWidth + panelWidth) / 2 - (logicalWidth - GUIDE_WIDTH)
		local shift = if overlap > 0 then -math.min(overlap + 8, (logicalWidth - panelWidth) / 2 - 8) else 0
		for _, panel in
			{ (creaturesPanel :: CreaturesPanel.CreaturesPanel).root, (hatchPanel :: HatchPanel.HatchPanel).root }
		do
			panel.Position = UDim2.new(0.5, shift, 0.52, 0)
		end
	end
	placePanels()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(placePanels)
	end

	refs.loading = Theme.label({
		name = "Loading",
		text = t("hud.loading"),
		size = UDim2.fromOffset(360, 40),
		textSize = Theme.text.bodyLarge,
		parent = screen,
	})
	refs.loading.AnchorPoint = Vector2.new(0.5, 0.5)
	refs.loading.Position = UDim2.fromScale(0.5, 0.75)
	refs.loading.TextXAlignment = Enum.TextXAlignment.Center

	screen.Parent = playerGui

	local input = ctx.get("InputController")
	input:bindButton("ToggleCreatures", creaturesButton)
	input:bindButton("UseAbility", ability)
	input.pressed:connect(function(action: string)
		if action == "ToggleCreatures" then
			HudController:toggleCreatures()
		elseif action == "Back" then
			closePanels()
		end
	end)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(renderHints)
	renderAbility(nil)
	renderHints()
end

function HudController.init(_self: any, ctx: ClientContext)
	ctxRef = ctx
end

function HudController.start(_self: any, ctx: ClientContext)
	build(ctx)
	Sfx.preload()
	for _, pending in pendingToasts do
		(notifications :: Notifications.Notifications).push(pending.text, pending.kind)
	end
	table.clear(pendingToasts)
	local stateController = ctx.get("StateController")
	stateController.changed:connect(render)
	local state = stateController:get()
	if state then
		render(state)
	end
end

return HudController
