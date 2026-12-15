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

local requestId = Validate.instanceId()

local function request(name: string, rateLimit: RateLimit, payload: Validate.Validator, mutating: boolean): Contract
	return {
		name = name,
		kind = "ClientRequest",
		implemented = true,
		requiresProfile = true,
		mutating = mutating,
		rateLimit = rateLimit,
		payload = payload,
	}
end

local function serverEvent(name: string): Contract
	return {
		name = name,
		kind = "ServerEvent",
		implemented = true,
		requiresProfile = false,
		mutating = false,
	}
end

--[[
	Gameplay contracts (docs/06-architecture/NETWORK_CONTRACTS.md §6). Every mutating request carries
	a client-generated `requestId` (GUID) used for replay protection (Security/ReplayCache).
	Rate limits are capacity / refill-per-second (provisional).
]]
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
	-- Pull the player's state projection (the server also pushes it after every change).
	RequestSnapshot = request("RequestSnapshot", { capacity = 5, refillPerSecond = 1 }, Validate.empty(), false),
	RequestCollectEgg = request(
		"RequestCollectEgg",
		{ capacity = 6, refillPerSecond = 2 },
		Validate.struct({
			requestId = requestId,
			spawnToken = Validate.string({ minLength = 1, maxLength = 36, pattern = "^[%w%-]+$" }),
		}),
		true
	),
	-- Vertical slice: single hatch only (count = 1); batch hatching is out of scope (VERTICAL_SLICE_PLAN §4).
	RequestHatchEgg = request(
		"RequestHatchEgg",
		{ capacity = 2, refillPerSecond = 0.5 },
		Validate.struct({
			requestId = requestId,
			eggTypeId = Validate.contentId("EGG"),
			count = Validate.integer(1, 1),
		}),
		true
	),
	RequestEquipCreature = request(
		"RequestEquipCreature",
		{ capacity = 6, refillPerSecond = 2 },
		Validate.struct({ requestId = requestId, instanceId = Validate.instanceId() }),
		true
	),
	RequestUnequipCreature = request(
		"RequestUnequipCreature",
		{ capacity = 6, refillPerSecond = 2 },
		Validate.struct({ requestId = requestId, instanceId = Validate.instanceId() }),
		true
	),
	RequestUseAbility = request(
		"RequestUseAbility",
		{ capacity = 5, refillPerSecond = 2 },
		Validate.struct({
			requestId = requestId,
			instanceId = Validate.instanceId(),
			targetId = Validate.string({ minLength = 1, maxLength = 64, pattern = "^[%w%-_]+$" }),
		}),
		true
	),
	RequestWorldInteraction = request(
		"RequestWorldInteraction",
		{ capacity = 5, refillPerSecond = 2 },
		Validate.struct({
			requestId = requestId,
			targetId = Validate.string({ minLength = 1, maxLength = 64, pattern = "^[%w%-_]+$" }),
			action = Validate.enum({ "Loot" }),
		}),
		true
	),
	-- cosmeticId = nil removes the cosmetic from the slot.
	RequestEquipCosmetic = request(
		"RequestEquipCosmetic",
		{ capacity = 6, refillPerSecond = 2 },
		Validate.struct({
			requestId = requestId,
			instanceId = Validate.instanceId(),
			cosmeticId = Validate.optional(Validate.contentId("CSM")),
			slot = Validate.enum({ "Aura" }),
		}),
		true
	),
	-- Server -> client pushes (player-scoped; never server-only fields).
	PlayerState = serverEvent("PlayerState"),
	PersonalWorldSync = serverEvent("PersonalWorldSync"),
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
