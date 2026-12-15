--!strict
--[[
	NetworkService — owns every remote instance (docs/06-architecture/SERVER_ARCHITECTURE.md §4.16).

	- Creates remotes only for contracts marked `implemented` (no unused endpoints).
	- Remotes live in a runtime-created folder; clients never create or own remotes.
	- Handlers are registered during the init phase via `handle`; each is wrapped by RemoteGuard.
	- The folder is parented to ReplicatedStorage in `start`, i.e. after every handler is registered,
	  so clients cannot reach a remote whose handler is missing.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contracts = require(ReplicatedStorage.Shared.Network.Contracts)
local RateLimiter = require(script.Parent.Parent.Security.RateLimiter)
local RemoteGuard = require(script.Parent.Parent.Security.RemoteGuard)
local ServerContext = require(script.Parent.Parent.ServerContext)

type ServerContext = ServerContext.ServerContext

local NetworkService = {
	name = "NetworkService",
	dependencies = {} :: { string },
}

local folder: Folder? = nil
local remoteFunctions: { [string]: RemoteFunction } = {}
local guards: { [string]: RemoteGuard.Guarded } = {}
local started = false
local context: ServerContext? = nil

local function describePlayer(player: any): { [string]: any }
	if typeof(player) == "Instance" and player:IsA("Player") then
		return { userId = player.UserId }
	end
	return {}
end

function NetworkService.init(_self: any, ctx: ServerContext)
	context = ctx
	local remotes = Instance.new("Folder")
	remotes.Name = ctx.config.remotesFolderName

	for name, contract in Contracts.all do
		if not contract.implemented then
			continue
		end
		if contract.kind == "ClientRequest" then
			local remote = Instance.new("RemoteFunction")
			remote.Name = name
			remote.OnServerInvoke = function(_player: Player, _payload: any)
				return Contracts.failure("NotImplemented")
			end
			remote.Parent = remotes
			remoteFunctions[name] = remote
		else
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = remotes
		end
	end
	folder = remotes

	Players.PlayerRemoving:Connect(function(player: Player)
		for _, guarded in guards do
			guarded.forget(player)
		end
	end)
end

function NetworkService.handle(_self: any, contractName: string, handler: RemoteGuard.Handler)
	assert(not started, "NetworkService.handle must be called during init")
	assert(context ~= nil, "NetworkService not initialized")
	local contract = Contracts.get(contractName)
	assert(contract ~= nil and contract.implemented, "Unknown or unimplemented contract: " .. contractName)
	local remote: RemoteFunction? = remoteFunctions[contractName]
	assert(remote ~= nil, "No RemoteFunction for contract: " .. contractName)
	assert(guards[contractName] == nil, "Handler already registered: " .. contractName)

	local rateLimiter = if contract.rateLimit
		then RateLimiter.new({
			capacity = contract.rateLimit.capacity,
			refillPerSecond = contract.rateLimit.refillPerSecond,
		})
		else nil

	local guarded = RemoteGuard.wrap(contract, handler, {
		logger = context.logger:child("Net/" .. contractName),
		rateLimiter = rateLimiter,
		isProfileReady = nil, -- wired to PlayerDataService when it exists
		describePlayer = describePlayer,
	})
	guards[contractName] = guarded
	remote.OnServerInvoke = function(player: Player, payload: any)
		return guarded.invoke(player, payload)
	end
end

function NetworkService.start(_self: any, ctx: ServerContext)
	started = true
	local remotes = folder
	assert(remotes ~= nil, "NetworkService not initialized")
	remotes.Parent = ReplicatedStorage
	ctx.logger:child("NetworkService"):info("Remotes published", { count = #remotes:GetChildren() })
end

return NetworkService
