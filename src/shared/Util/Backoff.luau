--!strict
--[[
	Exponential backoff with "full jitter":
		delay(attempt) = random(0, min(maxDelay, baseDelay * 2^(attempt - 1)))

	`attempt` is 1-based. The random source is injectable for deterministic tests.
	Used by persistence retries (server) and the readiness handshake (client).
]]

export type Options = {
	baseDelaySeconds: number,
	maxDelaySeconds: number,
	random: (() -> number)?, -- returns a float in [0, 1)
}

local Backoff = {}

function Backoff.ceiling(attempt: number, options: Options): number
	assert(attempt >= 1 and attempt == math.floor(attempt), "Backoff: attempt must be a positive integer")
	local exponential = options.baseDelaySeconds * 2 ^ (attempt - 1)
	return math.min(options.maxDelaySeconds, exponential)
end

function Backoff.delay(attempt: number, options: Options): number
	local random: () -> number = options.random or function(): number
		return math.random()
	end
	return Backoff.ceiling(attempt, options) * random()
end

return Backoff
