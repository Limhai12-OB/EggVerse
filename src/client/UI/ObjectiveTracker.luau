--!strict
--[[
	ObjectiveTracker — the "Goal" card (first-session guidance). Presentation only: shows the text
	for an Objectives.Guidance and flashes briefly when the objective changes (not with reduced
	motion). Lives in the top-right guide column, clear of Roblox chat (top-left).
]]

local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)

local ObjectiveTracker = {}

export type ObjectiveTracker = {
	card: Frame,
	set: (text: string, changed: boolean, reducedMotion: boolean) -> (),
}

function ObjectiveTracker.new(parent: Instance, title: string): ObjectiveTracker
	local card = Instance.new("Frame")
	card.Name = "Objective"
	card.LayoutOrder = 1
	card.Size = UDim2.fromScale(1, 0)
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.BackgroundColor3 = Theme.colors.panel
	card.BackgroundTransparency = 0.08
	card.ZIndex = Theme.z.guide
	Theme.corner(card, Theme.radius.m)
	Theme.stroke(card, 2, Theme.colors.accent)
	Theme.padding(card, Theme.spacing.m)
	card.Parent = parent
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 2)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = card
	local heading = Theme.label({
		name = "Title",
		text = title,
		size = UDim2.new(1, 0, 0, 20),
		textSize = Theme.text.caption,
		parent = card,
	})
	heading.TextColor3 = Theme.colors.accent
	heading.LayoutOrder = 1
	heading.ZIndex = Theme.z.guide
	local text = Theme.label({
		name = "Text",
		text = "",
		size = UDim2.fromScale(1, 0),
		textSize = Theme.text.body,
		parent = card,
	})
	text.AutomaticSize = Enum.AutomaticSize.Y
	text.LayoutOrder = 2
	text.ZIndex = Theme.z.guide

	return {
		card = card,
		set = function(value: string, changed: boolean, reducedMotion: boolean)
			text.Text = value
			if changed and not reducedMotion then
				card.BackgroundColor3 = Theme.colors.primary
				TweenService:Create(card, TweenInfo.new(0.8), { BackgroundColor3 = Theme.colors.panel }):Play()
			end
		end,
	}
end

return ObjectiveTracker
