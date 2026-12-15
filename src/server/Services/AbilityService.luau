--!strict
--[[
	AbilityService — validates and applies creature ability verbs to tagged interactables
	(ABILITY_FRAMEWORK §4). Server-authoritative: ownership, equipped state, verb/rank, personal
	puzzle state, cooldown (server clock) and range are all checked here. Cooldowns are session-only.

	Successful use on a puzzle target records the personal solve in the profile (persistent puzzle
	step) and returns the new state; the client then plays the effect and opens its local copy of
	the obstacle. Rewards are claimed separately (WorldService) and depend on this server state.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ContentIndex = require(ReplicatedStorage.Shared.Content.ContentIndex)
local Contracts = require(ReplicatedStorage.Shared.Network.Contracts)

local AbilityRules = require(script.Parent.Parent.Gameplay.AbilityRules)
local CreatureRules = require(script.Parent.Parent.Gameplay.CreatureRules)
local GameplayConfig = require(script.Parent.Parent.Config.GameplayConfig)
local ServerContext = require(script.Parent.Parent.ServerContext)

type ServerContext = ServerContext.ServerContext

local AbilityService = {
	name = "AbilityService",
	dependencies = { "NetworkService", "PlayerDataService", "WorldService" },
}

-- cooldowns[player][instanceId] = server time when the ability is usable again
local cooldowns: { [Player]: { [string]: number } } = {}

function AbilityService.init(_self: any, ctx: ServerContext)
	local logger = ctx.logger:child("AbilityService")
	local network = ctx.get("NetworkService")
	local playerData = ctx.get("PlayerDataService")
	local world = ctx.get("WorldService")

	network:handle("RequestUseAbility", function(player: Player, payload: any): Contracts.Response
		local data = playerData:getData(player)
		if data == nil then
			return Contracts.failure("NotReady")
		end
		local creature = data.creatures[payload.instanceId]
		local species = if creature then ContentIndex.species[creature.speciesId] else nil
		local ability = if species then ContentIndex.abilities[species.abilityId] else nil
		local target = world:getInteractable(payload.targetId)
		local interactable = if target then ContentIndex.interactables[target.typeId] else nil
		local puzzleId = if target then target.puzzleId else nil
		local now = workspace:GetServerTimeNow()
		local playerCooldowns = cooldowns[player] or {}

		local valid, verbOrCode = AbilityRules.validate({
			creature = creature,
			equipped = creature ~= nil and CreatureRules.isEquipped(data, payload.instanceId),
			species = species,
			ability = ability,
			interactable = interactable,
			puzzleId = puzzleId,
			solved = puzzleId ~= nil and data.puzzles[puzzleId] ~= nil,
			distance = if target then world:distanceTo(player, target.position) else math.huge,
			slack = GameplayConfig.distanceSlackStuds,
			now = now,
			cooldownEndsAt = playerCooldowns[payload.instanceId],
		})
		if not valid then
			return Contracts.failure(verbOrCode)
		end
		if puzzleId == nil then
			-- Slice targets are all puzzle steps; non-puzzle interactables have no server state yet.
			return Contracts.failure("PrerequisiteNotMet")
		end

		local ok, result = playerData:mutate(player, "ability:" .. puzzleId, function(draft: any)
			return AbilityRules.applySolve(draft, puzzleId, payload.instanceId, os.time())
		end)
		if not ok then
			return Contracts.failure(result)
		end
		local cooldownEndsAt = now + AbilityRules.cooldownSeconds(ability, species)
		playerCooldowns[payload.instanceId] = cooldownEndsAt
		cooldowns[player] = playerCooldowns
		logger:info("Ability applied", { userId = player.UserId, verb = verbOrCode, puzzle = puzzleId })
		return Contracts.success({
			targetId = payload.targetId,
			newState = result,
			verb = verbOrCode,
			cooldownEndsAt = cooldownEndsAt,
		})
	end)
end

function AbilityService.start(_self: any, _ctx: ServerContext)
	Players.PlayerRemoving:Connect(function(player: Player)
		cooldowns[player] = nil
	end)
end

return AbilityService
