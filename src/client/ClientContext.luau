--!strict
-- Typed context passed to every client controller's init/start.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Environment = require(ReplicatedStorage.Shared.Config.Environment)
local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local Localizer = require(ReplicatedStorage.Shared.Localization.Localizer)
local Logger = require(ReplicatedStorage.Shared.Util.Logger)

export type ClientContext = {
	logger: Logger.Logger,
	config: GameConfig.GameConfig,
	environment: Environment.Name,
	localizer: Localizer.Localizer,
	get: (name: string) -> any,
}

return {}
