--!strict
--[[
	ReadinessService — answers the client readiness handshake and publishes server readiness
	attributes. Foundation-only service; later "ready" will also require PlayerDataService to have
	loaded the requesting player's profile.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contracts = require(ReplicatedStorage.Shared.Network.Contracts)
local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local ServerContext = require(script.Parent.Parent.ServerContext)

type ServerContext = ServerContext.ServerContext

local ReadinessService = {
	name = "ReadinessService",
	dependencies = { "NetworkService" },
}

local ready = false

-- Pure handler factory (unit-tested in tests/specs/Network.spec.luau).
function ReadinessService.createHandshakeHandler(
	config: GameConfig.GameConfig,
	environment: string,
	isReady: () -> boolean
): (
	player: any,
	payload: Contracts.HandshakePayload
) -> Contracts.Response
	return function(_player: any, payload: Contracts.HandshakePayload): Contracts.Response
		if payload.protocolVersion ~= config.protocolVersion then
			return Contracts.failure("ProtocolMismatch")
		end
		if not isReady() then
			return Contracts.failure("NotReady")
		end
		local data: Contracts.HandshakeData = {
			ready = true,
			protocolVersion = config.protocolVersion,
			serverVersion = config.foundationVersion,
			environment = environment,
		}
		return Contracts.success(data)
	end
end

function ReadinessService.init(_self: any, ctx: ServerContext)
	local network = ctx.get("NetworkService")
	network:handle(
		"Handshake",
		ReadinessService.createHandshakeHandler(ctx.config, ctx.environment, function()
			return ready
		end)
	)
end

function ReadinessService.start(_self: any, _ctx: ServerContext) end

-- Called by the bootstrap only after BootGate confirms every service initialized and started.
function ReadinessService.markReady(_self: any, ctx: ServerContext)
	ready = true
	ReplicatedStorage:SetAttribute(ctx.config.attributes.serverEnvironment, ctx.environment)
	ReplicatedStorage:SetAttribute(ctx.config.attributes.serverReady, true)
	ctx.logger:child("ReadinessService"):info("Server ready", { environment = ctx.environment })
end

return ReadinessService
