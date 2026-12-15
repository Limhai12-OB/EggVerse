--!strict
--[[
	Accessibility profile (CLIENT_ARCHITECTURE §8). Reduced motion is on when the player enabled it in
	Roblox settings (GuiService.ReducedMotionEnabled) or in their EggVerse profile settings.
]]

local GuiService = game:GetService("GuiService")

local Accessibility = {}

local profileReducedMotion = false

function Accessibility.setProfileReducedMotion(value: boolean)
	profileReducedMotion = value
end

function Accessibility.reducedMotion(): boolean
	local ok, enabled = pcall(function()
		return GuiService.ReducedMotionEnabled
	end)
	return profileReducedMotion or (ok and enabled == true)
end

return Accessibility
