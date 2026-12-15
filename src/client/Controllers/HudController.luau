--!strict
--[[
	HudController — gameplay HUD and panels (UI_UX_REQUIREMENTS §4.2, CLIENT_ARCHITECTURE §7).
	Everything shown comes from StateController (authoritative server projection) or server
	responses; nothing is hard-coded demo data.

	Layout (safe-area aware via ScreenInsets.CoreUISafeInsets, scaled by UIScale):
	- bottom-left (above the dev badge; top-left belongs to Roblox chat): Coins · Eggs · follower
	- top-centre: current goal (derived from state, Objectives.luau) and up to 2 toasts below it
	- bottom-right, left of the ability button: Creatures button (C / ButtonY / tap)
	- bottom-right, above the mobile jump button: ability button (Q / ButtonX / tap) with cooldown
	- modal panels: Creatures (equip / unequip / aura) and Hatchery (odds, hatch, reveal)
	The dev readiness badge stays at the very bottom-left; the stats column sits above it.
]]

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Accessibility = require(script.Parent.Parent.Accessibility)
local ClientContext = require(script.Parent.Parent.ClientContext)
local ContentIndex = require(ReplicatedStorage.Shared.Content.ContentIndex)
local CreatureModels = require(script.Parent.Parent.Art.CreatureModels)
local EggModels = require(script.Parent.Parent.Art.EggModels)
local EggOdds = require(ReplicatedStorage.Shared.Content.EggOdds)
local Objectives = require(script.Parent.Parent.Objectives)
local Remote = require(script.Parent.Parent.Net.Remote)
local State = require(ReplicatedStorage.Shared.Types.State)
local Theme = require(script.Parent.Parent.UI.Theme)

type ClientContext = ClientContext.ClientContext

local MEADOW_EGG = "EGG-MEADOW"
local AURA_ID = Objectives.AURA_ID

local HudController = {
	name = "HudController",
	dependencies = { "StateController", "InputController", "FollowerController" },
}

local ctxRef: ClientContext? = nil
local gui: ScreenGui? = nil
local refs: { [string]: any } = {}
local toastQueue: { string } = {}
local activeToasts = 0
local cooldownEndsAt = 0
local cooldownTotal = 1
local busy = false

local function t(key: string, params: { [string]: any }?): string
	return (ctxRef :: ClientContext).localizer:format(key, params)
end

local function speciesName(speciesId: string): string
	local species = ContentIndex.species[speciesId]
	return if species then species.name else speciesId
end

local function errorText(code: string): string
	return t("error." .. code)
end

local function pill(
	parent: Instance,
	name: string,
	order: number,
	iconColor: Color3,
	iconShape: "circle" | "egg"
): TextLabel
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.LayoutOrder = order
	frame.Size = UDim2.fromOffset(150, 48)
	frame.AutomaticSize = Enum.AutomaticSize.X
	frame.BackgroundColor3 = Theme.colors.panel
	frame.BackgroundTransparency = 0.1
	Theme.corner(frame, 24)
	Theme.stroke(frame, 2)
	Theme.padding(frame, 8)
	frame.Parent = parent
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0, 8)
	layout.Parent = frame
	local icon = Instance.new("Frame")
	icon.Name = "Icon"
	icon.Size = if iconShape == "egg" then UDim2.fromOffset(24, 30) else UDim2.fromOffset(28, 28)
	icon.BackgroundColor3 = iconColor
	Theme.corner(icon, 16)
	Theme.stroke(icon, 2)
	icon.Parent = frame
	local label =
		Theme.label({ name = "Value", text = "", size = UDim2.fromOffset(0, 32), textSize = 24, parent = frame })
	label.AutomaticSize = Enum.AutomaticSize.X
	label.TextWrapped = false
	return label
end

