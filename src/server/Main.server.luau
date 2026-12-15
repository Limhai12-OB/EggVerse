--!strict
--[[
	Server bootstrap (docs/06-architecture/SERVER_ARCHITECTURE.md §3).

	1. Resolve environment + persistence plan.
	2. Build the server context (logger, config, service lookup).
	3. Content gate: invalid critical content aborts the boot in every environment (BootGate).
	4. Run the deterministic lifecycle (init all -> start all).
	5. Mark ready only if the lifecycle fully succeeded. On any boot failure the server stays
	   not-ready: remotes are never exposed (content failure) or the handshake answers NotReady.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local ContentValidator = require(ReplicatedStorage.Shared.Content.ContentValidator)
local Environment = require(ReplicatedStorage.Shared.Config.Environment)
local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local Lifecycle = require(ReplicatedStorage.Shared.Util.Lifecycle)
local Logger = require(ReplicatedStorage.Shared.Util.Logger)

local BootGate = require(script.Parent.BootGate)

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

ReplicatedStorage:SetAttribute(GameConfig.attributes.serverReady, false)

local function failBoot(message: string)
	logger:error("Boot failed", { err = message })
	if Environment.showsDeveloperUi(environment) then
		ReplicatedStorage:SetAttribute(GameConfig.attributes.serverBootError, message)
	end
end

-- Content gate (all environments). Requiring the content modules is inside the pcall, so a module
-- that fails to load is treated as invalid content too.
local contentVerdict = BootGate.checkContent(function(): { string }
	return ContentValidator.validate({
		creatures = require(ReplicatedStorage.Shared.Content.Creatures),
		abilities = require(ReplicatedStorage.Shared.Content.Abilities),
		eggs = require(ReplicatedStorage.Shared.Content.Eggs),
		world = require(ReplicatedStorage.Shared.Content.World),
		quests = require(ReplicatedStorage.Shared.Content.Quests),
	} :: any)
end, nil)
if not contentVerdict.ok then
	for _, problem in contentVerdict.problems do
		logger:error("Content validation", { problem = problem })
	end
	failBoot(BootGate.summarize("Content validation", contentVerdict))
	return -- never run the lifecycle: no remotes, no handlers, never ready
end
logger:info("Content validated")

local services: { any } = {
	require(script.Parent.Services.NetworkService),
	require(script.Parent.Services.ReadinessService),
	require(script.Parent.Services.PlayerDataService),
	require(script.Parent.Services.WorldService),
	require(script.Parent.Services.CreatureService),
	require(script.Parent.Services.EggService),
	require(script.Parent.Services.AbilityService),
	require(script.Parent.Services.CosmeticService),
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

local ok, result = pcall(Lifecycle.run, services :: any, context, { logger = logger:child("Lifecycle") })
if not ok then
	failBoot(tostring(result))
	return
end

local lifecycleVerdict = BootGate.checkLifecycle(result)
if not lifecycleVerdict.ok then
	failBoot(BootGate.summarize("Service start", lifecycleVerdict))
	return
end

registry.ReadinessService:markReady(context)
