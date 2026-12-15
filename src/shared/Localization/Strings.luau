--!strict
--[[
	Externalized player-facing text (English source of truth; D-025 working assumption).
	Keys are stable; translations are added as sibling tables or exported to a Roblox
	LocalizationTable later (docs/06-architecture/CLIENT_ARCHITECTURE.md §6).
	Placeholders use {name} syntax.
]]

local DeepFreeze = require(script.Parent.Parent.Util.DeepFreeze)

local en: { [string]: string } = {
	["dev.readiness.connecting"] = "EggVerse {version} • {environment} • connecting…",
	["dev.readiness.ready"] = "EggVerse {version} • {environment} • server ready ✓",
	["dev.readiness.failed"] = "EggVerse {version} • {environment} • connection failed ({code})",
	["error.InvalidPayload"] = "Something went wrong. Please try again.",
	["error.RateLimited"] = "Slow down a little!",
	["error.Busy"] = "Please wait a moment.",
	["error.NotReady"] = "Still loading — please wait.",
	["error.ProtocolMismatch"] = "A new version is available. Please rejoin.",
	["error.InternalError"] = "Something went wrong. Please try again.",
}

return DeepFreeze({
	sourceLocale = "en",
	tables = { en = en },
})
