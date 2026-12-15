--!strict
--[[
	InputController — gameplay actions through the Input Action System (InputContext / InputAction /
	InputBinding), one handler for keyboard, gamepad and touch (Roblox best practice; replaces
	ContextActionService).

	Actions (InputContext "EggVerseGameplay"):
	- UseAbility      : Q · ButtonX · on-screen ability button
	- ToggleCreatures : C · ButtonY · on-screen Creatures button
	World interactions (pick up egg, Hatchery, chest) use ProximityPrompts, which are already
	cross-platform (E / ButtonX hold / tap).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ClientContext = require(script.Parent.Parent.ClientContext)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)

type ClientContext = ClientContext.ClientContext

export type ActionName = "UseAbility" | "ToggleCreatures"

local InputController = {
	name = "InputController",
	dependencies = {} :: { string },
	pressed = Signal.new() :: Signal.Signal<ActionName>,
}

local BINDINGS: { [ActionName]: { keyboard: Enum.KeyCode, gamepad: Enum.KeyCode } } = {
	UseAbility = { keyboard = Enum.KeyCode.Q, gamepad = Enum.KeyCode.ButtonX },
	ToggleCreatures = { keyboard = Enum.KeyCode.C, gamepad = Enum.KeyCode.ButtonY },
}

local actions: { [string]: InputAction } = {}

local function addBinding(action: InputAction, name: string, keyCode: Enum.KeyCode?, button: GuiButton?)
	local binding = Instance.new("InputBinding")
	binding.Name = name
	if keyCode then
		binding.KeyCode = keyCode
	end
	if button then
		binding.UIButton = button
	end
	binding.Parent = action
end

-- Links an on-screen button to an action (touch + mouse). Falls back to Activated if the Input
-- Action System is unavailable.
function InputController.bindButton(_self: any, actionName: ActionName, button: GuiButton)
	local action = actions[actionName]
	if action then
		addBinding(action, "UIButton_" .. button.Name, nil, button)
	else
		button.Activated:Connect(function()
			InputController.pressed:fire(actionName)
		end)
	end
end

-- Short label for the preferred binding (e.g. "Q", "ButtonX"), for hints on buttons.
function InputController.hint(_self: any, actionName: ActionName): string
	local spec = BINDINGS[actionName]
	local preferred = UserInputService.PreferredInput
	if preferred == Enum.PreferredInput.Gamepad then
		return UserInputService:GetStringForKeyCode(spec.gamepad)
	elseif preferred == Enum.PreferredInput.KeyboardAndMouse then
		return UserInputService:GetStringForKeyCode(spec.keyboard)
	end
	return ""
end

function InputController.init(_self: any, ctx: ClientContext)
	local ok, err = pcall(function()
		local context = Instance.new("InputContext")
		context.Name = "EggVerseGameplay"
		for name, spec in BINDINGS do
			local action = Instance.new("InputAction")
			action.Name = name
			action.Type = Enum.InputActionType.Bool
			addBinding(action, "Keyboard", spec.keyboard, nil)
			addBinding(action, "Gamepad", spec.gamepad, nil)
			action.Parent = context
			action.Pressed:Connect(function()
				InputController.pressed:fire(name :: ActionName)
			end)
			actions[name] = action
		end
		context.Parent = ReplicatedStorage
	end)
	if not ok then
		ctx.logger:child("InputController"):warn("Input Action System unavailable; using button fallback", {
			err = tostring(err),
		})
		table.clear(actions)
	end
end

function InputController.start(_self: any, _ctx: ClientContext) end

return InputController
