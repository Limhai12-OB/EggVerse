--!strict
--[[
	Network contract registry.

	Only contracts with `implemented = true` get a remote instance created by the server.
	Future gameplay contracts are specified in docs/06-architecture/NETWORK_CONTRACTS.md and are
	added here only when their server handler is implemented (no unused remote endpoints).

	Conventions:
	- "ClientRequest": client -> server RemoteFunction; the server returns a Response.
	- "ServerEvent"  : server -> client RemoteEvent (fire-and-forget push).
	- The server NEVER uses RemoteFunction:InvokeClient.
]]

local DeepFreeze = require(script.Parent.Parent.Util.DeepFreeze)
local ErrorCodes = require(script.Parent.ErrorCodes)
local Validate = require(script.Parent.Validate)

export type Kind = "ClientRequest" | "ServerEvent"

export type RateLimit = {
	capacity: number,
	refillPerSecond: number,
}

export type Contract = {
	name: string,
	kind: Kind,
	implemented: boolean,
	-- Requires a loaded player profile before the handler may run.
	requiresProfile: boolean,
	-- Mutating requests are serialized per player (one in flight at a time).
	mutating: boolean,
	rateLimit: RateLimit?,
	payload: Validate.Validator?,
}

export type SuccessResponse = { ok: true, data: any }
export type ErrorResponse = { ok: false, code: ErrorCodes.ErrorCode }
export type Response = SuccessResponse | ErrorResponse

export type HandshakePayload = { protocolVersion: number }
export type HandshakeData = {
	ready: boolean,
	protocolVersion: number,
	serverVersion: string,
	environment: string,
}

local contracts: { [string]: Contract } = {
	Handshake = {
		name = "Handshake",
		kind = "ClientRequest",
		implemented = true,
		requiresProfile = false,
		mutating = false,
		rateLimit = { capacity = 5, refillPerSecond = 0.5 },
		payload = Validate.struct({
			protocolVersion = Validate.integer(1, 1000),
		}),
	},
}

local Contracts = {}

Contracts.all = DeepFreeze(contracts)

function Contracts.get(name: string): Contract?
	return Contracts.all[name]
end

function Contracts.success(data: any): Response
	return { ok = true, data = data }
end

function Contracts.failure(code: ErrorCodes.ErrorCode): Response
	return { ok = false, code = code }
end

-- Clients use this to sanity-check server responses before trusting their shape.
function Contracts.isResponse(value: any): boolean
	if type(value) ~= "table" then
		return false
	end
	if value.ok == true then
		return true
	end
	return value.ok == false and type(value.code) == "string" and (ErrorCodes :: any)[value.code] ~= nil
end

return table.freeze(Contracts)
