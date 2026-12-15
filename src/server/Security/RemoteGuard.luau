--!strict
--[[
	Wraps a server request handler with the mandatory security pipeline
	(docs/06-architecture/SECURITY_ARCHITECTURE.md §4):

		1. Contract must be implemented and be a ClientRequest.
		2. Rate limit per player.
		3. Profile readiness (if the contract requires a loaded profile).
		4. Strict payload validation (schema from the shared contract).
		5. Per-player serialization of mutating requests (rejects concurrent mutations with "Busy").
		6. Handler runs inside pcall; errors become "InternalError" (details logged, never returned).
		7. Handler output must be a well-formed Response.

	Pure: engine objects are only used as opaque keys, so it is unit-testable with fake players.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contracts = require(ReplicatedStorage.Shared.Network.Contracts)
local Logger = require(ReplicatedStorage.Shared.Util.Logger)
local RateLimiter = require(script.Parent.RateLimiter)

type Contract = Contracts.Contract
type Response = Contracts.Response

export type Handler = (player: any, payload: any) -> Response

export type Dependencies = {
	logger: Logger.Logger,
	rateLimiter: RateLimiter.RateLimiter?,
	isProfileReady: ((player: any) -> boolean)?,
	describePlayer: ((player: any) -> { [string]: any })?,
}

export type Guarded = {
	invoke: (player: any, payload: any) -> Response,
	forget: (player: any) -> (),
}

local RemoteGuard = {}

function RemoteGuard.wrap(contract: Contract, handler: Handler, deps: Dependencies): Guarded
	assert(contract.implemented, "RemoteGuard: contract not implemented: " .. contract.name)
	assert(contract.kind == "ClientRequest", "RemoteGuard: only ClientRequest contracts can be guarded")

	local inFlight: { [any]: boolean } = {}
	local logger = deps.logger
	local describe: (player: any) -> { [string]: any } = deps.describePlayer
		or function(_player: any): { [string]: any }
			return {}
		end

	local function reject(player: any, code: any, reason: string?): Response
		local fields = describe(player)
		fields.contract = contract.name
		fields.code = code
		fields.reason = reason
		logger:debug("Request rejected", fields)
		return Contracts.failure(code)
	end

	local function invoke(player: any, payload: any): Response
		if deps.rateLimiter and not deps.rateLimiter:tryConsume(player) then
			return reject(player, "RateLimited")
		end
		if contract.requiresProfile then
			local isReady = deps.isProfileReady
			if isReady == nil or not isReady(player) then
				return reject(player, "NotReady")
			end
		end
		local validator = contract.payload
		if validator then
			local ok, message = validator(payload)
			if not ok then
				return reject(player, "InvalidPayload", message)
			end
		elseif payload ~= nil then
			return reject(player, "InvalidPayload", "contract accepts no payload")
		end
		if contract.mutating then
			if inFlight[player] then
				return reject(player, "Busy")
			end
			inFlight[player] = true
		end

		local ok, result = pcall(handler, player, payload)

		if contract.mutating then
			inFlight[player] = nil
		end
		if not ok then
			local fields = describe(player)
			fields.contract = contract.name
			fields.err = tostring(result)
			logger:error("Handler error", fields)
			return Contracts.failure("InternalError")
		end
		if not Contracts.isResponse(result) then
			local fields = describe(player)
			fields.contract = contract.name
			logger:error("Handler returned malformed response", fields)
			return Contracts.failure("InternalError")
		end
		return result
	end

	local function forget(player: any)
		inFlight[player] = nil
		if deps.rateLimiter then
			deps.rateLimiter:forget(player)
		end
	end

	return { invoke = invoke, forget = forget }
end

return RemoteGuard
