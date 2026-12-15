--!strict
--[[
	Interactable types and Green Valley puzzles.
	Source: docs/02-game-design/GREEN_VALLEY.md §8 and ABILITY_FRAMEWORK.md §4.
	Used by the Two-Solution Rule validator (ContentValidator) and, later, by WorldService.
]]

local DeepFreeze = require(script.Parent.Parent.Util.DeepFreeze)
local ContentTypes = require(script.Parent.Parent.Types.Content)

type InteractableDefinition = ContentTypes.InteractableDefinition
type PuzzleDefinition = ContentTypes.PuzzleDefinition

local function accepts(...: any): { ContentTypes.VerbRequirement }
	local list = {}
	local args = { ... }
	for index = 1, #args, 2 do
		table.insert(list, { verb = args[index], minRank = args[index + 1] })
	end
	return list
end

local interactables: { InteractableDefinition } = {
	{ id = "BrambleKnot", accepts = accepts("Burn", 1, "Grow", 1, "Soak", 1) },
	{ id = "Bramble", accepts = accepts("Burn", 1, "Grow", 1) },
	{ id = "ThickBramble", accepts = accepts("Burn", 2, "Grow", 2) },
	{ id = "Ledge", accepts = accepts("Grow", 1, "Fly", 1) },
	{ id = "HighLedge", accepts = accepts("Fly", 1, "Grow", 2) },
	{ id = "WiltedBloom", accepts = accepts("Soak", 1) },
	{ id = "Windmill", accepts = accepts("Gust", 1, "Push", 1) },
	{ id = "WaterGap", accepts = accepts("Freeze", 1, "Fly", 1) },
	{ id = "Basin", accepts = accepts("Soak", 1) },
	{ id = "SoftEarth", accepts = accepts("Gust", 1, "Dig", 1) },
	{ id = "Boulder", accepts = accepts("Push", 1) },
	{ id = "HardenedClay", accepts = accepts("Melt", 1, "Dig", 2) },
	{ id = "LanternPost", accepts = accepts("Burn", 1, "Illuminate", 1) },
	{ id = "GlyphDoor", accepts = accepts("Illuminate", 1) },
	{ id = "SpiritBridge", accepts = accepts("Reveal", 1, "Fly", 1) },
	{ id = "ConduitGate", accepts = accepts("Activate", 1, "Push", 1, "Gust", 1) },
	{ id = "ConduitVault", accepts = accepts("Activate", 2, "Dash", 1) },
	{ id = "FogBank", accepts = accepts("Gust", 1, "Reveal", 1) },
	{ id = "GuardianAltar", accepts = {}, acceptsAnyVerb = true },
	{ id = "Waterfall", accepts = accepts("Freeze", 3, "Swim", 1) },
	{ id = "Grotto", accepts = accepts("Swim", 1) },
	{ id = "Chasm", accepts = accepts("Span", 1, "Fly", 3) },
}

local puzzles: { PuzzleDefinition } = {
	{ id = "P-01", zoneId = "Z-02", interactableId = "BrambleKnot", mainPath = true, requiresAllStarters = true },
	{ id = "P-02", zoneId = "Z-03", interactableId = "WiltedBloom", mainPath = false },
	{ id = "P-03", zoneId = "Z-03", interactableId = "Ledge", mainPath = false },
	{ id = "P-04", zoneId = "Z-03", interactableId = "Windmill", mainPath = false },
	{ id = "P-05", zoneId = "Z-04", interactableId = "WaterGap", mainPath = false },
	{ id = "P-06", zoneId = "Z-04", interactableId = "Basin", mainPath = false },
	{ id = "P-07", zoneId = "Z-03", interactableId = "SoftEarth", mainPath = true },
	{ id = "P-08", zoneId = "Z-05", interactableId = "Boulder", mainPath = false },
	{ id = "P-09", zoneId = "Z-05", interactableId = "HardenedClay", mainPath = false },
	{ id = "P-10", zoneId = "Z-06", interactableId = "LanternPost", mainPath = false },
	{ id = "P-11", zoneId = "Z-06", interactableId = "GlyphDoor", mainPath = false },
	{ id = "P-12", zoneId = "Z-06", interactableId = "SpiritBridge", mainPath = false },
	{ id = "P-13", zoneId = "Z-07", interactableId = "ConduitGate", mainPath = true },
	{ id = "P-14", zoneId = "Z-07", interactableId = "ConduitGate", mainPath = true },
	{ id = "P-15", zoneId = "Z-07", interactableId = "ConduitGate", mainPath = true },
	{ id = "P-16", zoneId = "Z-07", interactableId = "ConduitVault", mainPath = false, shared = true },
	{ id = "P-17", zoneId = "Z-08", interactableId = "Ledge", mainPath = false },
	{ id = "P-18", zoneId = "Z-08", interactableId = "FogBank", mainPath = false },
	{ id = "P-19", zoneId = "Z-07", interactableId = "Bramble", mainPath = true },
	{ id = "P-20", zoneId = "Z-09", interactableId = "GuardianAltar", mainPath = true },
}

return DeepFreeze({
	interactables = interactables,
	puzzles = puzzles,
	zoneIds = { "Z-01", "Z-02", "Z-03", "Z-04", "Z-05", "Z-06", "Z-07", "Z-08", "Z-09" },
})
