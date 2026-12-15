--!strict
--[[
	Token-bucket rate limiter keyed by any value (normally a Player).
	Pure: the clock is injectable. Call `forget(key)` when a player leaves to free memory.
]]

export type Options = {
	capacity: number,
	refillPerSecond: number,
	clock: (() -> number)?,
}

export type RateLimiter = {
	tryConsume: (self: RateLimiter, key: any, cost: number?) -> boolean,
	forget: (self: RateLimiter, key: any) -> (),
	trackedCount: (self: RateLimiter) -> number,
}

type Bucket = { tokens: number, updatedAt: number }

local RateLimiter = {}

function RateLimiter.new(options: Options): RateLimiter
	assert(options.capacity > 0, "RateLimiter: capacity must be positive")
	assert(options.refillPerSecond >= 0, "RateLimiter: refillPerSecond must be >= 0")
	local clock: () -> number = options.clock or os.clock
	local buckets: { [any]: Bucket } = {}
	local count = 0

	local self = {} :: any

	function self.tryConsume(_: RateLimiter, key: any, cost: number?): boolean
		local amount = cost or 1
		local now = clock()
		local bucket = buckets[key]
		if bucket == nil then
			bucket = { tokens = options.capacity, updatedAt = now }
			buckets[key] = bucket
			count += 1
		else
			local elapsed = math.max(0, now - bucket.updatedAt)
			bucket.tokens = math.min(options.capacity, bucket.tokens + elapsed * options.refillPerSecond)
			bucket.updatedAt = now
		end
		if bucket.tokens >= amount then
			bucket.tokens -= amount
			return true
		end
		return false
	end

	function self.forget(_: RateLimiter, key: any)
		if buckets[key] ~= nil then
			buckets[key] = nil
			count -= 1
		end
	end

	function self.trackedCount(_: RateLimiter): number
		return count
	end

	return self :: RateLimiter
end

return RateLimiter
