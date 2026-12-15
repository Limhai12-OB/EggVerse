--!strict
--[[
	Lookup maps over the content tables (by stable id). Built once; read-only.
	Shared by server services (validation) and client controllers (names, odds, solvers).
]]

local Abilities = require(script.Parent.Abilities)
local Cosmetics = require(script.Parent.Cosmetics)
local Creatures = require(script.Parent.Creatures)
local DeepFreeze = require(script.Parent.Parent.Util.DeepFreeze)
local Eggs = require(script.Parent.Eggs)
local World = require(script.Parent.World)

local function byId(list: { any }): { [string]: any }
	local map = {}
	for _, item in list do
		map[item.id] = item
	end
	return map
end

return DeepFreeze({
	species = byId(Creatures.list),
	abilities = byId(Abilities.list),
	eggs = byId(Eggs.list),
	eggOverrides = (Eggs :: any).verticalSlice or {},
	interactables = byId(World.interactables),
	puzzles = byId(World.puzzles),
	cosmetics = Cosmetics.byId,
	newSpeciesWeight = Eggs.newSpeciesWeight,
	knownSpeciesWeight = Eggs.knownSpeciesWeight,
})
