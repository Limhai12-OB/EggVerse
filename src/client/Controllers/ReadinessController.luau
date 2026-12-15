--!strict
-- Shows the development readiness badge in non-production environments.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClientContext = require(script.Parent.Parent.ClientContext)
local DevReadinessIndicator = require(script.Parent.Parent.UI.DevReadinessIndicator)
local Environment = require(ReplicatedStorage.Shared.Config.Environment)

type ClientContext = ClientContext.ClientContext

local ReadinessController = {
	name = "ReadinessController",
	dependencies = { "ConnectionController" },
}

function ReadinessController.init(_self: any, _ctx: ClientContext) end

function ReadinessController.start(_self: any, ctx: ClientContext)
	if not Environment.showsDeveloperUi(ctx.environment) then
		return
	end
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local indicator = DevReadinessIndicator.create(playerGui)
	local connection = ctx.get("ConnectionController")

	local params = { version = ctx.config.foundationVersion, environment = ctx.environment }
	local function render(state: any)
		if state.status == "Ready" then
			indicator.setText(ctx.localizer:format("dev.readiness.ready", params), "good")
		elseif state.status == "Failed" then
			local failed = table.clone(params)
			failed.code = state.code or "?"
			indicator.setText(ctx.localizer:format("dev.readiness.failed", failed), "bad")
		else
			indicator.setText(ctx.localizer:format("dev.readiness.connecting", params), "neutral")
		end
	end

	render(connection:getState())
	connection.changed:connect(render)
end

return ReadinessController
