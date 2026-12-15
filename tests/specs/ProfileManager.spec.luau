-- ProfileManager (session-locked profile lifecycle) and DataStoreAdapter (UpdateAsync wrapper).
-- Uses InMemoryAdapter / a fake DataStore; never touches Roblox DataStoreService.
return function(t, shim)
	local ProfileManager = shim.module("ServerScriptService/Server/Persistence/ProfileManager")
	local InMemoryAdapter = shim.module("ServerScriptService/Server/Persistence/InMemoryAdapter")
	local DataStoreAdapter = shim.module("ServerScriptService/Server/Persistence/DataStoreAdapter")
	local PersistenceAdapter = shim.module("ServerScriptService/Server/Persistence/PersistenceAdapter")
	local ProfileSchema = shim.module("ServerScriptService/Server/Persistence/ProfileSchema")
	local expect = t.expect

	local USER = 4242
	local KEY = "player_4242"

	local function manager(adapter, overrides)
		local now = 1000
		local deps = {
			adapter = adapter,
			jobId = "job-A",
			placeId = 1,
			config = {
				keyPrefix = "player_",
				staleLockSeconds = 900,
				loadAttempts = 3,
				releaseSaveAttempts = 2,
				autosaveIntervalSeconds = 90,
				heartbeatIntervalSeconds = 300,
				backoff = { baseDelaySeconds = 1, maxDelaySeconds = 4 },
			},
			schemaVersion = ProfileSchema.VERSION,
			createProfile = ProfileSchema.newProfile,
			validate = ProfileSchema.validate,
			clock = function()
				return now
			end,
			sleep = function() end,
			spawn = function(callback)
				callback()
			end,
		}
		for key, value in overrides or {} do
			deps[key] = value
		end
		local created = ProfileManager.new(deps)
		return created, function(seconds)
			now += seconds
		end
	end

	local function envelope(data, overrides)
		local value = {
			schemaVersion = ProfileSchema.VERSION,
			data = data,
			session = nil,
			meta = { createdAt = 1, updatedAt = 1, saveCount = 1, lastSavedBy = "job-old" },
		}
		for key, v in overrides or {} do
			value[key] = v
		end
		return value
	end

	t.describe("ProfileManager load", function()
		t.it("creates a new profile with a fixed-prefix numeric key", function()
			local adapter = InMemoryAdapter.new()
			local profiles = manager(adapter)
			expect(profiles:keyFor(USER)).toBe(KEY)
			local ok, code = profiles:load(USER)
			expect(ok).toBe(true)
			expect(code).toBe("Created")
			expect(profiles:getData(USER).userId).toBe(USER)
			expect(adapter:peek(KEY).session.jobId).toBe("job-A")
		end)

		t.it("loads an existing profile and keeps its data", function()
			local adapter = InMemoryAdapter.new()
			local data = ProfileSchema.newProfile(USER, 5)
			data.wallet.coins = 77
			adapter:seed(KEY, envelope(data))
			local profiles = manager(adapter)
			local ok, code = profiles:load(USER)
			expect(ok).toBe(true)
			expect(code).toBe("Acquired")
			expect(profiles:getData(USER).wallet.coins).toBe(77)
		end)

		t.it("never falls back to a default profile when the store keeps failing", function()
			local adapter = InMemoryAdapter.new()
			adapter:failNext(10, "simulated outage")
			local profiles = manager(adapter)
			local ok, code = profiles:load(USER)
			expect(ok).toBe(false)
			expect(code).toBe("RequestFailed")
			expect(profiles:isLoaded(USER)).toBe(false)
			expect(profiles:getData(USER)).toBeNil()
			expect(adapter:peek(KEY)).toBeNil()
		end)

		t.it("retries transient failures and then succeeds", function()
			local adapter = InMemoryAdapter.new()
			adapter:failNext(2)
			local profiles = manager(adapter)
			expect((profiles:load(USER))).toBe(true)
		end)

		t.it("refuses corrupt records and leaves them untouched", function()
			local adapter = InMemoryAdapter.new()
			adapter:seed(KEY, { something = "else" })
			local profiles = manager(adapter)
			local ok, code = profiles:load(USER)
			expect(ok).toBe(false)
			expect(code).toBe("Corrupt")
			expect(adapter:peek(KEY)).toEqual({ something = "else" })
		end)

		t.it("refuses data from a newer schema without locking it", function()
			local adapter = InMemoryAdapter.new()
			adapter:seed(KEY, envelope(ProfileSchema.newProfile(USER, 1), { schemaVersion = 99 }))
			local profiles = manager(adapter)
			local ok, code = profiles:load(USER)
			expect(ok).toBe(false)
			expect(code).toBe("TooNew")
			expect(adapter:peek(KEY).session).toBeNil()
		end)

		t.it("refuses a profile locked by another live server (anti-duplication)", function()
			local adapter = InMemoryAdapter.new()
			adapter:seed(
				KEY,
				envelope(ProfileSchema.newProfile(USER, 1), {
					session = { jobId = "job-B", placeId = 1, lockedAt = 990, heartbeatAt = 995 },
				})
			)
			local profiles = manager(adapter)
			local ok, code = profiles:load(USER)
			expect(ok).toBe(false)
			expect(code).toBe("LockedElsewhere")
			expect(adapter:peek(KEY).session.jobId).toBe("job-B")
		end)

		t.it("migrates older data and rejects data that fails validation", function()
			local adapter = InMemoryAdapter.new()
			adapter:seed(KEY, envelope(ProfileSchema.newProfile(USER, 1), { schemaVersion = 1 }))
			local profiles = manager(adapter, {
				schemaVersion = 2,
				migrations = {
					[1] = function(data)
						data.migratedMarker = true
						return data
					end,
				},
				validate = function()
					return {}
				end,
			})
			local ok = profiles:load(USER)
			expect(ok).toBe(true)
			expect(profiles:getData(USER).migratedMarker).toBe(true)

			local bad = InMemoryAdapter.new()
			local broken = ProfileSchema.newProfile(USER, 1)
			broken.wallet.coins = -5
			bad:seed(KEY, envelope(broken))
			local strict = manager(bad)
			local loaded, code = strict:load(USER)
			expect(loaded).toBe(false)
			expect(code).toBe("Invalid")
			-- The lock taken during the attempt is released again.
			expect(bad:peek(KEY).session).toBeNil()
		end)
	end)

	t.describe("ProfileManager mutate", function()
		t.it("applies a successful mutation atomically and marks the profile dirty", function()
			local adapter = InMemoryAdapter.new()
			local profiles = manager(adapter)
			profiles:load(USER)
			profiles:save(USER, false)
			expect(profiles:isDirty(USER)).toBe(false)
			local reasons = {}
			profiles.changed:connect(function(_, reason)
				table.insert(reasons, reason)
			end)
			local ok, value = profiles:mutate(USER, "test", function(draft)
				draft.wallet.coins += 10
				return true, "done"
			end)
			expect(ok).toBe(true)
			expect(value).toBe("done")
			expect(profiles:getData(USER).wallet.coins).toBe(10)
			expect(profiles:isDirty(USER)).toBe(true)
			expect(reasons[1]).toBe("test")
		end)

		t.it("discards a draft on rule failure, error, or invalid result", function()
			local profiles = manager(InMemoryAdapter.new())
			profiles:load(USER)
			local _, code = profiles:mutate(USER, "fail", function(draft)
				draft.wallet.coins = 999
				return false, "InsufficientFunds"
			end)
			expect(code).toBe("InsufficientFunds")
			local _, thrown = profiles:mutate(USER, "throw", function(draft)
				draft.wallet.coins = 999
				error("boom")
			end)
			expect(thrown).toBe("InternalError")
			local _, invalid = profiles:mutate(USER, "invalid", function(draft)
				draft.wallet.coins = -1
				return true, nil
			end)
			expect(invalid).toBe("InternalError")
			expect(profiles:getData(USER).wallet.coins).toBe(0)
		end)

		t.it("refuses mutations for players without a loaded profile", function()
			local profiles = manager(InMemoryAdapter.new())
			local _, code = profiles:mutate(USER, "x", function()
				return true, nil
			end)
			expect(code).toBe("NotReady")
		end)

		t.it("keeps players isolated", function()
			local profiles = manager(InMemoryAdapter.new())
			profiles:load(1)
			profiles:load(2)
			profiles:mutate(1, "coins", function(draft)
				draft.wallet.coins = 50
				return true, nil
			end)
			expect(profiles:getData(1).wallet.coins).toBe(50)
			expect(profiles:getData(2).wallet.coins).toBe(0)
		end)
	end)

	t.describe("ProfileManager save", function()
		t.it("saves, then releases the lock on leave so another server can load", function()
			local adapter = InMemoryAdapter.new()
			local profiles = manager(adapter)
			profiles:load(USER)
			profiles:mutate(USER, "coins", function(draft)
				draft.wallet.coins = 12
				return true, nil
			end)
			local saved, code = profiles:save(USER, false)
			expect(saved).toBe(true)
			expect(code).toBe("Saved")
			expect(adapter:peek(KEY).data.wallet.coins).toBe(12)
			local released, releaseCode = profiles:save(USER, true)
			expect(released).toBe(true)
			expect(releaseCode).toBe("Released")
			expect(profiles:isLoaded(USER)).toBe(false)
			expect(adapter:peek(KEY).session).toBeNil()

			local other = manager(adapter, { jobId = "job-B" })
			local ok, loadCode = other:load(USER)
			expect(ok).toBe(true)
			expect(loadCode).toBe("Acquired")
			expect(other:getData(USER).wallet.coins).toBe(12)
		end)

		t.it("detects a lost lock, discards the session and never overwrites", function()
			local adapter = InMemoryAdapter.new()
			local profiles, advance = manager(adapter)
			profiles:load(USER)
			local lost = {}
			profiles.lostLock:connect(function(userId, outcome)
				table.insert(lost, { userId, outcome })
			end)
			-- Another server takes over the (now stale) lock and writes its own data.
			advance(2000)
			local thief = manager(adapter, {
				jobId = "job-B",
				clock = function()
					return 3000
				end,
			})
			expect(select(2, thief:load(USER))).toBe("TookOverStale")
			thief:mutate(USER, "theirs", function(draft)
				draft.wallet.coins = 7
				return true, nil
			end)
			thief:save(USER, false)

			profiles:mutate(USER, "ours", function(draft)
				draft.wallet.coins = 999
				return true, nil
			end)
			local ok, code = profiles:save(USER, false)
			expect(ok).toBe(false)
			expect(code).toBe("LostLock")
			expect(profiles:isLoaded(USER)).toBe(false)
			expect(lost[1][1]).toBe(USER)
			expect(adapter:peek(KEY).data.wallet.coins).toBe(7)
		end)

		t.it("reports autosave candidates and saves everyone on shutdown", function()
			local adapter = InMemoryAdapter.new()
			local profiles, advance = manager(adapter)
			profiles:load(1)
			profiles:load(2)
			advance(100)
			local due = profiles:dueForAutosave(1100)
			expect(#due).toBe(2)
			local pending = profiles:saveAll(true, 5)
			expect(pending).toBe(0)
			expect(#profiles:loadedUserIds()).toBe(0)
			expect(adapter:peek("player_1").session).toBeNil()
			expect(adapter:peek("player_2").session).toBeNil()
		end)

		t.it("does not save over a session that was never loaded", function()
			local profiles = manager(InMemoryAdapter.new())
			local ok, code = profiles:save(USER, false)
			expect(ok).toBe(false)
			expect(code).toBe("NoSession")
		end)
	end)

	t.describe("DataStoreAdapter (fake store)", function()
		local function fakeStore()
			local store = { values = {}, userIds = {}, calls = 0, failWith = nil }
			function store:UpdateAsync(key, transform)
				self.calls += 1
				if self.failWith then
					error(self.failWith)
				end
				local nextValue, userIds = transform(self.values[key], nil)
				if nextValue ~= nil then
					self.values[key] = nextValue
					self.userIds[key] = userIds
				end
				return nextValue
			end
			function store:GetAsync(key)
				if self.failWith then
					error(self.failWith)
				end
				return self.values[key]
			end
			return store
		end

		t.it("writes through UpdateAsync and attaches userIds for data-erasure handling", function()
			local store = fakeStore()
			local adapter = DataStoreAdapter.new({ store = store })
			local ok, result = adapter:update(KEY, function()
				return { a = 1 }
			end, { userIds = { USER } })
			expect(ok).toBe(true)
			expect(result.committed).toBe(true)
			expect(store.values[KEY]).toEqual({ a = 1 })
			expect(store.userIds[KEY]).toEqual({ USER })
		end)

		t.it("cancels writes of invalid values and reports cancelled transforms", function()
			local store = fakeStore()
			local adapter = DataStoreAdapter.new({ store = store })
			local ok, _, err = adapter:update(KEY, function()
				return { f = function() end }
			end)
			expect(ok).toBe(false)
			expect(type(err)).toBe("string")
			expect(store.values[KEY]).toBeNil()
			local okCancel, result = adapter:update(KEY, function()
				return nil
			end)
			expect(okCancel).toBe(true)
			expect(result.committed).toBe(false)
		end)

		t.it("defers background writes when the budget is low, but not urgent ones", function()
			local store = fakeStore()
			local adapter = DataStoreAdapter.new({
				store = store,
				getBudget = function()
					return 2
				end,
				minBackgroundBudget = 10,
				wait = function() end,
			})
			local ok, _, err = adapter:update(KEY, function()
				return { a = 1 }
			end)
			expect(ok).toBe(false)
			expect(err).toBe(PersistenceAdapter.BUDGET_DEFERRED)
			expect(store.calls).toBe(0)
			expect((adapter:update(KEY, function()
				return { a = 2 }
			end, { urgent = true }))).toBe(true)
			expect(store.values[KEY]).toEqual({ a = 2 })
		end)

		t.it("turns DataStore errors into failed results (one attempt, no internal retry)", function()
			local store = fakeStore()
			store.failWith = "502: API Services rejected request"
			local adapter = DataStoreAdapter.new({ store = store })
			local ok, _, err = adapter:update(KEY, function()
				return { a = 1 }
			end)
			expect(ok).toBe(false)
			expect(string.find(err, "502", 1, true) ~= nil).toBe(true)
			expect(store.calls).toBe(1)
			local readOk = adapter:read(KEY)
			expect(readOk).toBe(false)
		end)
	end)
end
