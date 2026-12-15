--!strict
--[[
	CreatureService — equip/unequip (NETWORK_CONTRACTS §6.4) and follower replication.

	Followers are rendered by every client (client/Controllers/FollowerController) from two Player
	attributes the server owns: EV_FollowerSpecies and EV_FollowerAura. No per-frame server
	replication and no server-side physics. Ownership stays server-side.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contracts = require(ReplicatedStorage.Shared.Network.Contracts)

local CreatureRules = require(script.Parent.Parent.Gameplay.CreatureRules)
local GameplayConfig = require(script.Parent.Parent.Config.GameplayConfig)
local ServerContext = require(script.Parent.Parent.ServerContext)

type ServerContext = ServerContext.ServerContext

local CreatureService = {
	name = "CreatureService",
	dependencies = { "NetworkService", "PlayerDataService" },
}

CreatureService.ATTRIBUTE_SPECIES = "EV_FollowerSpecies"
CreatureService.ATTRIBUTE_AURA = "EV_FollowerAura"

local function syncFollower(player: Player, data: any?)
	local creature = if data then CreatureRules.firstEquipped(data) else nil
	player:SetAttribute(CreatureService.ATTRIBUTE_SPECIES, if creature then creature.speciesId else nil)
	player:SetAttribute(CreatureService.ATTRIBUTE_AURA, if creature then creature.cosmetics.aura else nil)
end

function CreatureService.init(_self: any, ctx: ServerContext)
	local logger = ctx.logger:child("CreatureService")
	local network = ctx.get("NetworkService")
	local playerData = ctx.get("PlayerDataService")

	network:handle("RequestEquipCreature", function(player: Player, payload: any): Contracts.Response
		local ok, result = playerData:mutate(player, "equipCreature", function(draft: any)
			return CreatureRules.equip(draft, payload.instanceId, GameplayConfig.maxEquipped)
		end)
		if not ok then
			return Contracts.failure(result)
		end
		logger:debug("Creature equipped", { userId = player.UserId })
		return Contracts.success({ equipped = result })
	end)

	network:handle("RequestUnequipCreature", function(player: Player, payload: any): Contracts.Response
		local ok, result = playerData:mutate(player, "unequipCreature", function(draft: any)
			return CreatureRules.unequip(draft, payload.instanceId)
		end)
		if not ok then
			return Contracts.failure(result)
		end
		return Contracts.success({ equipped = result })
	end)

	playerData.loaded:connect(function(player: Player)
		syncFollower(player, playerData:getData(player))
	end)
	playerData.changed:connect(function(player: Player, _reason: string)
		syncFollower(player, playerData:getData(player))
	end)
end

function CreatureService.start(_self: any, _ctx: ServerContext) end

return CreatureService
