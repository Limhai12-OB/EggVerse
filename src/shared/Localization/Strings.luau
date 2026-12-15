--!strict
--[[
	Externalized player-facing text (English source of truth; D-025 working assumption).
	Keys are stable; translations are added as sibling tables or exported to a Roblox
	LocalizationTable later (docs/06-architecture/CLIENT_ARCHITECTURE.md §6).
	Placeholders use {name} syntax.
]]

local DeepFreeze = require(script.Parent.Parent.Util.DeepFreeze)

local en: { [string]: string } = {
	["dev.readiness.connecting"] = "EggVerse {version} • {environment} • connecting…",
	["dev.readiness.ready"] = "EggVerse {version} • {environment} • server ready ✓",
	["dev.readiness.failed"] = "EggVerse {version} • {environment} • connection failed ({code})",
	["error.InvalidPayload"] = "Something went wrong. Please try again.",
	["error.RateLimited"] = "Slow down a little!",
	["error.Busy"] = "Please wait a moment.",
	["error.NotReady"] = "Still loading — please wait.",
	["error.ProtocolMismatch"] = "A new version is available. Please rejoin.",
	["error.InternalError"] = "Something went wrong. Please try again.",
	["error.Unauthorized"] = "You don't own that yet.",
	["error.NotFound"] = "That's no longer here.",
	["error.OutOfRange"] = "Move a little closer.",
	["error.OnCooldown"] = "Your creature is catching its breath…",
	["error.PrerequisiteNotMet"] = "That can't be done right now.",
	["error.AlreadyClaimed"] = "Already done!",
	["error.InsufficientFunds"] = "You don't have enough for that.",
	["error.InventoryFull"] = "Your inventory is full.",
	["error.Conflict"] = "Nothing to change.",
	["error.NotImplemented"] = "Coming soon!",
	-- Server kick messages (shown by the Roblox disconnect dialog).
	["kick.loadFailed"] = "We couldn't load your EggVerse data safely. Please rejoin in a moment. ({code})",
	["kick.lockedElsewhere"] = "Your data is still saving from another server. Please rejoin in a minute.",
	["kick.sessionLost"] = "Your EggVerse session moved to another server. Please rejoin. ({code})",
	-- HUD
	["hud.coins"] = "{count}",
	["hud.eggs"] = "{count}/{capacity}",
	["hud.creatures"] = "Creatures",
	["hud.noFollower"] = "No creature equipped",
	["hud.follower"] = "{name} is with you",
	["hud.ability"] = "{ability}",
	["hud.abilityNone"] = "Ability",
	["hud.loading"] = "Loading your adventure…",
	-- Objectives (first-session guidance)
	["objective.title"] = "Goal",
	["objective.collect"] = "Find a Meadow Egg in the meadow and pick it up.",
	["objective.hatch"] = "Bring your egg to the Hatchery and hatch it.",
	["objective.equip"] = "Open Creatures and equip your new friend.",
	["objective.puzzle"] = "A Bramble Knot blocks the path. Use your creature's ability on it!",
	["objective.chest"] = "The path is open! Open the reward chest.",
	["objective.cosmetic"] = "You unlocked Leaf Swirl! Equip it in Creatures.",
	["objective.done"] = "Great job! Keep collecting and hatching eggs.",
	-- Prompts
	["prompt.collect"] = "Pick up",
	["prompt.hatchery"] = "Hatch eggs",
	["prompt.chest"] = "Open",
	["prompt.hatcheryObject"] = "Hatchery",
	["prompt.chestObject"] = "Reward Chest",
	-- Panels
	["panel.close"] = "Close",
	["sign.welcome"] = "Sunrise Village",
	["sign.hatchery"] = "Hatchery",
	["sign.meadow"] = "Egg Meadow",
	["sign.sproutPath"] = "Sprout Path",
	["sign.bramble"] = "Bramble Knot",
	["panel.creatures.title"] = "My Creatures ({count}/{capacity})",
	["panel.creatures.empty"] = "No creatures yet. Hatch an egg at the Hatchery!",
	["panel.creatures.equip"] = "Equip",
	["panel.creatures.unequip"] = "Unequip",
	["panel.creatures.equipped"] = "Equipped",
	["panel.creatures.aura"] = "Leaf Swirl",
	["panel.creatures.auraOn"] = "Aura: On",
	["panel.creatures.auraOff"] = "Aura: Off",
	["panel.creatures.level"] = "Lv {level} · {element}",
	["panel.hatch.title"] = "Hatchery",
	["panel.hatch.owned"] = "Meadow Eggs: {count}",
	["panel.hatch.odds"] = "{name} {percent}%",
	["panel.hatch.button"] = "Hatch a Meadow Egg",
	["panel.hatch.none"] = "You need a Meadow Egg. Find one in the meadow!",
	["panel.hatch.result"] = "You hatched {name}!",
	["panel.hatch.resultNew"] = "New species! You hatched {name}!",
	-- Toasts
	["toast.eggCollected"] = "+1 Meadow Egg  ·  +{coins} Coins",
	["toast.equipped"] = "{name} is now following you!",
	["toast.unequipped"] = "{name} is resting.",
	["toast.ability"] = "{name} used {ability}!",
	["toast.noTarget"] = "Nothing nearby to use {ability} on.",
	["toast.needCreature"] = "Equip a creature first.",
	["toast.reward"] = "+{coins} Coins  ·  Leaf Swirl unlocked!",
	["toast.auraOn"] = "Leaf Swirl equipped.",
	["toast.auraOff"] = "Leaf Swirl removed.",
}

return DeepFreeze({
	sourceLocale = "en",
	tables = { en = en },
})
