--!strict
--[[
	UI theme TOKENS + primitive helpers (UI_UX_REQUIREMENTS UX-R-002/005, ART_DIRECTION palette).
	A future Figma design system replaces these values in one place (docs/06-architecture/UI_ARCHITECTURE.md):
	colours, element colours, type scale, spacing, radii, z-layers and touch-target sizes.
	- Rounded, legible font (Fredoka One); body ≥ 18 px, headings ≥ 24 px at 1080p (scaled by UIScale).
	- High contrast: white text on dark slate panels (> 10:1); primary buttons #2E7D32 with white text
	  (≈ 5.1:1); touch targets ≥ 44 px, primary actions ≥ 56 px.
]]

local Theme = {}

Theme.font = Font.new("rbxasset://fonts/families/FredokaOne.json")

Theme.colors = {
	panel = Color3.fromHex("#1B2635"),
	panelSoft = Color3.fromHex("#26364B"),
	text = Color3.fromHex("#FFFFFF"),
	textMuted = Color3.fromHex("#C9D4E3"),
	primary = Color3.fromHex("#2E7D32"),
	secondary = Color3.fromHex("#3B4A5E"),
	accent = Color3.fromHex("#F2C94C"),
	egg = Color3.fromHex("#FFF4DC"),
	stroke = Color3.fromHex("#0E151F"),
	disabled = Color3.fromHex("#5A6678"),
	danger = Color3.fromHex("#E5484D"),
	success = Color3.fromHex("#5CC85C"),
	keyCap = Color3.fromHex("#F7F3E8"),
	keyCapText = Color3.fromHex("#1B2635"),
}

-- Type scale (px at 1280×720 reference; UIScale adapts it to the screen).
Theme.text = { caption = 16, body = 20, bodyLarge = 22, title = 24, heading = 28 }

Theme.spacing = { xs = 4, s = 8, m = 12, l = 16, xl = 24 }

Theme.radius = { s = 8, m = 12, l = 18, pill = 24 }

-- Minimum touch targets (UI_UX_REQUIREMENTS: ≥ 44 px, primary ≥ 56 px).
Theme.touch = { min = 44, primary = 56 }

-- Z layers inside the HUD ScreenGui (ZIndexBehavior.Sibling).
Theme.z = { hud = 1, panel = 10, panelContent = 11, guide = 20, toast = 21 }

Theme.elementColors = {
	Nature = Color3.fromHex("#5CC85C"),
	Fire = Color3.fromHex("#FF7A3D"),
	Water = Color3.fromHex("#3DA5FF"),
}

function Theme.corner(parent: Instance, radius: number?)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 12)
	corner.Parent = parent
end

function Theme.stroke(parent: Instance, thickness: number?, color: Color3?)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = thickness or 2
	stroke.Color = color or Theme.colors.stroke
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
end

function Theme.padding(parent: Instance, pixels: number)
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, pixels)
	padding.PaddingBottom = UDim.new(0, pixels)
	padding.PaddingLeft = UDim.new(0, pixels)
	padding.PaddingRight = UDim.new(0, pixels)
	padding.Parent = parent
end

function Theme.label(props: {
	name: string,
	text: string,
	size: UDim2,
	textSize: number?,
	heading: boolean?,
	parent: Instance?,
}): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = props.name
	label.BackgroundTransparency = 1
	label.Size = props.size
	label.Text = props.text
	label.TextColor3 = Theme.colors.text
	label.FontFace = Theme.font
	label.TextSize = props.textSize or 20
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = props.parent
	return label
end

function Theme.button(props: {
	name: string,
	text: string,
	size: UDim2,
	color: Color3?,
	textSize: number?,
	parent: Instance?,
}): TextButton
	local button = Instance.new("TextButton")
	button.Name = props.name
	button.Size = props.size
	button.BackgroundColor3 = props.color or Theme.colors.primary
	button.AutoButtonColor = true
	button.Text = props.text
	button.TextColor3 = Theme.colors.text
	button.FontFace = Theme.font
	button.TextSize = props.textSize or 20
	button.TextWrapped = true
	button.Selectable = true
	Theme.corner(button, 12)
	Theme.stroke(button, 2)
	button.Parent = props.parent
	return button
end

return Theme
