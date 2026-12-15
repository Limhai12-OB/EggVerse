--!strict
--[[
	ConnectionController — performs the readiness handshake with the server.

	The client only REQUESTS; the server decides readiness. Responses are shape-checked before use.
	Retries use exponential backoff with jitter. A protocol mismatch stops retrying (rejoin needed).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Backoff = require(ReplicatedStorage.Shared.Util.Backoff)
local ClientContext = require(script.Parent.Parent.ClientContext)
local Contracts = require(ReplicatedStorage.Shared.Network.Contracts)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)

type ClientContext = ClientContext.ClientContext

export type Status = "Connecting" | "Ready" | "Failed"
export type State = { status: Status, code: string?, server: Contracts.HandshakeData? }

local ConnectionController = {
	name = "ConnectionController",
	dependencies = {} :: { string },
	changed = Signal.new() :: Signal.Signal<State>,
}

local state: State = { status = "Connecting" }

local function setState(nextState: State)
	state = nextState
	ConnectionController.changed:fire(nextState)
end

function ConnectionController.getState(_self: any): State
	return state
end

function ConnectionController.init(_self: any, _ctx: ClientContext) end

function ConnectionController.start(_self: any, ctx: ClientContext)
	local logger = ctx.logger:child("ConnectionController")
	local handshakeConfig = ctx.config.handshake

	-- Non-production servers publish boot failures; fail fast instead of waiting for remotes that never come.
	local bootError = ReplicatedStorage:GetAttribute(ctx.config.attributes.serverBootError)
	if bootError ~= nil then
		logger:warn("Server reported a boot failure", { err = tostring(bootError) })
		setState({ status = "Failed", code = "NotReady" })
		return
	end

	local folder = ReplicatedStorage:WaitForChild(ctx.config.remotesFolderName, handshakeConfig.remotesTimeoutSeconds)
	if folder == nil then
		logger:warn("Remotes folder not found")
		setState({ status = "Failed", code = "NotReady" })
		return
	end
	local remote = folder:WaitForChild("Handshake", handshakeConfig.remotesTimeoutSeconds)
	if remote == nil or not remote:IsA("RemoteFunction") then
		setState({ status = "Failed", code = "NotReady" })
		return
	end
	local handshake = remote :: RemoteFunction

	local lastCode = "InternalError"
	for attempt = 1, handshakeConfig.maxAttempts do
		local ok, response = pcall(function()
			return handshake:InvokeServer({ protocolVersion = ctx.config.protocolVersion })
		end)
		if ok and Contracts.isResponse(response) then
			if response.ok then
				logger:info("Handshake complete", { attempt = attempt })
				setState({ status = "Ready", server = response.data })
				return
			end
			lastCode = response.code
			if lastCode == "ProtocolMismatch" then
				break
			end
		end
		task.wait(Backoff.delay(attempt, {
			baseDelaySeconds = handshakeConfig.baseDelaySeconds,
			maxDelaySeconds = handshakeConfig.maxDelaySeconds,
		}))
	end
	logger:warn("Handshake failed", { code = lastCode })
	setState({ status = "Failed", code = lastCode })
end

return ConnectionController
