return function(t, shim)
	local InMemoryAdapter = shim.module("ServerScriptService/Server/Persistence/InMemoryAdapter")
	local DataValidation = shim.module("ServerScriptService/Server/Persistence/DataValidation")
	local SessionLock = shim.module("ServerScriptService/Server/Persistence/SessionLock")
	local Migrations = shim.module("ServerScriptService/Server/Persistence/Migrations")
	local ProfileSchema = shim.module("ServerScriptService/Server/Persistence/ProfileSchema")
	local expect = t.expect

	local STALE = 900

	local function acquireContext(jobId, now)
		return {
			jobId = jobId,
			placeId = 1,
			now = now,
			staleAfterSeconds = STALE,
			schemaVersion = ProfileSchema.VERSION,
			createData = function()
				return ProfileSchema.newProfile(42, now)
			end,
		}
	end

	local function acquire(adapter, key, jobId, now)
		local outcome
		local ok, result, err = adapter:update(key, function(current)
			local envelope, acquireOutcome = SessionLock.acquire(current, acquireContext(jobId, now))
			outcome = acquireOutcome
			return envelope
		end)
		return ok, result, err, outcome
	end

	local function save(adapter, key, jobId, now, data, release)
		local outcome
		local ok, result = adapter:update(key, function(current)
			local envelope, saveOutcome = SessionLock.save(current, {
				jobId = jobId,
				now = now,
				data = data,
				schemaVersion = ProfileSchema.VERSION,
				release = release,
			})
			outcome = saveOutcome
			return envelope
		end)
		return ok, result, outcome
	end

	t.describe("DataValidation", function()
		t.it("accepts storable values and estimates size", function()
			local ok, err, size = DataValidation.check({ a = { 1, 2, 3 }, b = "x", c = true })
			expect(ok).toBe(true)
			expect(err).toBeNil()
			expect(size > 0).toBe(true)
		end)

		t.it("rejects values a DataStore cannot store faithfully", function()
			expect((DataValidation.check({ 1, 2, x = 3 }))).toBe(false)
			expect((DataValidation.check({ [1] = 1, [3] = 3 }))).toBe(false)
			expect((DataValidation.check({ n = 0 / 0 }))).toBe(false)
			expect((DataValidation.check({ f = function() end }))).toBe(false)
			expect((DataValidation.check({ [true] = 1 }))).toBe(false)
			local cyclic = {}
			cyclic.self = cyclic
			expect((DataValidation.check(cyclic))).toBe(false)
		end)

		t.it("validates a fresh profile and keeps it far below the size budget", function()
			local ok, _, size = DataValidation.check(ProfileSchema.newProfile(1, 0))
			expect(ok).toBe(true)
			expect(size < ProfileSchema.limits.maxEncodedBytes).toBe(true)
		end)
	end)

	t.describe("InMemoryAdapter", function()
		t.it("isolates stored values from caller mutations", function()
			local adapter = InMemoryAdapter.new()
			local value = { coins = 5 }
			adapter:update("k", function()
				return value
			end)
			value.coins = 999
			local _, stored = adapter:read("k")
			expect(stored.coins).toBe(5)
			stored.coins = 1
			expect(adapter:peek("k").coins).toBe(5)
		end)

		t.it("returns committed=false when the transform cancels", function()
			local adapter = InMemoryAdapter.new()
			local ok, result = adapter:update("k", function()
				return nil
			end)
			expect(ok).toBe(true)
			expect(result.committed).toBe(false)
			expect(adapter:writeCount()).toBe(0)
		end)

		t.it("supports injected failures for retry testing", function()
			local adapter = InMemoryAdapter.new()
			adapter:failNext(2, "throttled")
			local ok1, _, err1 = adapter:read("k")
			local ok2 = adapter:update("k", function()
				return 1
			end)
			local ok3 = adapter:read("k")
			expect(ok1).toBe(false)
			expect(err1).toBe("throttled")
			expect(ok2).toBe(false)
			expect(ok3).toBe(true)
		end)

		t.it("refuses to store invalid values", function()
			local adapter = InMemoryAdapter.new()
			local ok, _, err = adapter:update("k", function()
				return { 1, x = 2 }
			end)
			expect(ok).toBe(false)
			expect(err).toContain("invalid value")
		end)
	end)

	t.describe("SessionLock", function()
		t.it("creates a new profile envelope locked to the loading server", function()
			local adapter = InMemoryAdapter.new()
			local ok, result, _, outcome = acquire(adapter, "Player_42", "job-A", 100)
			expect(ok).toBe(true)
			expect(outcome).toBe("Created")
			expect(result.value.session.jobId).toBe("job-A")
			expect(result.value.data.userId).toBe(42)
		end)

		t.it("prevents a second live server from loading the same profile (anti-dupe)", function()
			local adapter = InMemoryAdapter.new()
			acquire(adapter, "k", "job-A", 100)
			local ok, result, _, outcome = acquire(adapter, "k", "job-B", 200)
			expect(ok).toBe(true)
			expect(outcome).toBe("LockedElsewhere")
			expect(result.committed).toBe(false)
			expect(adapter:peek("k").session.jobId).toBe("job-A")
		end)

		t.it("takes over a stale lock and makes the old server's saves fail", function()
			local adapter = InMemoryAdapter.new()
			acquire(adapter, "k", "job-A", 100)
			local _, _, _, outcome = acquire(adapter, "k", "job-B", 100 + STALE + 1)
			expect(outcome).toBe("TookOverStale")
			local data = adapter:peek("k").data
			data.wallet.coins = 1000000
			local _, result, saveOutcome = save(adapter, "k", "job-A", 2000, data, false)
			expect(saveOutcome).toBe("LostLock")
			expect(result.committed).toBe(false)
			expect(adapter:peek("k").data.wallet.coins).toBe(0)
		end)

		t.it("saves with heartbeat, then releases on leave so another server can load", function()
			local adapter = InMemoryAdapter.new()
			acquire(adapter, "k", "job-A", 100)
			local data = adapter:peek("k").data
			data.player.xp = 50
			local _, _, saved = save(adapter, "k", "job-A", 160, data, false)
			expect(saved).toBe("Saved")
			expect(adapter:peek("k").session.heartbeatAt).toBe(160)
			local _, _, released = save(adapter, "k", "job-A", 170, data, true)
			expect(released).toBe("Released")
			expect(adapter:peek("k").session).toBeNil()
			expect(adapter:peek("k").meta.saveCount).toBe(2)
			local _, _, _, outcome = acquire(adapter, "k", "job-B", 171)
			expect(outcome).toBe("Acquired")
			expect(adapter:peek("k").data.player.xp).toBe(50)
		end)

		t.it("never overwrites corrupt data with defaults", function()
			local adapter = InMemoryAdapter.new()
			adapter:update("k", function()
				return { garbage = true }
			end)
			local _, result, _, outcome = acquire(adapter, "k", "job-A", 100)
			expect(outcome).toBe("Corrupt")
			expect(result.committed).toBe(false)
			expect(adapter:peek("k")).toEqual({ garbage = true })
		end)

		t.it("re-acquiring on the same server is allowed (rejoin to same server)", function()
			local adapter = InMemoryAdapter.new()
			acquire(adapter, "k", "job-A", 100)
			local _, _, _, outcome = acquire(adapter, "k", "job-A", 150)
			expect(outcome).toBe("Reacquired")
		end)
	end)

	t.describe("Migrations", function()
		t.it("is a no-op at the current version", function()
			local outcome, data = Migrations.run({ v = 1 }, 1, 1)
			expect(outcome).toBe("UpToDate")
			expect(data.v).toBe(1)
		end)

		t.it("applies sequential steps", function()
			local registry = {
				[1] = function(data)
					data.renamed = data.old
					data.old = nil
					return data
				end,
				[2] = function(data)
					data.added = 0
					return data
				end,
			}
			local outcome, data = Migrations.run({ old = 7 }, 1, 3, registry)
			expect(outcome).toBe("Migrated")
			expect(data).toEqual({ renamed = 7, added = 0 })
		end)

		t.it("refuses data from a newer schema and reports missing or failing steps", function()
			expect((Migrations.run({}, 3, 2))).toBe("TooNew")
			expect((Migrations.run({}, 1, 2, {}))).toBe("MissingStep")
			expect((Migrations.run({}, 1, 2, {
				[1] = function()
					error("bad")
				end,
			}))).toBe("StepFailed")
		end)
	end)

	t.describe("ProfileSchema", function()
		t.it("creates a valid v1 profile", function()
			local profile = ProfileSchema.newProfile(42, 1000)
			expect(ProfileSchema.validate(profile)).toEqual({})
			expect(profile.wallet.coins).toBe(0)
			expect(profile.worlds.unlocked.GreenValley).toBe(true)
		end)

		t.it("detects broken invariants", function()
			local profile = ProfileSchema.newProfile(42, 1000)
			profile.wallet.coins = -5
			profile.equipped = { "missing-id" }
			profile.eggs["EGG-MEADOW"] = 30
			profile.eggs["EGG-BROOK"] = 21
			local errors = ProfileSchema.validate(profile)
			expect(errors).toContain("wallet.coins out of range")
			expect(errors).toContain("equipped creature not owned: missing-id")
			expect(errors).toContain("egg inventory over capacity")
		end)

		t.it("rejects invalid user ids", function()
			expect(function()
				ProfileSchema.newProfile(0, 1)
			end).toThrow("invalid userId")
		end)
	end)
end