local function modal(name: string, title: string): (Frame, Frame)
	local root = Instance.new("Frame")
	root.Name = name
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.52)
	root.Size = UDim2.fromScale(0.9, 0.78)
	root.BackgroundColor3 = Theme.colors.panel
	root.BackgroundTransparency = 0.04
	root.Visible = false
	root.ZIndex = 10
	Theme.corner(root, 18)
	Theme.stroke(root, 3)
	Theme.padding(root, 16)
	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = Vector2.new(620, 560)
	constraint.Parent = root
	root.Parent = gui

	local header =
		Theme.label({ name = "Title", text = title, size = UDim2.new(1, -120, 0, 40), textSize = 28, parent = root })
	header.ZIndex = 11
	local close = Theme.button({
		name = "Close",
		text = t("panel.close"),
		size = UDim2.fromOffset(104, 48),
		color = Theme.colors.secondary,
		parent = root,
	})
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.fromScale(1, 0)
	close.ZIndex = 11
	close.Activated:Connect(function()
		root.Visible = false
	end)

	local body = Instance.new("Frame")
	body.Name = "Body"
	body.BackgroundTransparency = 1
	body.Position = UDim2.fromOffset(0, 56)
	body.Size = UDim2.new(1, 0, 1, -56)
	body.ZIndex = 11
	body.Parent = root
	return root, body
end

local function selectFirstButton(container: Instance)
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

