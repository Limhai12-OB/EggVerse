--!strict
--[[
	EggService — personal egg spawns, collection and hatching (SERVER_ARCHITECTURE §4.2 #12, §5).

	Collect: token must belong to THIS player's active spawn set (Gameplay/EggSpawnState) -> server
	distance check against the server-known spawn position -> one mutation (egg + Coins + stats) ->
	token consumed -> new personal sync pushed. Other players' tokens are simply unknown (NotFound).

	Hatch: at the Hatchery (server distance check) -> one mutation that consumes the egg, rolls the
	species server-side and creates the creature (Gameplay/HatchRules). Randomness is a server
	`Random`; the client only animates the returned result.
]]

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ContentIndex = require(ReplicatedStorage.Shared.Content.ContentIndex)
local Contracts = require(ReplicatedStorage.Shared.Network.Contracts)
local State = require(ReplicatedStorage.Shared.Types.State)

local EggRules = require(script.Parent.Parent.Gameplay.EggRules)
local EggSpawnState = require(script.Parent.Parent.Gameplay.EggSpawnState)
local GameplayConfig = require(script.Parent.Parent.Config.GameplayConfig)
local HatchRules = require(script.Parent.Parent.Gameplay.HatchRules)
local ServerContext = require(script.Parent.Parent.ServerContext)

type ServerContext = ServerContext.ServerContext

local EggService = {
	name = "EggService",
	dependencies = { "NetworkService", "PlayerDataService", "WorldService" },
}

local spawnState: EggSpawnState.EggSpawnState? = nil
local network: any = nil

local function newGuid(): string
	return HttpService:GenerateGUID(false)
end

local function pushWorld(player: Player, active: { EggSpawnState.ActiveSpawn })
	local eggs: { State.EggSpawnView } = {}
	for _, spawn in active do
		table.insert(eggs, { token = spawn.token, eggTypeId = spawn.eggTypeId, position = spawn.position })
	end
	local sync: State.WorldSync = { eggs = eggs }
	network:push(player, "PersonalWorldSync", sync)
end

function EggService.init(_self: any, ctx: ServerContext)
	local logger = ctx.logger:child("EggService")
	network = ctx.get("NetworkService")
	local world = ctx.get("WorldService")
	local playerData = ctx.get("PlayerDataService")
	local eggConfig = GameplayConfig.eggs
	local state = EggSpawnState.new(world:eggSpawnPoints(), eggConfig.respawnSeconds, newGuid)
	spawnState = state
	local rng = Random.new()

	network:handle("RequestCollectEgg", function(player: Player, payload: any): Contracts.Response
		local point = state:lookup(player, payload.spawnToken)
		if point == nil then
			return Contracts.failure("NotFound")
		end
		local position = Vector3.new(point.position.x, point.position.y, point.position.z)
		if world:distanceTo(player, position) > eggConfig.collectRadiusStuds + GameplayConfig.distanceSlackStuds then
			return Contracts.failure("OutOfRange")
		end
		local ok, result = playerData:mutate(player, "eggCollected", function(draft: any)
			return EggRules.collect(draft, point.eggTypeId, eggConfig.collectCoins, ContentIndex.eggs)
		end)
		if not ok then
			return Contracts.failure(result)
		end
		state:claim(player, payload.spawnToken, os.time())
		local active = state:active(player, os.time())
		pushWorld(player, active)
		logger:debug("Egg collected", { userId = player.UserId, spawn = point.id })
		return Contracts.success(result)
	end)

	network:handle("RequestHatchEgg", function(player: Player, payload: any): Contracts.Response
		local egg = ContentIndex.eggs[payload.eggTypeId]
		if egg == nil then
			return Contracts.failure("NotFound")
		end
		local hatchery = world:getStation("Hatchery")
		if hatchery == nil then
			return Contracts.failure("PrerequisiteNotMet")
		end
		if world:distanceTo(player, hatchery) > eggConfig.hatchRadiusStuds + GameplayConfig.distanceSlackStuds then
			return Contracts.failure("OutOfRange")
		end
		local rollTable = HatchRules.rollTableFor(egg, ContentIndex.eggOverrides[egg.id])
		local ok, result = playerData:mutate(player, "hatch:" .. egg.id, function(draft: any)
			return HatchRules.hatch(draft, {
				eggTypeId = egg.id,
				rollTable = rollTable,
				nextInteger = function(min: number, max: number): number
					return rng:NextInteger(min, max)
				end,
				newId = newGuid,
				now = os.time(),
				speciesById = ContentIndex.species,
				newSpeciesWeight = ContentIndex.newSpeciesWeight,
				knownSpeciesWeight = ContentIndex.knownSpeciesWeight,
			})
		end)
		if not ok then
			return Contracts.failure(result)
		end
		logger:info("Egg hatched", { userId = player.UserId, species = result.speciesId, isNew = result.isNew })
		return Contracts.success({ results = { result } })
	end)

	playerData.loaded:connect(function(player: Player)
		local active = state:active(player, os.time())
		pushWorld(player, active)
	end)
end

function EggService.start(_self: any, _ctx: ServerContext)
	local state = spawnState :: EggSpawnState.EggSpawnState
	Players.PlayerRemoving:Connect(function(player: Player)
		state:forget(player)
	end)
	-- Respawn loop: personal tokens reappear after the respawn delay.
	while true do
		task.wait(1)
		local now = os.time()
		for _, player in Players:GetPlayers() do
			if state:hasPlayer(player) then
				local respawnAt = state:nextRespawnAt(player)
				if respawnAt ~= nil and now >= respawnAt then
					local active, changed = state:active(player, now)
					if changed then
						pushWorld(player, active)
					end
				end
			end
		end
	end
end

return EggService
