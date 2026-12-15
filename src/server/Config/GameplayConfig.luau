--!strict
--[[
	SERVER-ONLY gameplay tuning for the vertical slice (M0.5). Never replicated to clients.
	Values are provisional and sourced from the design docs:
	- Egg collect reward 5 Coins, 90 s personal respawn (GAME_ECONOMY §3.2, EGG_SYSTEM §6).
	- Capacities from DATA_MODEL §4 (eggs 50, creatures 100); slice equips one creature (D-036).
	- Autosave 90 s, stale lock 900 s (DATA_PERSISTENCE §7–8, OQ-028).
	- Slice reward for P-01 (100 Coins + Leaf Swirl aura) is a slice-only override (D-037).
]]

local DeepFreeze = require(game:GetService("ReplicatedStorage").Shared.Util.DeepFreeze)

export type RewardDefinition = {
	id: string,
	requiresPuzzleId: string,
	coins: number,
	cosmeticId: string?,
}

export type GameplayConfig = {
	persistence: {
		dataStoreName: string,
		keyPrefix: string,
		staleLockSeconds: number,
		autosaveIntervalSeconds: number,
		heartbeatIntervalSeconds: number,
		loadAttempts: number,
		releaseSaveAttempts: number,
		shutdownTimeoutSeconds: number,
		minBudgetForBackgroundWrites: number,
		backoff: { baseDelaySeconds: number, maxDelaySeconds: number },
	},
	maxEquipped: number,
	eggs: {
		collectCoins: number,
		respawnSeconds: number,
		collectRadiusStuds: number,
		hatchRadiusStuds: number,
	},
	distanceSlackStuds: number,
	interactRadiusStuds: number,
	rewards: { [string]: RewardDefinition },
	replayCacheSize: number,
}

local config: GameplayConfig = {
	persistence = {
		dataStoreName = "PlayerProfiles",
		keyPrefix = "player_", -- key = "player_<UserId>" (fixed prefix + numeric id, RTBF-compatible)
		staleLockSeconds = 900,
		autosaveIntervalSeconds = 90,
		heartbeatIntervalSeconds = 300,
		loadAttempts = 5,
		releaseSaveAttempts = 3,
		shutdownTimeoutSeconds = 25,
		minBudgetForBackgroundWrites = 10,
		backoff = { baseDelaySeconds = 1, maxDelaySeconds = 16 },
	},
	maxEquipped = 1,
	eggs = {
		collectCoins = 5,
		respawnSeconds = 90,
		collectRadiusStuds = 10,
		hatchRadiusStuds = 14,
	},
	-- Latency allowance added to every server-side distance check.
	distanceSlackStuds = 8,
	interactRadiusStuds = 10,
	rewards = {
		["RWD-P01"] = { id = "RWD-P01", requiresPuzzleId = "P-01", coins = 100, cosmeticId = "CSM-011" },
	},
	replayCacheSize = 32,
}

return DeepFreeze(config)
