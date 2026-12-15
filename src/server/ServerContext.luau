--!strict
--[[
	Typed context passed to every server service's init/start.
	Services obtain other services only through `get` (declared dependencies), never via globals.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Environment = require(ReplicatedStorage.Shared.Config.Environment)
local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local Logger = require(ReplicatedStorage.Shared.Util.Logger)

export type ServerContext = {
	logger: Logger.Logger,
	config: GameConfig.GameConfig,
	environment: Environment.Name,
	persistencePlan: Environment.PersistencePlan,
	get: (name: string) -> any,
}

return {}