local function portrait(parent: Instance, speciesId: string, size: number, aura: string?): ViewportFrame
	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "Portrait"
	viewport.Size = UDim2.fromOffset(size, size)
	viewport.BackgroundColor3 = Theme.colors.panelSoft
	viewport.Ambient = Color3.fromRGB(200, 200, 200)
	viewport.LightColor = Color3.fromRGB(255, 255, 255)
	viewport.LightDirection = Vector3.new(-1, -1, -1)
	Theme.corner(viewport, 12)
	local model = CreatureModels.build(speciesId)
	model.Parent = viewport
	if aura then
		local definition = ContentIndex.cosmetics[aura]
		if definition then
			local auraModel = CreatureModels.buildAura(aura, definition.visual.colorHex, definition.visual.accentHex)
			local leaves = auraModel:GetChildren()
			for index, leaf in leaves do
				if leaf:IsA("BasePart") then
					local angle = (index / #leaves) * math.pi * 2
					local position = Vector3.new(math.cos(angle) * 1.5, 1.2, math.sin(angle) * 1.5)
					leaf.CFrame = CFrame.lookAt(position, Vector3.new(0, 1.2, 0))
				end
			end
			auraModel.Parent = viewport
		end
	end
	local camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.CFrame = CFrame.lookAt(Vector3.new(2.4, 2.6, -5.2), Vector3.new(0, 1.2, 0))
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	viewport.Parent = parent
	return viewport
end

-- Toasts ------------------------------------------------------------------------------------------

local function pumpToasts()
	local container = refs.toasts :: Frame
	while activeToasts < 2 and #toastQueue > 0 do
		local text = table.remove(toastQueue, 1) :: string
		activeToasts += 1
		local toast = Instance.new("TextLabel")
		toast.Name = "Toast"
		toast.Size = UDim2.new(1, 0, 0, 44)
		toast.BackgroundColor3 = Theme.colors.panel
		toast.BackgroundTransparency = 0.05
		toast.TextColor3 = Theme.colors.text
		toast.FontFace = Theme.font
		toast.TextSize = 20
		toast.TextWrapped = true
		toast.Text = text
		Theme.corner(toast, 12)
		Theme.stroke(toast, 2, Theme.colors.accent)
		toast.Parent = container
		task.delay(3.2, function()
			toast:Destroy()
			activeToasts -= 1
			pumpToasts()
		end)
	end
end

function HudController.toast(_self: any, text: string)
	table.insert(toastQueue, text)
	if #toastQueue > 4 then
		table.remove(toastQueue, 1)
	end
	if refs.toasts then
		pumpToasts()
	end
end

-- Ability button ------------------------------------------------------------------------------------

function HudController.abilityButton(_self: any): TextButton
	return refs.ability
end

function HudController.setCooldown(_self: any, endsAt: number)
	cooldownEndsAt = endsAt
	cooldownTotal = math.max(0.1, endsAt - workspace:GetServerTimeNow())
end

local function equippedView(state: State.PlayerState): State.CreatureView?
	local id = state.equipped[1]
	if id == nil then
		return nil
	end
	for _, creature in state.creatures do
		if creature.id == id then
			return creature
		end
	end
	return nil
end

-- Creatures panel -----------------------------------------------------------------------------------

local function renderCreatures(state: State.PlayerState)
	local list = refs.creatureList :: ScrollingFrame
	for _, child in list:GetChildren() do
		if child:IsA("Frame") or child:IsA("TextLabel") then
			child:Destroy()
		end
	end
	refs.creaturesTitle.Text =
		t("panel.creatures.title", { count = #state.creatures, capacity = state.creatureCapacity })
	if #state.creatures == 0 then
		Theme.label({ name = "Empty", text = t("panel.creatures.empty"), size = UDim2.new(1, 0, 0, 60), parent = list })
		return
	end
	local ownsAura = table.find(state.cosmeticsOwned, AURA_ID) ~= nil
	for index, creature in state.creatures do
		local species = ContentIndex.species[creature.speciesId]
		local card = Instance.new("Frame")
		card.Name = "Creature_" .. index
		card.LayoutOrder = index
		card.Size = UDim2.new(1, -8, 0, 104)
		card.BackgroundColor3 = Theme.colors.panelSoft
		Theme.corner(card, 14)
		if creature.equipped then
			Theme.stroke(card, 3, Theme.colors.accent)
		end
		card.Parent = list
		local art = portrait(card, creature.speciesId, 88, creature.aura)
		art.Position = UDim2.fromOffset(8, 8)
		local name = Theme.label({
			name = "Name",
			text = speciesName(creature.speciesId),
			size = UDim2.new(1, -330, 0, 30),
			textSize = 24,
			parent = card,
		})
		name.Position = UDim2.fromOffset(108, 14)
		local info = Theme.label({
			name = "Info",
			text = t(
				"panel.creatures.level",
				{ level = creature.level, element = if species then species.element else "?" }
			),
			size = UDim2.new(1, -330, 0, 26),
			textSize = 18,
			parent = card,
		})
		info.TextColor3 = Theme.colors.textMuted
		info.Position = UDim2.fromOffset(108, 48)

		local equip = Theme.button({
			name = "Equip",
			text = if creature.equipped then t("panel.creatures.unequip") else t("panel.creatures.equip"),
			size = UDim2.fromOffset(112, 48),
			color = if creature.equipped then Theme.colors.secondary else Theme.colors.primary,
			parent = card,
		})
		equip.AnchorPoint = Vector2.new(1, 0.5)
		equip.Position = UDim2.new(1, -8, 0.5, 0)
		equip.Activated:Connect(function()
			if busy then
				return
			end
			busy = true
			local contract = if creature.equipped then "RequestUnequipCreature" else "RequestEquipCreature"
			local response = Remote.request(contract, { instanceId = creature.id })
			busy = false
			if response.ok then
				local key = if creature.equipped then "toast.unequipped" else "toast.equipped"
				HudController:toast(t(key, { name = speciesName(creature.speciesId) }))
				if not creature.equipped then
					(ctxRef :: ClientContext).get("FollowerController"):celebrate(Players.LocalPlayer)
				end
			else
				HudController:toast(errorText(response.code))
			end
		end)

		if ownsAura then
			local hasAura = creature.aura == AURA_ID
			local auraButton = Theme.button({
				name = "Aura",
				text = if hasAura then t("panel.creatures.auraOn") else t("panel.creatures.auraOff"),
				size = UDim2.fromOffset(112, 48),
				color = if hasAura then Theme.colors.primary else Theme.colors.secondary,
				parent = card,
			})
			auraButton.AnchorPoint = Vector2.new(1, 0.5)
			auraButton.Position = UDim2.new(1, -128, 0.5, 0)
			auraButton.Activated:Connect(function()
				if busy then
					return
				end
				busy = true
				local response = Remote.request("RequestEquipCosmetic", {
					instanceId = creature.id,
					slot = "Aura",
					cosmeticId = if hasAura then nil else AURA_ID,
				})
				busy = false
				if response.ok then
					HudController:toast(t(if hasAura then "toast.auraOff" else "toast.auraOn"))
				else
					HudController:toast(errorText(response.code))
				end
			end)
		end
	end
end

function HudController.toggleCreatures(_self: any)
	local panel = refs.creaturesPanel :: Frame
	refs.hatchPanel.Visible = false
	panel.Visible = not panel.Visible
	if panel.Visible then
		selectFirstButton(panel)
	end
end

-- Hatchery panel ------------------------------------------------------------------------------------

local function renderHatch(state: State.PlayerState)
	local count = state.eggs[MEADOW_EGG] or 0
	refs.hatchOwned.Text = t("panel.hatch.owned", { count = count })
	local egg = ContentIndex.eggs[MEADOW_EGG]
	local discovered: { [string]: boolean } = {}
	for _, creature in state.creatures do
		discovered[creature.speciesId] = true
	end
	local odds = EggOdds.speciesOdds(
		EggOdds.rollTableFor(egg, ContentIndex.eggOverrides[MEADOW_EGG]),
		discovered,
		ContentIndex.newSpeciesWeight,
		ContentIndex.knownSpeciesWeight
	)
	local ids = {}
	for speciesId in odds do
		table.insert(ids, speciesId)
	end
	table.sort(ids)
	local lines = {}
	for _, speciesId in ids do
		table.insert(
			lines,
			t(
				"panel.hatch.odds",
				{ name = speciesName(speciesId), percent = math.floor(odds[speciesId] * 1000 + 0.5) / 10 }
			)
		)
	end
	refs.hatchOdds.Text = table.concat(lines, "   ·   ")
	local button = refs.hatchButton :: TextButton
	button.Text = if count > 0 then t("panel.hatch.button") else t("panel.hatch.none")
	button.BackgroundColor3 = if count > 0 then Theme.colors.primary else Theme.colors.disabled
	button.Active = count > 0
end

local function showReveal(speciesId: string, isNew: boolean)
	local stage = refs.hatchStage :: Frame
	for _, child in stage:GetChildren() do
		child:Destroy()
	end
	local reduced = Accessibility.reducedMotion()
	-- Egg wobble, then the creature appears.
	local viewport = Instance.new("ViewportFrame")
	viewport.Size = UDim2.fromScale(1, 1)
	viewport.BackgroundTransparency = 1
	viewport.Ambient = Color3.fromRGB(210, 210, 210)
	viewport.Parent = stage
	local camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.CFrame = CFrame.lookAt(Vector3.new(0, 1.6, -7), Vector3.new(0, 1.1, 0))
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	local egg = EggModels.build(MEADOW_EGG)
	egg:PivotTo(CFrame.new(0, 1.1, 0))
	egg.Parent = viewport
	if not reduced then
		for i = 1, 6 do
			egg:PivotTo(CFrame.new(0, 1.1, 0) * CFrame.Angles(0, 0, math.rad(if i % 2 == 0 then 12 else -12)))
			task.wait(0.12)
		end
	end
	egg:Destroy()
	local creature = CreatureModels.build(speciesId)
	creature:PivotTo(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.rad(180), 0))
	creature.Parent = viewport
	refs.hatchResult.Text =
		t(if isNew then "panel.hatch.resultNew" else "panel.hatch.result", { name = speciesName(speciesId) })
	if not reduced then
		local spin = 0
		local connection: RBXScriptConnection? = nil
		connection = RunService.RenderStepped:Connect(function(dt: number)
			spin += dt * 1.5
			if creature.Parent == nil then
				(connection :: RBXScriptConnection):Disconnect()
				return
			end
			creature:PivotTo(CFrame.Angles(0, math.rad(180) + spin, 0))
		end)
	end
end

function HudController.openHatch(_self: any)
	refs.creaturesPanel.Visible = false
	refs.hatchPanel.Visible = true
	refs.hatchResult.Text = ""
	local state = (ctxRef :: ClientContext).get("StateController"):get()
	if state then
		renderHatch(state)
	end
	selectFirstButton(refs.hatchPanel)
end

-- Rendering -----------------------------------------------------------------------------------------

local function render(state: State.PlayerState)
	Accessibility.setProfileReducedMotion(state.reducedMotion)
	refs.loading.Visible = false
	refs.coins.Text = t("hud.coins", { count = state.coins })
	refs.eggs.Text = t("hud.eggs", { count = state.eggTotal, capacity = state.eggCapacity })
	local equipped = equippedView(state)
	local followerFrame = (refs.follower :: TextLabel).Parent
	local followerIcon = if followerFrame then followerFrame:FindFirstChild("Icon") else nil
	if followerIcon and followerIcon:IsA("Frame") then
		local species = if equipped then ContentIndex.species[equipped.speciesId] else nil
		followerIcon.BackgroundColor3 = if species
			then Theme.elementColors[species.element] or Theme.colors.primary
			else Theme.colors.disabled
	end
	refs.follower.Text = if equipped
		then t("hud.follower", { name = speciesName(equipped.speciesId) })
		else t("hud.noFollower")
	local objective = Objectives.current(state)
	refs.objective.Text = t("objective." .. objective)

	local ability = refs.ability :: TextButton
	if equipped then
		local species = ContentIndex.species[equipped.speciesId]
		local definition = ContentIndex.abilities[species.abilityId]
		ability.BackgroundColor3 = Theme.elementColors[species.element] or Theme.colors.primary
		refs.abilityName.Text = definition.name
	else
		ability.BackgroundColor3 = Theme.colors.disabled
		refs.abilityName.Text = t("hud.abilityNone")
	end
	refs.abilityHint.Text = (ctxRef :: ClientContext).get("InputController"):hint("UseAbility")
	refs.creaturesHint.Text = (ctxRef :: ClientContext).get("InputController"):hint("ToggleCreatures")
	renderCreatures(state)
	if refs.hatchPanel.Visible then
		renderHatch(state)
	end
end

local function build(ctx: ClientContext)
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local screen = Instance.new("ScreenGui")
	screen.Name = "EggVerseHud"
	screen.ResetOnSpawn = false
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	screen.DisplayOrder = 5
	gui = screen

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

	-- Top-left stats
	local stats = Instance.new("Frame")
	stats.Name = "Stats"
	stats.BackgroundTransparency = 1
	stats.AnchorPoint = Vector2.new(0, 1)
	stats.Position = UDim2.new(0, 16, 1, -64)
	stats.Size = UDim2.fromOffset(300, 170)
	stats.Parent = screen
	local statsLayout = Instance.new("UIListLayout")
	statsLayout.Padding = UDim.new(0, 8)
	statsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	statsLayout.Parent = stats
	refs.coins = pill(stats, "Coins", 1, Theme.colors.accent, "circle")
	refs.eggs = pill(stats, "Eggs", 2, Theme.colors.egg, "egg")
	refs.follower = pill(stats, "Follower", 3, Theme.elementColors.Nature, "circle")
	refs.follower.TextSize = 18

	-- Objective + toasts (top centre)
	local top = Instance.new("Frame")
	top.Name = "Guide"
	top.AnchorPoint = Vector2.new(0.5, 0)
	top.Position = UDim2.new(0.5, 0, 0, 12)
	top.Size = UDim2.fromOffset(440, 220)
	top.BackgroundTransparency = 1
	top.ZIndex = 20 -- goal + toasts stay readable above open panels
	top.Parent = screen
	local topLayout = Instance.new("UIListLayout")
	topLayout.Padding = UDim.new(0, 8)
	topLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	topLayout.SortOrder = Enum.SortOrder.LayoutOrder
	topLayout.Parent = top
	local objectiveCard = Instance.new("Frame")
	objectiveCard.Name = "Objective"
	objectiveCard.LayoutOrder = 1
	objectiveCard.Size = UDim2.fromScale(1, 0)
	objectiveCard.AutomaticSize = Enum.AutomaticSize.Y
	objectiveCard.BackgroundColor3 = Theme.colors.panel
	objectiveCard.BackgroundTransparency = 0.08
	Theme.corner(objectiveCard, 14)
	Theme.stroke(objectiveCard, 2, Theme.colors.accent)
	Theme.padding(objectiveCard, 10)
	objectiveCard.Parent = top
	local objectiveLayout = Instance.new("UIListLayout")
	objectiveLayout.Padding = UDim.new(0, 2)
	objectiveLayout.SortOrder = Enum.SortOrder.LayoutOrder
	objectiveLayout.Parent = objectiveCard
	local objectiveTitle = Theme.label({
		name = "Title",
		text = t("objective.title"),
		size = UDim2.new(1, 0, 0, 22),
		textSize = 18,
		parent = objectiveCard,
	})
	objectiveTitle.TextColor3 = Theme.colors.accent
	objectiveTitle.LayoutOrder = 1
	refs.objective =
		Theme.label({ name = "Text", text = "", size = UDim2.fromScale(1, 0), textSize = 20, parent = objectiveCard })
	refs.objective.AutomaticSize = Enum.AutomaticSize.Y
	refs.objective.LayoutOrder = 2
	local toasts = Instance.new("Frame")
	toasts.Name = "Toasts"
	toasts.LayoutOrder = 2
	toasts.BackgroundTransparency = 1
	toasts.Size = UDim2.new(1, 0, 0, 100)
	toasts.Parent = top
	local toastLayout = Instance.new("UIListLayout")
	toastLayout.Padding = UDim.new(0, 6)
	toastLayout.SortOrder = Enum.SortOrder.LayoutOrder
	toastLayout.Parent = toasts
	refs.toasts = toasts

	-- Creatures button (left middle)
	local creaturesButton = Theme.button({
		name = "CreaturesButton",
		text = t("hud.creatures"),
		size = UDim2.fromOffset(132, 64),
		color = Theme.colors.secondary,
		textSize = 22,
		parent = screen,
	})
	creaturesButton.AnchorPoint = Vector2.new(1, 1)
	creaturesButton.Position = UDim2.new(1, -148, 1, -192)
	refs.creaturesHint = Theme.label({
		name = "Hint",
		text = "",
		size = UDim2.fromOffset(40, 20),
		textSize = 16,
		parent = creaturesButton,
	})
	refs.creaturesHint.Position = UDim2.new(1, -38, 0, 2)
	refs.creaturesHint.TextXAlignment = Enum.TextXAlignment.Right
	refs.creaturesHint.TextColor3 = Theme.colors.textMuted

	-- Ability button (bottom right, above the touch jump button)
	local ability =
		Theme.button({ name = "AbilityButton", text = "", size = UDim2.fromOffset(108, 108), parent = screen })
	ability.AnchorPoint = Vector2.new(1, 1)
	ability.Position = UDim2.new(1, -24, 1, -170)
	local abilityCorner = ability:FindFirstChildOfClass("UICorner")
	if abilityCorner then
		abilityCorner.CornerRadius = UDim.new(0.5, 0)
	end
	refs.ability = ability
	refs.abilityName = Theme.label({
		name = "AbilityName",
		text = "",
		size = UDim2.new(1, -12, 0, 44),
		textSize = 20,
		parent = ability,
	})
	refs.abilityName.Position = UDim2.fromOffset(6, 30)
	refs.abilityName.TextXAlignment = Enum.TextXAlignment.Center
	refs.abilityHint =
		Theme.label({ name = "Hint", text = "", size = UDim2.new(1, 0, 0, 20), textSize = 16, parent = ability })
	refs.abilityHint.Position = UDim2.fromOffset(0, 76)
	refs.abilityHint.TextXAlignment = Enum.TextXAlignment.Center
	local cooldown = Instance.new("Frame")
	cooldown.Name = "Cooldown"
	cooldown.BackgroundColor3 = Color3.new(0, 0, 0)
	cooldown.BackgroundTransparency = 0.45
	cooldown.AnchorPoint = Vector2.new(0, 1)
	cooldown.Position = UDim2.fromScale(0, 1)
	cooldown.Size = UDim2.fromScale(1, 0)
	cooldown.ZIndex = 3
	Theme.corner(cooldown, 0)
	local cooldownCorner = cooldown:FindFirstChildOfClass("UICorner")
	if cooldownCorner then
		cooldownCorner.CornerRadius = UDim.new(0.5, 0)
	end
	cooldown.Parent = ability
	RunService.RenderStepped:Connect(function()
		local remaining = cooldownEndsAt - workspace:GetServerTimeNow()
		cooldown.Size = UDim2.fromScale(1, if remaining > 0 then math.clamp(remaining / cooldownTotal, 0, 1) else 0)
	end)

	-- Panels
	local creaturesPanel, creaturesBody = modal("CreaturesPanel", "")
	refs.creaturesPanel = creaturesPanel
	refs.creaturesTitle = creaturesPanel:FindFirstChild("Title")
	local list = Instance.new("ScrollingFrame")
	list.Name = "List"
	list.Size = UDim2.fromScale(1, 1)
	list.BackgroundTransparency = 1
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 8
	list.Selectable = false
	list.Parent = creaturesBody
	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 8)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = list
	refs.creatureList = list

	local hatchPanel, hatchBody = modal("HatchPanel", t("panel.hatch.title"))
	refs.hatchPanel = hatchPanel
	local hatchLayout = Instance.new("UIListLayout")
	hatchLayout.Padding = UDim.new(0, 8)
	hatchLayout.SortOrder = Enum.SortOrder.LayoutOrder
	hatchLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	hatchLayout.Parent = hatchBody
	refs.hatchOwned =
		Theme.label({ name = "Owned", text = "", size = UDim2.new(1, 0, 0, 30), textSize = 22, parent = hatchBody })
	refs.hatchOwned.LayoutOrder = 1
	refs.hatchOdds =
		Theme.label({ name = "Odds", text = "", size = UDim2.new(1, 0, 0, 28), textSize = 18, parent = hatchBody })
	refs.hatchOdds.LayoutOrder = 2
	refs.hatchOdds.TextColor3 = Theme.colors.textMuted
	local stage = Instance.new("Frame")
	stage.Name = "Stage"
	stage.LayoutOrder = 3
	stage.Size = UDim2.new(1, 0, 1, -190)
	stage.BackgroundColor3 = Theme.colors.panelSoft
	Theme.corner(stage, 14)
	stage.Parent = hatchBody
	refs.hatchStage = stage
	refs.hatchResult =
		Theme.label({ name = "Result", text = "", size = UDim2.new(1, 0, 0, 34), textSize = 24, parent = hatchBody })
	refs.hatchResult.LayoutOrder = 4
	refs.hatchResult.TextXAlignment = Enum.TextXAlignment.Center
	local hatchButton = Theme.button({
		name = "HatchButton",
		text = "",
		size = UDim2.new(1, 0, 0, 60),
		textSize = 22,
		parent = hatchBody,
	})
	hatchButton.LayoutOrder = 5
	refs.hatchButton = hatchButton
	hatchButton.Activated:Connect(function()
		local state = ctx.get("StateController"):get()
		if busy or state == nil or (state.eggs[MEADOW_EGG] or 0) < 1 then
			return
		end
		busy = true
		hatchButton.Active = false
		local response = Remote.request("RequestHatchEgg", { eggTypeId = MEADOW_EGG, count = 1 })
		if response.ok then
			local result = response.data.results[1]
			showReveal(result.speciesId, result.isNew)
		else
			HudController:toast(errorText(response.code))
		end
		busy = false
		hatchButton.Active = true
	end)

	refs.loading = Theme.label({
		name = "Loading",
		text = t("hud.loading"),
		size = UDim2.fromOffset(360, 40),
		textSize = 22,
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
		end
	end)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		local state = ctx.get("StateController"):get()
		if state then
			render(state)
		end
	end)
end

function HudController.init(_self: any, ctx: ClientContext)
	ctxRef = ctx
end

function HudController.start(_self: any, ctx: ClientContext)
	build(ctx)
	local stateController = ctx.get("StateController")
	stateController.changed:connect(render)
	local state = stateController:get()
	if state then
		render(state)
	end
	pumpToasts()
	-- Keep the HUD tween-free with reduced motion; otherwise pulse the goal card when it changes.
	local lastObjective = ""
	stateController.changed:connect(function(next: State.PlayerState)
		local objective = Objectives.current(next)
		if objective ~= lastObjective and not Accessibility.reducedMotion() and lastObjective ~= "" then
			local card = (refs.objective :: TextLabel).Parent :: Frame
			card.BackgroundColor3 = Theme.colors.primary
			TweenService:Create(card, TweenInfo.new(0.8), { BackgroundColor3 = Theme.colors.panel }):Play()
		end
		lastObjective = objective
	end)
end

return HudController
