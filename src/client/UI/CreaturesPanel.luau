--!strict
--[[
	CreaturesPanel — inventory presentation (equip / unequip / aura). Pure presentation: callers
	pass state and callbacks; it never sends requests itself. Re-renders only while open (state
	changes while closed just mark it dirty), so hidden ViewportFrames are not rebuilt every push.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Components = require(script.Parent.Components)
local ContentIndex = require(ReplicatedStorage.Shared.Content.ContentIndex)
local State = require(ReplicatedStorage.Shared.Types.State)
local Theme = require(script.Parent.Theme)

local CreaturesPanel = {}

export type Props = {
	t: (key: string, params: { [string]: any }?) -> string,
	auraId: string,
	onEquip: (creature: State.CreatureView) -> (),
	onUnequip: (creature: State.CreatureView) -> (),
	onAura: (creature: State.CreatureView, enable: boolean) -> (),
}

export type CreaturesPanel = {
	root: Frame,
	setState: (state: State.PlayerState) -> (),
	setOpen: (open: boolean) -> (),
	isOpen: () -> boolean,
}

function CreaturesPanel.new(parent: Instance, props: Props): CreaturesPanel
	local t = props.t
	local root, body, close = Components.modal(parent, "CreaturesPanel", "", t("panel.close"))
	local title = root:FindFirstChild("Title") :: TextLabel
	local list = Instance.new("ScrollingFrame")
	list.Name = "List"
	list.Size = UDim2.fromScale(1, 1)
	list.BackgroundTransparency = 1
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 8
	list.Selectable = false
	list.ZIndex = Theme.z.panelContent
	list.Parent = body
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, Theme.spacing.s)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list

	local current: State.PlayerState? = nil
	local dirty = true

	local function card(index: number, creature: State.CreatureView, ownsAura: boolean)
		local species = ContentIndex.species[creature.speciesId]
		local ability = if species then ContentIndex.abilities[species.abilityId] else nil
		local frame = Instance.new("Frame")
		frame.Name = "Creature_" .. index
		frame.LayoutOrder = index
		frame.Size = UDim2.new(1, -10, 0, 112)
		frame.BackgroundColor3 = Theme.colors.panelSoft
		Theme.corner(frame, Theme.radius.m)
		if creature.equipped then
			Theme.stroke(frame, 3, Theme.colors.accent)
		end
		frame.Parent = list
		local art = Components.creaturePortrait(frame, creature.speciesId, 92, creature.aura)
		art.Position = UDim2.fromOffset(10, 10)
		local name = Theme.label({
			name = "Name",
			text = if species then species.name else creature.speciesId,
			size = UDim2.new(1, -350, 0, 30),
			textSize = Theme.text.title,
			parent = frame,
		})
		name.Position = UDim2.fromOffset(112, 10)
		local info = Theme.label({
			name = "Info",
			text = t("panel.creatures.level", {
				level = creature.level,
				element = if species then t("element." .. species.element) else "?",
			}),
			size = UDim2.new(1, -350, 0, 24),
			textSize = Theme.text.caption + 2,
			parent = frame,
		})
		info.TextColor3 = Theme.colors.textMuted
		info.Position = UDim2.fromOffset(112, 40)
		if ability then
			local abilityLine = Theme.label({
				name = "Ability",
				text = t("panel.creatures.ability", {
					ability = ability.name,
					description = t("ability." .. ability.id .. ".desc"),
				}),
				size = UDim2.new(1, -350, 0, 40),
				textSize = Theme.text.caption,
				parent = frame,
			})
			abilityLine.TextColor3 = Theme.colors.textMuted
			abilityLine.TextYAlignment = Enum.TextYAlignment.Top
			abilityLine.Position = UDim2.fromOffset(112, 64)
		end

		local equip = Theme.button({
			name = "Equip",
			text = if creature.equipped then t("panel.creatures.unequip") else t("panel.creatures.equip"),
			size = UDim2.fromOffset(112, Theme.touch.primary - 4),
			color = if creature.equipped then Theme.colors.secondary else Theme.colors.primary,
			parent = frame,
		})
		equip.AnchorPoint = Vector2.new(1, 0.5)
		equip.Position = UDim2.new(1, -10, 0.5, 0)
		equip.Activated:Connect(function()
			if creature.equipped then
				props.onUnequip(creature)
			else
				props.onEquip(creature)
			end
		end)

		if ownsAura then
			local hasAura = creature.aura == props.auraId
			local aura = Theme.button({
				name = "Aura",
				text = if hasAura then t("panel.creatures.auraOn") else t("panel.creatures.auraOff"),
				size = UDim2.fromOffset(112, Theme.touch.primary - 4),
				color = if hasAura then Theme.colors.primary else Theme.colors.secondary,
				parent = frame,
			})
			aura.AnchorPoint = Vector2.new(1, 0.5)
			aura.Position = UDim2.new(1, -132, 0.5, 0)
			aura.Activated:Connect(function()
				props.onAura(creature, not hasAura)
			end)
		end
	end

	local function render()
		local state = current
		if state == nil or not root.Visible then
			return
		end
		dirty = false
		for _, child in list:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		title.Text = t("panel.creatures.title", { count = #state.creatures, capacity = state.creatureCapacity })
		if #state.creatures == 0 then
			local empty = Theme.label({
				name = "Empty",
				text = t("panel.creatures.empty"),
				size = UDim2.new(1, 0, 0, 80),
				textSize = Theme.text.bodyLarge,
				parent = list,
			})
			empty.TextXAlignment = Enum.TextXAlignment.Center
			return
		end
		local ownsAura = table.find(state.cosmeticsOwned, props.auraId) ~= nil
		for index, creature in state.creatures do
			card(index, creature, ownsAura)
		end
	end

	local panel: CreaturesPanel
	panel = {
		root = root,
		setState = function(state: State.PlayerState)
			current = state
			dirty = true
			render()
		end,
		setOpen = function(open: boolean)
			root.Visible = open
			if open and dirty then
				render()
			end
		end,
		isOpen = function()
			return root.Visible
		end,
	}
	close.Activated:Connect(function()
		panel.setOpen(false)
	end)
	return panel
end

return CreaturesPanel
