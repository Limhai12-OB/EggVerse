--!strict
--[[
	Server bootstrap (docs/06-architecture/SERVER_ARCHITECTURE.md §3).

	1. Resolve environment + persistence plan.
	2. Build the server context (logger, config, service lookup).
	3. Run the deterministic lifecycle (init all -> start all).
	4. On boot failure: mark the server not-ready and never accept gameplay requests.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local ContentValidator = require(ReplicatedStorage.Shared.Content.ContentValidator)
local Environment = require(ReplicatedStorage.Shared.Config.Environment)
local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local Lifecycle = require(ReplicatedStorage.Shared.Util.Lifecycle)
local Logger = require(ReplicatedStorage.Shared.Util.Logger)

local environment: Environment.Name = Environment.resolve({
	isStudio = RunService:IsStudio(),
	placeId = game.PlaceId,
}, GameConfig.productionPlaceIds)

-- Owner opt-in for real DataStores in Studio: a boolean attribute set manually on ServerStorage.
local studioOptIn = ServerStorage:GetAttribute("EggVerseStudioDataStoreOptIn") == true
local persistencePlan = Environment.persistencePlan(environment, studioOptIn)

local logger = Logger.new("Server", {
	minLevel = if environment == "Production"
		then GameConfig.logging.minLevelLive
		else GameConfig.logging.minLevelStudio,
})

logger:info("Booting", {
	version = GameConfig.foundationVersion,
	environment = environment,
	persistence = persistencePlan.mode,
	scope = persistencePlan.scope,
})
logger:warn("Foundation build: player data is not loaded or saved yet (PlayerDataService pending)")

if environment ~= "Production" then
	local contentErrors = ContentValidator.validate({
		creatures = require(ReplicatedStorage.Shared.Content.Creatures),
		abilities = require(ReplicatedStorage.Shared.Content.Abilities),
		eggs = require(ReplicatedStorage.Shared.Content.Eggs),
		world = require(ReplicatedStorage.Shared.Content.World),
		quests = require(ReplicatedStorage.Shared.Content.Quests),
	} :: any)
	for _, message in contentErrors do
		logger:error("Content validation", { problem = message })
	end
end

local services: { any } = {
	require(script.Parent.Services.NetworkService),
	require(script.Parent.Services.ReadinessService),
}

local registry: { [string]: any } = {}
for _, service in services do
	registry[service.name] = service
end

local context = {
	logger = logger,
	config = GameConfig,
	environment = environment,
	persistencePlan = persistencePlan,
	get = function(name: string): any
		local service = registry[name]
		assert(service ~= nil, "Unknown service: " .. name)
		return service
	end,
}

ReplicatedStorage:SetAttribute(GameConfig.attributes.serverReady, false)

local ok, err = pcall(Lifecycle.run, services :: any, context, { logger = logger:child("Lifecycle") })
if not ok then
	logger:error("Boot failed", { err = tostring(err) })
	if Environment.showsDeveloperUi(environment) then
		ReplicatedStorage:SetAttribute(GameConfig.attributes.serverBootError, tostring(err))
	end
end
