--!strict
--[[
	SignController — renders localized text on world signboards (EV_Sign parts with a SignKey).

	Prompt 04 root cause ("signboards look blank from some angles"): the world builder tagged the
	boards but no code drew any text, so every board was blank from every side. Text is drawn on
	BOTH faces (Front and Back) so a sign reads from either side of a path, unlit by scene lighting
	(LightInfluence 0) so it stays legible in shade. Board text comes from Localization (player text
	via keys, AGENTS.md); boards stream in/out and are handled with CollectionService signals.
]]

local CollectionService = game:GetService("CollectionService")

local ClientContext = require(script.Parent.Parent.ClientContext)

type ClientContext = ClientContext.ClientContext

local SignController = {
	name = "SignController",
	dependencies = {} :: { string },
}

local FONT = Font.new("rbxasset://fonts/families/FredokaOne.json")
local PIXELS_PER_STUD = 40

local function face(board: BasePart, normal: Enum.NormalId, text: string)
	local name = "EggVerseSign_" .. normal.Name
	if board:FindFirstChild(name) then
		return
	end
	local surface = Instance.new("SurfaceGui")
	surface.Name = name
	surface.Face = normal
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = PIXELS_PER_STUD
	surface.LightInfluence = 0
	surface.MaxDistance = 180
	surface.ZOffset = 0.1
	local label = Instance.new("TextLabel")
	label.Name = "Text"
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Text = text
	label.FontFace = FONT
	label.TextScaled = true
	label.TextColor3 = Color3.fromHex("#4A2E1A")
	label.TextStrokeColor3 = Color3.fromHex("#FFF4DC")
	label.TextStrokeTransparency = 0.4
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0.06, 0)
	padding.PaddingRight = UDim.new(0.06, 0)
	padding.PaddingTop = UDim.new(0.12, 0)
	padding.PaddingBottom = UDim.new(0.12, 0)
	padding.Parent = label
	label.Parent = surface
	surface.Parent = board
end

local function render(ctx: ClientContext, instance: Instance)
	local key = instance:GetAttribute("SignKey")
	if not instance:IsA("BasePart") or type(key) ~= "string" then
		return
	end
	local text = ctx.localizer:format(key)
	face(instance, Enum.NormalId.Front, text)
	face(instance, Enum.NormalId.Back, text)
end

function SignController.init(_self: any, _ctx: ClientContext) end

function SignController.start(_self: any, ctx: ClientContext)
	for _, instance in CollectionService:GetTagged("EV_Sign") do
		render(ctx, instance)
	end
	CollectionService:GetInstanceAddedSignal("EV_Sign"):Connect(function(instance: Instance)
		render(ctx, instance)
	end)
end

return SignController
