--!strict
--[[
	Cosmetic definitions (source: docs/02-game-design/COSMETIC_SYSTEM.md §5).
	Only the cosmetic used by the vertical slice is defined so far; the remaining catalog entries
	are added with their visuals. IDs are the stable CSM-### identifiers from the design docs.

	Cosmetics are visual only and never change gameplay power (D-010).
	Unlock conditions are server-side (src/server/Config/GameplayConfig.luau), not here.
]]

local DeepFreeze = require(script.Parent.Parent.Util.DeepFreeze)
local ContentTypes = require(script.Parent.Parent.Types.Content)

type CosmeticDefinition = ContentTypes.CosmeticDefinition

local cosmetics: { CosmeticDefinition } = {
	{
		id = "CSM-011",
		name = "Leaf Swirl",
		slot = "Aura",
		visual = { kind = "OrbitingLeaves", colorHex = "#5CC85C", accentHex = "#B8F08A" },
	},
}

local byId: { [string]: CosmeticDefinition } = {}
for _, definition in cosmetics do
	byId[definition.id] = definition
end

return DeepFreeze({
	list = cosmetics,
	byId = byId,
})
