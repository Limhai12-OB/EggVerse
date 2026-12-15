--!strict
--[[
	WorldService — registry of tagged, Studio-authored world objects (WORLD_ARCHITECTURE §5) and
	server-side distance validation. Also handles RequestWorldInteraction (reward chest "Loot").

	Tags & attributes (authored by src/devtools/GreenValleyBuilder.luau):
	- EV_Interactable : InteractableId, InteractableType (World.luau), PuzzleId?, ZoneId
	- EV_EggSpawnPoint: SpawnId, EggTypeId, ZoneId
	- EV_Station      : StationId (e.g. "Hatchery")
	- EV_RewardChest  : ChestId, RewardId (server-only reward table, GameplayConfig.rewards)

	Positions are read once from the server's copy of the world; clients never send positions.
	Mis-tagged objects are logged as errors and ignored (fail loudly, never half-work).
]]

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ContentIndex = require(ReplicatedStorage.Shared.Content.ContentIndex)
local Contracts = require(ReplicatedStorage.Shared.Network.Contracts)

local EggSpawnState = require(script.Parent.Parent.Gameplay.EggSpawnState)
local GameplayConfig = require(script.Parent.Parent.Config.GameplayConfig)
local RewardRules = require(script.Parent.Parent.Gameplay.RewardRules)
local ServerContext = require(script.Parent.Parent.ServerContext)

type ServerContext = ServerContext.ServerContext

export type Interactable = { id: string, typeId: string, puzzleId: string?, zoneId: string?, position: Vector3 }
export type Chest = { id: string, rewardId: string, position: Vector3 }

local WorldService = {
	name = "WorldService",
	dependencies = { "NetworkService", "PlayerDataService" },
}

local interactables: { [string]: Interactable } = {}
local stations: { [string]: Vector3 } = {}
local chests: { [string]: Chest } = {}
local spawnPoints: { EggSpawnState.SpawnPoint } = {}

local function positionOf(instance: Instance): Vector3?
	if instance:IsA("BasePart") then
		return instance.Position
	elseif instance:IsA("Model") then
		return instance:GetPivot().Position
	end
	return nil
end

local function stringAttribute(instance: Instance, name: string): string?
	local value = instance:GetAttribute(name)
	return if type(value) == "string" and value ~= "" then value else nil
end

local function scan(logger: any)
	local problems = 0
	local function problem(message: string, instance: Instance)
		problems += 1
		logger:error("World tag problem", { problem = message, instance = instance:GetFullName() })
	end

	for _, instance in CollectionService:GetTagged("EV_Interactable") do
		local id = stringAttribute(instance, "InteractableId")
		local typeId = stringAttribute(instance, "InteractableType")
		local puzzleId = stringAttribute(instance, "PuzzleId")
		local position = positionOf(instance)
		if id == nil or typeId == nil or position == nil then
			problem("missing InteractableId/InteractableType or not a part/model", instance)
		elseif ContentIndex.interactables[typeId] == nil then
			problem("unknown InteractableType " .. typeId, instance)
		elseif interactables[id] ~= nil then
			problem("duplicate InteractableId " .. id, instance)
		elseif puzzleId ~= nil and ContentIndex.puzzles[puzzleId] == nil then
			problem("unknown PuzzleId " .. puzzleId, instance)
		elseif puzzleId ~= nil and ContentIndex.puzzles[puzzleId].interactableId ~= typeId then
			problem("PuzzleId does not match InteractableType", instance)
		else
			interactables[id] = {
				id = id,
				typeId = typeId,
				puzzleId = puzzleId,
				zoneId = stringAttribute(instance, "ZoneId"),
				position = position,
			}
		end
	end

	local seenSpawns: { [string]: boolean } = {}
	for _, instance in CollectionService:GetTagged("EV_EggSpawnPoint") do
		local id = stringAttribute(instance, "SpawnId")
		local eggTypeId = stringAttribute(instance, "EggTypeId")
		local position = positionOf(instance)
		if id == nil or eggTypeId == nil or position == nil then
			problem("missing SpawnId/EggTypeId", instance)
		elseif ContentIndex.eggs[eggTypeId] == nil then
			problem("unknown EggTypeId " .. eggTypeId, instance)
		elseif seenSpawns[id] then
			problem("duplicate SpawnId " .. id, instance)
		else
			seenSpawns[id] = true
			table.insert(spawnPoints, {
				id = id,
				eggTypeId = eggTypeId,
				position = { x = position.X, y = position.Y, z = position.Z },
			})
		end
	end
	table.sort(spawnPoints, function(a, b)
		return a.id < b.id
	end)

	for _, instance in CollectionService:GetTagged("EV_Station") do
		local id = stringAttribute(instance, "StationId")
		local position = positionOf(instance)
		if id == nil or position == nil then
			problem("missing StationId", instance)
		elseif stations[id] then
			problem("duplicate StationId " .. id, instance)
		else
			stations[id] = position
		end
	end

	for _, instance in CollectionService:GetTagged("EV_RewardChest") do
		local id = stringAttribute(instance, "ChestId")
		local rewardId = stringAttribute(instance, "RewardId")
		local position = positionOf(instance)
		if id == nil or rewardId == nil or position == nil then
			problem("missing ChestId/RewardId", instance)
		elseif GameplayConfig.rewards[rewardId] == nil then
			problem("unknown RewardId " .. rewardId, instance)
		elseif chests[id] ~= nil then
			problem("duplicate ChestId " .. id, instance)
		else
			chests[id] = { id = id, rewardId = rewardId, position = position }
		end
	end
	return problems
