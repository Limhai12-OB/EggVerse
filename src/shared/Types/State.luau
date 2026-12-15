--!strict
--[[
	Client-visible projections sent by the server (docs/06-architecture/NETWORK_CONTRACTS.md §7).
	These are the ONLY player-data shapes a client ever receives: no session locks, timestamps of
	other players, server tokens or internal counters beyond what the UI needs.
]]

export type CreatureView = {
	id: string,
	speciesId: string,
	level: number,
	stage: number,
	equipped: boolean,
	aura: string?,
	obtainedAt: number,
}

export type PuzzleView = { solved: boolean, rewardClaimed: boolean }

export type PlayerState = {
	ready: boolean,
	coins: number,
	eggs: { [string]: number },
	eggTotal: number,
	eggCapacity: number,
	creatures: { CreatureView },
	creatureCapacity: number,
	equipped: { string },
	cosmeticsOwned: { string },
	puzzles: { [string]: PuzzleView },
	speciesDiscovered: number,
	stats: { eggsCollected: number, eggsHatched: number, abilitiesUsed: number },
	reducedMotion: boolean,
}

export type EggSpawnView = {
	token: string,
	eggTypeId: string,
	position: { x: number, y: number, z: number },
}

export type WorldSync = { eggs: { EggSpawnView } }

return {}
