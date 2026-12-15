--!strict
--[[
	Stable error codes returned in network responses. Clients map codes to localized messages
	(Localization key "error.<Code>"). Never put internal details in responses.
]]

local DeepFreeze = require(script.Parent.Parent.Util.DeepFreeze)

export type ErrorCode =
	"InvalidPayload"
	| "RateLimited"
	| "Busy"
	| "NotReady"
	| "ProtocolMismatch"
	| "Unauthorized"
	| "NotFound"
	| "OutOfRange"
	| "OnCooldown"
	| "PrerequisiteNotMet"
	| "AlreadyClaimed"
	| "InsufficientFunds"
	| "InventoryFull"
	| "Conflict"
	| "NotImplemented"
	| "InternalError"

local codes: { [ErrorCode]: ErrorCode } = {
	InvalidPayload = "InvalidPayload",
	RateLimited = "RateLimited",
	Busy = "Busy",
	NotReady = "NotReady",
	ProtocolMismatch = "ProtocolMismatch",
	Unauthorized = "Unauthorized",
	NotFound = "NotFound",
	OutOfRange = "OutOfRange",
	OnCooldown = "OnCooldown",
	PrerequisiteNotMet = "PrerequisiteNotMet",
	AlreadyClaimed = "AlreadyClaimed",
	InsufficientFunds = "InsufficientFunds",
	InventoryFull = "InventoryFull",
	Conflict = "Conflict",
	NotImplemented = "NotImplemented",
	InternalError = "InternalError",
}

return DeepFreeze(codes)
