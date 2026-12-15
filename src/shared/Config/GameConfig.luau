--!strict
--[[
	PUBLIC project configuration (replicated to every client).
	Never put secrets, reward tables, drop-rate internals beyond publicly disclosed odds,
	or anti-cheat thresholds here. Server-only configuration lives under ServerScriptService.
]]

local DeepFreeze = require(script.Parent.Parent.Util.DeepFreeze)

export type GameConfig = {
	gameName: string,
	foundationVersion: string,
	protocolVersion: number,
	maxPlayersPerServer: number,
	-- PlaceIds of the production experience. Any live place not listed is treated as Development.
	productionPlaceIds: { number },
	handshake: {
		maxAttempts: number,
		baseDelaySeconds: number,
		maxDelaySeconds: number,
		remotesTimeoutSeconds: number,
	},
	logging: {
		minLevelStudio: "debug" | "info" | "warn" | "error",
		minLevelLive: "debug" | "info" | "warn" | "error",
	},
	attributes: {
		serverReady: string,
		serverEnvironment: string,
		serverBootError: string,
	},
	remotesFolderName: string,
}

local config: GameConfig = {
	gameName = "EggVerse",
	foundationVersion = "0.5.0-dev",
	protocolVersion = 1,
	maxPlayersPerServer = 12,
	productionPlaceIds = {},
	handshake = {
		maxAttempts = 6,
		baseDelaySeconds = 0.5,
		maxDelaySeconds = 4,
		remotesTimeoutSeconds = 30,
	},
	logging = {
		minLevelStudio = "debug",
		minLevelLive = "info",
	},
	attributes = {
		serverReady = "EggVerseServerReady",
		serverEnvironment = "EggVerseEnvironment",
		serverBootError = "EggVerseBootError",
	},
	remotesFolderName = "EggVerseRemotes",
}

return DeepFreeze(config)
