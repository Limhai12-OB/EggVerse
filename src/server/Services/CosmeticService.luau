--!strict
--[[
	CosmeticService — equips/removes owned cosmetics on owned creatures (NETWORK_CONTRACTS §6.6).
	Ownership is unlocked only by server rewards (WorldService / RewardRules). No Robux purchases.
	Visual only (D-010): followers read the aura from the EV_FollowerAura attribute.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ContentIndex = require(ReplicatedStorage.Shared.Content.ContentIndex)
local Contracts = require(ReplicatedStorage.Shared.Network.Contracts)

local CosmeticRules = require(script.Parent.Parent.Gameplay.CosmeticRules)
local ServerContext = require(script.Parent.Parent.ServerContext)

type ServerContext = ServerContext.ServerContext

local CosmeticService = {
	name = "CosmeticService",
	dependencies = { "NetworkService", "PlayerDataService" },
}

function CosmeticService.init(_self: any, ctx: ServerContext)
	local network = ctx.get("NetworkService")
	local playerData = ctx.get("PlayerDataService")

	network:handle("RequestEquipCosmetic", function(player: Player, payload: any): Contracts.Response
		local ok, result = playerData:mutate(player, "equipCosmetic", function(draft: any)
			return CosmeticRules.equip(
				draft,
				payload.instanceId,
				payload.slot,
				payload.cosmeticId,
				ContentIndex.cosmetics
			)
		end)
		if not ok then
			return Contracts.failure(result)
		end
		return Contracts.success(result)
	end)
end

function CosmeticService.start(_self: any, _ctx: ServerContext) end

return CosmeticService
