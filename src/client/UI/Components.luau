--!strict
--[[
	Reusable presentation components (native Roblox UI). Each takes plain values and returns
	Instances; none reads game state or sends requests. Replace these with the Figma design-system
	components later without touching controllers or server code (UI_ARCHITECTURE.md).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ContentIndex = require(ReplicatedStorage.Shared.Content.ContentIndex)
local CreatureModels = require(script.Parent.Parent.Art.CreatureModels)
local EggModels = require(script.Parent.Parent.Art.EggModels)
local Theme = require(script.Parent.Theme)
local ViewportFraming = require(script.Parent.Parent.Art.ViewportFraming)

local Components = {}

export type Hint = { kind: "text" | "image" | "none", text: string, image: string }

-- Rounded stat pill: icon + value label. Returns the value label.
function Components.statPill(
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
	Theme.corner(frame, Theme.radius.pill)
	Theme.stroke(frame, 2)
	Theme.padding(frame, Theme.spacing.s)
	frame.Parent = parent
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0, Theme.spacing.s)
	layout.Parent = frame
	local icon = Instance.new("Frame")
	icon.Name = "Icon"
	icon.Size = if iconShape == "egg" then UDim2.fromOffset(24, 30) else UDim2.fromOffset(28, 28)
	icon.BackgroundColor3 = iconColor
	Theme.corner(icon, 16)
	Theme.stroke(icon, 2)
	icon.Parent = frame
	local label = Theme.label({
		name = "Value",
		text = "",
		size = UDim2.fromOffset(0, 32),
		textSize = Theme.text.title,
		parent = frame,
	})
	label.AutomaticSize = Enum.AutomaticSize.X
	label.TextWrapped = false
	return label
end

-- Centred modal panel with a title and a Close button. Returns (root, body, closeButton).
function Components.modal(parent: Instance, name: string, title: string, closeText: string): (Frame, Frame, TextButton)
	local root = Instance.new("Frame")
	root.Name = name
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.52)
	root.Size = UDim2.fromScale(0.9, 0.8)
	root.BackgroundColor3 = Theme.colors.panel
	root.BackgroundTransparency = 0.04
	root.Visible = false
	root.ZIndex = Theme.z.panel
	Theme.corner(root, Theme.radius.l)
	Theme.stroke(root, 3)
	Theme.padding(root, Theme.spacing.l)
	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = Vector2.new(620, 580)
	constraint.Parent = root
	root.Parent = parent

	local header = Theme.label({
		name = "Title",
		text = title,
		size = UDim2.new(1, -120, 0, 40),
		textSize = Theme.text.heading,
		parent = root,
	})
	header.ZIndex = Theme.z.panelContent
	local close = Theme.button({
		name = "Close",
		text = closeText,
		size = UDim2.fromOffset(104, Theme.touch.min + 4),
		color = Theme.colors.secondary,
		parent = root,
	})
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.fromScale(1, 0)
	close.ZIndex = Theme.z.panelContent

	local body = Instance.new("Frame")
	body.Name = "Body"
	body.BackgroundTransparency = 1
	body.Position = UDim2.fromOffset(0, 56)
	body.Size = UDim2.new(1, 0, 1, -56)
	body.ZIndex = Theme.z.panelContent
	body.Parent = root
	return root, body, close
end

-- Key/button cap shown at a control's top-left corner (keyboard letter or gamepad glyph).
-- Hidden for touch, where the control itself is the input.
function Components.keyCap(parent: GuiObject): (Hint) -> ()
	local cap = Instance.new("Frame")
	cap.Name = "KeyCap"
	cap.AnchorPoint = Vector2.new(0.5, 0.5)
	cap.Position = UDim2.fromOffset(6, 6)
	cap.Size = UDim2.fromOffset(30, 30)
	cap.BackgroundColor3 = Theme.colors.keyCap
	cap.ZIndex = (parent.ZIndex or 1) + 3
	Theme.corner(cap, 8)
	Theme.stroke(cap, 2, Theme.colors.stroke)
	cap.Parent = parent
	local text = Instance.new("TextLabel")
	text.Name = "Text"
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(1, 1)
	text.FontFace = Theme.font
	text.TextSize = 18
	text.TextColor3 = Theme.colors.keyCapText
	text.ZIndex = cap.ZIndex + 1
	text.Parent = cap
	local image = Instance.new("ImageLabel")
	image.Name = "Glyph"
	image.BackgroundTransparency = 1
	image.Size = UDim2.fromScale(0.9, 0.9)
	image.AnchorPoint = Vector2.new(0.5, 0.5)
	image.Position = UDim2.fromScale(0.5, 0.5)
	image.ZIndex = cap.ZIndex + 1
	image.Parent = cap
	return function(hint: Hint)
		cap.Visible = hint.kind ~= "none"
		text.Visible = hint.kind == "text"
		text.Text = hint.text
		image.Visible = hint.kind == "image"
		image.Image = hint.image
		cap.BackgroundTransparency = if hint.kind == "image" then 1 else 0
		local stroke = cap:FindFirstChildOfClass("UIStroke")
		if stroke then
			stroke.Enabled = hint.kind == "text"
		end
	end
end

local function viewport(parent: Instance, size: UDim2, cameraFrom: Vector3, lookAt: Vector3): (ViewportFrame, Camera)
	local frame = Instance.new("ViewportFrame")
	frame.Name = "Portrait"
	frame.Size = size
	frame.BackgroundColor3 = Theme.colors.panelSoft
	frame.Ambient = Color3.fromRGB(200, 200, 200)
	frame.LightColor = Color3.fromRGB(255, 255, 255)
	frame.LightDirection = Vector3.new(-1, -1, -1)
	Theme.corner(frame, Theme.radius.m)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.CFrame = CFrame.lookAt(cameraFrom, lookAt)
	camera.Parent = frame
	frame.CurrentCamera = camera
	frame.Parent = parent
	return frame, camera
end

-- Static creature portrait (optionally with its aura arranged around it).
function Components.creaturePortrait(parent: Instance, speciesId: string, pixels: number, aura: string?): ViewportFrame
	local frame, camera =
		viewport(parent, UDim2.fromOffset(pixels, pixels), Vector3.new(2.4, 2.6, -5.2), Vector3.new(0, 1.2, 0))
	local creature = CreatureModels.build(speciesId)
	creature.Parent = frame
	local definition = if aura then ContentIndex.cosmetics[aura] else nil
	if definition then
		local auraModel =
			CreatureModels.buildAura(definition.id, definition.visual.colorHex, definition.visual.accentHex)
		local leaves = auraModel:GetChildren()
		for index, leaf in leaves do
			if leaf:IsA("BasePart") then
				local angle = (index / #leaves) * math.pi * 2
				local position = Vector3.new(math.cos(angle) * 1.5, 1.2, math.sin(angle) * 1.5)
				leaf.CFrame = CFrame.lookAt(position, Vector3.new(0, 1.2, 0))
			end
		end
		auraModel.Parent = frame
	end
	-- Fit the creature itself (the aura ring may run past the edge, as with procedural portraits).
	ViewportFraming.fitImported(camera, creature, 1, 1.0)
	return frame
end

-- Egg icon viewport (hatch panel header).
function Components.eggIcon(parent: Instance, eggTypeId: string, pixels: number): ViewportFrame
	local frame, camera =
		viewport(parent, UDim2.fromOffset(pixels, pixels), Vector3.new(0, 0.5, -4.6), Vector3.new(0, 0.1, 0))
	EggModels.build(eggTypeId).Parent = frame
	ViewportFraming.fitImported(camera, frame, 1)
	return frame
end

return Components
