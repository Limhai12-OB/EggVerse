--!strict
--[[
	Client bootstrap (docs/06-architecture/CLIENT_ARCHITECTURE.md §3).
	The client handles input, presentation and requests only; it never decides rewards,
	ownership, outcomes or progression.
]]

-- Wait for the initial snapshot so ReplicatedStorage.Shared is fully replicated before requiring it.
if not game:IsLoaded() then
	game.Loaded:Wait()
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Environment = require(Shared:WaitForChild("Config"):WaitForChild("Environment"))
local GameConfig = require(Shared.Config:WaitForChild("GameConfig"))
local Lifecycle = require(Shared:WaitForChild("Util"):WaitForChild("Lifecycle"))
local Localizer = require(Shared:WaitForChild("Localization"):WaitForChild("Localizer"))
local Logger = require(Shared.Util:WaitForChild("Logger"))
local Strings = require(Shared.Localization:WaitForChild("Strings"))

local environment: Environment.Name = Environment.resolve({
	isStudio = RunService:IsStudio(),
	placeId = game.PlaceId,
}, GameConfig.productionPlaceIds)

local logger = Logger.new("Client", {
	minLevel = if environment == "Production"
		then GameConfig.logging.minLevelLive
		else GameConfig.logging.minLevelStudio,
})

local controllers: { any } = {
	require(script.Parent.Controllers.ConnectionController),
	require(script.Parent.Controllers.ReadinessController),
	require(script.Parent.Controllers.StateController),
	require(script.Parent.Controllers.InputController),
	require(script.Parent.Controllers.FollowerController),
	require(script.Parent.Controllers.HudController),
	require(script.Parent.Controllers.EggController),
	require(script.Parent.Controllers.WorldController),
	require(script.Parent.Controllers.SignController),
}

local registry: { [string]: any } = {}
for _, controller in controllers do
	registry[controller.name] = controller
end

local context = {
	logger = logger,
	config = GameConfig,
	environment = environment,
	localizer = Localizer.new(Strings.tables, Strings.sourceLocale),
	get = function(name: string): any
		local controller = registry[name]
		assert(controller ~= nil, "Unknown controller: " .. name)
		return controller
	end,
}

local ok, err = pcall(Lifecycle.run, controllers :: any, context, { logger = logger:child("Lifecycle") })
if not ok then
	logger:error("Client boot failed", { err = tostring(err) })
end
