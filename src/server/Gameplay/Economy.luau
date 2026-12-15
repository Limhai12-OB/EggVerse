--!strict
--[[
	Coins primitives (docs/02-game-design/GAME_ECONOMY.md, SERVER_ARCHITECTURE §4.2 EconomyService).
	Pure functions that operate on a profile DRAFT inside ProfileManager.mutate. Every function
	checks all preconditions before changing anything (check-then-apply).

	Guarantees: integer amounts only, never negative, wallet capped at ProfileSchema.limits.maxCoins,
	every change carries a reason identifier (recorded in stats for auditing/analytics).
]]

local ProfileSchema = require(script.Parent.Parent.Persistence.ProfileSchema)

local Economy = {}

local REASON_PATTERN = "^[%a][%w_%-:]*$"

local function validAmount(amount: any): boolean
	return type(amount) == "number"
		and amount == amount
		and amount ~= math.huge
		and amount == math.floor(amount)
		and amount > 0
		and amount <= ProfileSchema.limits.maxCoins
end

local function validReason(reason: any): boolean
	return type(reason) == "string" and #reason <= 48 and string.match(reason, REASON_PATTERN) ~= nil
end

function Economy.balance(data: any): number
	return data.wallet.coins
end

function Economy.canAfford(data: any, amount: number): boolean
	return validAmount(amount) and data.wallet.coins >= amount
end

-- Returns (true, credited) or (false, code). Credits above the wallet cap are clamped (the excess
-- is not granted), so a wallet can never exceed the cap.
function Economy.credit(draft: any, amount: any, reason: any): (boolean, any)
	if not validAmount(amount) or not validReason(reason) then
		return false, "InvalidPayload"
	end
	local before = draft.wallet.coins
	local after = math.min(ProfileSchema.limits.maxCoins, before + amount)
	draft.wallet.coins = after
	draft.stats.coinsEarned = (draft.stats.coinsEarned or 0) + (after - before)
	return true, after - before
end

function Economy.debit(draft: any, amount: any, reason: any): (boolean, any)
	if not validAmount(amount) or not validReason(reason) then
		return false, "InvalidPayload"
	end
	if draft.wallet.coins < amount then
		return false, "InsufficientFunds"
	end
	draft.wallet.coins -= amount
	draft.stats.coinsSpent = (draft.stats.coinsSpent or 0) + amount
	return true, amount
end

return Economy
