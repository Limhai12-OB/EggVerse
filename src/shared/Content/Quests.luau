--!strict
--[[
	Quest structure (identity, prerequisites, gates). Source: QUEST_AND_EVENT_SYSTEM.md §4.
	Objectives and rewards are added with QuestService; reward amounts will live in
	SERVER-ONLY configuration so clients cannot read or influence them.
]]

local DeepFreeze = require(script.Parent.Parent.Util.DeepFreeze)
local ContentTypes = require(script.Parent.Parent.Types.Content)

type QuestDefinition = ContentTypes.QuestDefinition

local quests: { QuestDefinition } = {
	{ id = "Q-001", name = "Welcome to Green Valley", kind = "Tutorial", prerequisites = {}, minPlayerLevel = 1 },
	{ id = "Q-002", name = "First Steps", kind = "Tutorial", prerequisites = { "Q-001" }, minPlayerLevel = 1 },
	{ id = "Q-003", name = "Hatch & Grow", kind = "Tutorial", prerequisites = { "Q-002" }, minPlayerLevel = 1 },
	{ id = "Q-004", name = "The Babbling Brook", kind = "Main", prerequisites = { "Q-003" }, minPlayerLevel = 1 },
	{ id = "Q-005", name = "Growing Up", kind = "Main", prerequisites = { "Q-004" }, minPlayerLevel = 1 },
	{ id = "Q-006", name = "Lights in the Hollow", kind = "Side", prerequisites = { "Q-004" }, minPlayerLevel = 1 },
	{ id = "Q-007", name = "Ancient Conduits", kind = "Main", prerequisites = { "Q-005" }, minPlayerLevel = 1 },
	{ id = "Q-008", name = "Collector's Path", kind = "Side", prerequisites = { "Q-003" }, minPlayerLevel = 1 },
	{ id = "Q-009", name = "Trials of the Grove", kind = "Main", prerequisites = { "Q-007" }, minPlayerLevel = 10 },
	{ id = "Q-010", name = "Heart of the Valley", kind = "Main", prerequisites = { "Q-009" }, minPlayerLevel = 1 },
}

return DeepFreeze({ list = quests })