end

-- Distance from the player's character root to a world position (math.huge without a character).
function WorldService.distanceTo(_self: any, player: Player, position: Vector3): number
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root == nil or not root:IsA("BasePart") then
		return math.huge
	end
	return (root.Position - position).Magnitude
end

function WorldService.getInteractable(_self: any, id: string): Interactable?
	return interactables[id]
end

function WorldService.getStation(_self: any, stationId: string): Vector3?
	return stations[stationId]
end

function WorldService.eggSpawnPoints(_self: any): { EggSpawnState.SpawnPoint }
	return spawnPoints
end

function WorldService.init(self: any, ctx: ServerContext)
	local logger = ctx.logger:child("WorldService")
	local problems = scan(logger)
	local interactableCount = 0
	for _ in interactables do
		interactableCount += 1
	end
	logger:info("World registry built", {
		interactables = interactableCount,
		eggSpawns = #spawnPoints,
		stations = table.concat(
			(function()
				local names = {}
				for name in stations do
					table.insert(names, name)
				end
				table.sort(names)
				return names
			end)(),
			","
		),
		problems = problems,
	})
	if #spawnPoints == 0 then
		logger:warn("No egg spawn points tagged: run the GreenValleyBuilder dev tool in Studio")
	end

	local playerData = ctx.get("PlayerDataService")
	local network = ctx.get("NetworkService")
	network:handle("RequestWorldInteraction", function(player: Player, payload: any): Contracts.Response
		local chest = chests[payload.targetId]
		if chest == nil then
			return Contracts.failure("NotFound")
		end
		local limit = GameplayConfig.interactRadiusStuds + GameplayConfig.distanceSlackStuds
		if self:distanceTo(player, chest.position) > limit then
			return Contracts.failure("OutOfRange")
		end
		local reward = GameplayConfig.rewards[chest.rewardId]
		local ok, result = playerData:mutate(player, "reward:" .. reward.id, function(draft: any)
			return RewardRules.claim(draft, reward, os.time(), ContentIndex.cosmetics)
		end)
		if not ok then
			return Contracts.failure(result)
		end
		logger:info("Reward claimed", { userId = player.UserId, reward = reward.id })
		return Contracts.success(result)
	end)
end

function WorldService.start(_self: any, _ctx: ServerContext) end

return WorldService
