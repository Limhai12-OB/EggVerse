return function(t, shim)
	local Validate = shim.module("ReplicatedStorage/Shared/Network/Validate")
	local Contracts = shim.module("ReplicatedStorage/Shared/Network/Contracts")
	local RateLimiter = shim.module("ServerScriptService/Server/Security/RateLimiter")
	local RemoteGuard = shim.module("ServerScriptService/Server/Security/RemoteGuard")
	local Logger = shim.module("ReplicatedStorage/Shared/Util/Logger")
	local ReadinessService = shim.module("ServerScriptService/Server/Services/ReadinessService")
	local GameConfig = shim.module("ReplicatedStorage/Shared/Config/GameConfig")
	local ReplayCache = shim.module("ServerScriptService/Server/Security/ReplayCache")
	local expect = t.expect

	local silentLogger = Logger.new("Test", {
		sink = function() end,
	})

	t.describe("Validate", function()
		t.it("rejects non-finite, non-integer and out-of-range numbers", function()
			local integer = Validate.integer(1, 10)
			expect((integer(5))).toBe(true)
			expect((integer(0))).toBe(false)
			expect((integer(11))).toBe(false)
			expect((integer(2.5))).toBe(false)
			expect((integer(0 / 0))).toBe(false)
			expect((integer(math.huge))).toBe(false)
			expect((integer("5"))).toBe(false)
		end)

		t.it("bounds strings and rejects invalid UTF-8", function()
			local name = Validate.string({ minLength = 3, maxLength = 20 })
			expect((name("Pip"))).toBe(true)
			expect((name("ab"))).toBe(false)
			expect((name(string.rep("a", 21)))).toBe(false)
			expect((name("\255\254abc"))).toBe(false)
		end)

		t.it("validates GUID instance ids and content ids", function()
			local id = Validate.instanceId()
			expect((id("0F8FAD5B-D9CB-469F-A165-70867728950E"))).toBe(true)
			expect((id("not-a-guid"))).toBe(false)
			local species = Validate.contentId("CRT")
			expect((species("CRT-001"))).toBe(true)
			expect((species("EGG-001"))).toBe(false)
			expect((species("CRT-"))).toBe(false)
		end)

		t.it("structs reject unknown keys, wrong types and metatables", function()
			local shape = Validate.struct({
				eggId = Validate.contentId("EGG"),
				count = Validate.optional(Validate.integer(1, 5)),
			})
			expect((shape({ eggId = "EGG-MEADOW" }))).toBe(true)
			expect((shape({ eggId = "EGG-MEADOW", count = 2 }))).toBe(true)
			expect((shape({ eggId = "EGG-MEADOW", rarity = "Legendary" }))).toBe(false)
			expect((shape({ eggId = 5 }))).toBe(false)
			expect((shape("EGG-MEADOW"))).toBe(false)
			expect((shape(setmetatable({ eggId = "EGG-MEADOW" }, {})))).toBe(false)
		end)

		t.it("arrays must be dense, bounded and typed", function()
			local ids = Validate.array(Validate.contentId("CRT"), 3)
			expect((ids({ "CRT-001", "CRT-002" }))).toBe(true)
			expect((ids({ "CRT-001", "CRT-002", "CRT-003", "CRT-004" }))).toBe(false)
			expect((ids({ [1] = "CRT-001", [3] = "CRT-003" }))).toBe(false)
			expect((ids({ a = "CRT-001" }))).toBe(false)
			expect((ids({ "CRT-001", 7 }))).toBe(false)
		end)
	end)

	t.describe("Contracts", function()
		t.it("implements exactly the vertical-slice contracts (no unused endpoints)", function()
			local implemented = {}
			for name, contract in Contracts.all do
				if contract.implemented then
					table.insert(implemented, name)
				end
			end
			table.sort(implemented)
			expect(implemented).toEqual({
				"Handshake",
				"PersonalWorldSync",
				"PlayerState",
				"RequestCollectEgg",
				"RequestEquipCosmetic",
				"RequestEquipCreature",
				"RequestHatchEgg",
				"RequestSnapshot",
				"RequestUnequipCreature",
				"RequestUseAbility",
				"RequestWorldInteraction",
			})
		end)

		t.it("every gameplay request requires a loaded profile and a rate limit", function()
			for name, contract in Contracts.all do
				if contract.kind == "ClientRequest" and name ~= "Handshake" then
					expect(contract.requiresProfile).toBe(true)
					expect(contract.rateLimit ~= nil).toBe(true)
					expect(contract.payload ~= nil).toBe(true)
				end
			end
		end)

		t.it("recognizes well-formed responses only", function()
			expect(Contracts.isResponse(Contracts.success({}))).toBe(true)
			expect(Contracts.isResponse(Contracts.failure("RateLimited"))).toBe(true)
			expect(Contracts.isResponse({ ok = false, code = "MadeUp" })).toBe(false)
			expect(Contracts.isResponse("ok")).toBe(false)
		end)
	end)

	t.describe("RateLimiter", function()
		t.it("allows bursts up to capacity and refills over time", function()
			local now = 0
			local limiter = RateLimiter.new({
				capacity = 2,
				refillPerSecond = 1,
				clock = function()
					return now
				end,
			})
			expect(limiter:tryConsume("p")).toBe(true)
			expect(limiter:tryConsume("p")).toBe(true)
			expect(limiter:tryConsume("p")).toBe(false)
			expect(limiter:tryConsume("other")).toBe(true)
			now = 1
			expect(limiter:tryConsume("p")).toBe(true)
			expect(limiter:tryConsume("p")).toBe(false)
			limiter:forget("p")
			limiter:forget("other")
			expect(limiter:trackedCount()).toBe(0)
		end)
	end)

	t.describe("ReplayCache", function()
		t.it("stores per player and evicts the oldest entry past capacity", function()
			local cache = ReplayCache.new(2)
			local a, b = {}, {}
			cache:put(a, "r1", 1)
			cache:put(a, "r2", 2)
			cache:put(b, "r1", "b")
			expect(cache:get(a, "r1")).toBe(1)
			cache:put(a, "r3", 3)
			expect(cache:get(a, "r1")).toBeNil()
			expect(cache:get(a, "r3")).toBe(3)
			expect(cache:get(b, "r1")).toBe("b")
			cache:forget(a)
			expect(cache:get(a, "r3")).toBeNil()
		end)
	end)

	t.describe("RemoteGuard", function()
		local function contract(overrides)
			local base = {
				name = "Test",
				kind = "ClientRequest",
				implemented = true,
				requiresProfile = false,
				mutating = false,
				payload = Validate.struct({ value = Validate.integer(1, 10) }),
			}
			for key, value in overrides or {} do
				base[key] = value
			end
			return base
		end

		local function ok()
			return Contracts.success({ fine = true })
		end

		t.it("rejects malformed payloads before the handler runs", function()
			local called = false
			local guarded = RemoteGuard.wrap(contract(), function()
				called = true
				return ok()
			end, { logger = silentLogger })
			expect(guarded.invoke({}, { value = 99 }).code).toBe("InvalidPayload")
			expect(guarded.invoke({}, { value = 1, coins = 1000000 }).code).toBe("InvalidPayload")
			expect(guarded.invoke({}, nil).code).toBe("InvalidPayload")
			expect(called).toBe(false)
			expect(guarded.invoke({}, { value = 1 }).ok).toBe(true)
		end)

		t.it("rate-limits per player", function()
			local limiter = RateLimiter.new({
				capacity = 1,
				refillPerSecond = 0,
				clock = function()
					return 0
				end,
			})
			local guarded = RemoteGuard.wrap(contract(), ok, { logger = silentLogger, rateLimiter = limiter })
			local playerA, playerB = {}, {}
			expect(guarded.invoke(playerA, { value = 1 }).ok).toBe(true)
			expect(guarded.invoke(playerA, { value = 1 }).code).toBe("RateLimited")
			expect(guarded.invoke(playerB, { value = 1 }).ok).toBe(true)
		end)

		t.it("blocks requests that need a profile until it is loaded", function()
			local loaded = false
			local guarded = RemoteGuard.wrap(contract({ requiresProfile = true }), ok, {
				logger = silentLogger,
				isProfileReady = function()
					return loaded
				end,
			})
			expect(guarded.invoke({}, { value = 1 }).code).toBe("NotReady")
			loaded = true
			expect(guarded.invoke({}, { value = 1 }).ok).toBe(true)
		end)

		t.it("serializes mutating requests per player (re-entrancy returns Busy)", function()
			local player = {}
			local guarded
			local innerResult
			guarded = RemoteGuard.wrap(contract({ mutating = true }), function(p, payload)
				if payload.value == 1 then
					innerResult = guarded.invoke(p, { value = 2 })
				end
				return ok()
			end, { logger = silentLogger })
			expect(guarded.invoke(player, { value = 1 }).ok).toBe(true)
			expect(innerResult.code).toBe("Busy")
			expect(guarded.invoke(player, { value = 2 }).ok).toBe(true)
		end)

		t.it("answers a replayed mutating request from cache without re-running the handler", function()
			local calls = 0
			local guarded = RemoteGuard.wrap(
				contract({
					mutating = true,
					payload = Validate.struct({ requestId = Validate.instanceId(), value = Validate.integer(1, 10) }),
				}),
				function()
					calls += 1
					return Contracts.success({ call = calls })
				end,
				{ logger = silentLogger, replayCache = ReplayCache.new(8) }
			)
			local player = {}
			local id = "0F8FAD5B-D9CB-469F-A165-70867728950E"
			local first = guarded.invoke(player, { requestId = id, value = 1 })
			local replay = guarded.invoke(player, { requestId = id, value = 1 })
			expect(first.ok).toBe(true)
			expect(replay.data.call).toBe(1)
			expect(calls).toBe(1)
			-- Another player with the same id is a different request.
			expect(guarded.invoke({}, { requestId = id, value = 1 }).data.call).toBe(2)
			guarded.forget(player)
			expect(guarded.invoke(player, { requestId = id, value = 1 }).data.call).toBe(3)
		end)

		t.it("converts handler errors and malformed results into InternalError", function()
			local throwing = RemoteGuard.wrap(contract({ mutating = true }), function()
				error("secret internal detail")
			end, { logger = silentLogger })
			local response = throwing.invoke({}, { value = 1 })
			expect(response).toEqual({ ok = false, code = "InternalError" })
			-- the mutation lock is released after an error
			expect(throwing.invoke({}, { value = 1 }).code).toBe("InternalError")
			local malformed = RemoteGuard.wrap(contract(), function()
				return { coins = 5 }
			end, { logger = silentLogger })
			expect(malformed.invoke({}, { value = 1 }).code).toBe("InternalError")
		end)
	end)

	t.describe("Handshake", function()
		t.it("answers ready only with a matching protocol version", function()
			local ready = false
			local handler = ReadinessService.createHandshakeHandler(GameConfig, "Studio", function()
				return ready
			end)
			expect(handler({}, { protocolVersion = GameConfig.protocolVersion }).code).toBe("NotReady")
			ready = true
			local response = handler({}, { protocolVersion = GameConfig.protocolVersion })
			expect(response.ok).toBe(true)
			expect(response.data.environment).toBe("Studio")
			expect(handler({}, { protocolVersion = GameConfig.protocolVersion + 1 }).code).toBe("ProtocolMismatch")
		end)

		t.it("validates the handshake payload through the shared contract", function()
			local contract = Contracts.get("Handshake")
			local guarded = RemoteGuard.wrap(contract, function()
				return Contracts.success({})
			end, { logger = silentLogger })
			expect(guarded.invoke({}, { protocolVersion = "1" }).code).toBe("InvalidPayload")
			expect(guarded.invoke({}, {}).code).toBe("InvalidPayload")
			expect(guarded.invoke({}, { protocolVersion = 1 }).ok).toBe(true)
		end)
	end)
end
