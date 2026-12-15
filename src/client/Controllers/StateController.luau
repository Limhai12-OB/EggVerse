--!strict
--[[
	StateController — holds the latest authoritative PlayerState projection (CLIENT_ARCHITECTURE §5).
	Sources: server push `PlayerState` after every change, plus a `RequestSnapshot` pull once the
	handshake is complete (covers the push racing this listener). UI reads only from here.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClientContext = require(script.Parent.Parent.ClientContext)
local Remote = require(script.Parent.Parent.Net.Remote)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)
local State = require(ReplicatedStorage.Shared.Types.State)

type ClientContext = ClientContext.ClientContext

local StateController = {
	name = "StateController",
	dependencies = { "ConnectionController" },
	changed = Signal.new() :: Signal.Signal<State.PlayerState>,
}

local current: State.PlayerState? = nil

local function looksLikeState(value: any): boolean
	return type(value) == "table"
		and type(value.coins) == "number"
		and type(value.eggs) == "table"
		and type(value.creatures) == "table"
		and type(value.equipped) == "table"
end

local function apply(value: any)
	if looksLikeState(value) then
		current = value
		StateController.changed:fire(value)
	end
end

function StateController.get(_self: any): State.PlayerState?
	return current
end

function StateController.init(_self: any, _ctx: ClientContext) end

function StateController.start(_self: any, ctx: ClientContext)
	local logger = ctx.logger:child("StateController")
	Remote.onEvent("PlayerState", apply)
	local connection = ctx.get("ConnectionController")
	local function pull()
		for attempt = 1, 10 do
			local response = Remote.request("RequestSnapshot")
			if response.ok and response.data.ready then
				apply(response.data)
				logger:info("State received", { attempt = attempt })
				return
			end
			task.wait(math.min(attempt, 3))
		end
		logger:warn("Could not get player state")
	end
	if connection:getState().status == "Ready" then
		task.spawn(pull)
	else
		connection.changed:connect(function(state: any)
			if state.status == "Ready" and current == nil then
				task.spawn(pull)
			end
		end)
	end
end

return StateController
