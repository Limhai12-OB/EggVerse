--!strict
--[[
	Development-only readiness badge (never shown in Production).
	Bottom-left, small, non-interactive, high-contrast text; no animation (reduced-motion safe).
]]

export type Tone = "neutral" | "good" | "bad"

export type Indicator = {
	setText: (text: string, tone: Tone) -> (),
	destroy: () -> (),
}

local TONE_COLORS: { [string]: Color3 } = {
	neutral = Color3.fromRGB(40, 48, 56),
	good = Color3.fromRGB(24, 94, 58),
	bad = Color3.fromRGB(128, 32, 32),
}

local DevReadinessIndicator = {}

function DevReadinessIndicator.create(parent: Instance): Indicator
	local gui = Instance.new("ScreenGui")
	gui.Name = "EggVerseDevReadiness"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 1000
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local label = Instance.new("TextLabel")
	label.Name = "Status"
	label.AnchorPoint = Vector2.new(0, 1)
	label.Position = UDim2.new(0, 8, 1, -8)
	label.AutomaticSize = Enum.AutomaticSize.XY
	label.Size = UDim2.fromOffset(0, 0)
	label.BackgroundColor3 = TONE_COLORS.neutral
	label.BackgroundTransparency = 0.15
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 14
	label.Text = ""
	label.Active = false
	label.Parent = gui

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 8)
	padding.PaddingRight = UDim.new(0, 8)
	padding.PaddingTop = UDim.new(0, 4)
	padding.PaddingBottom = UDim.new(0, 4)
	padding.Parent = label

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = label

	gui.Parent = parent

	return {
		setText = function(text: string, tone: Tone)
			label.Text = text
			label.BackgroundColor3 = TONE_COLORS[tone]
		end,
		destroy = function()
			gui:Destroy()
		end,
	}
end

return DevReadinessIndicator
