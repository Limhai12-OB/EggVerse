return function(t, shim)
	local Logger = shim.module("ReplicatedStorage/Shared/Util/Logger")
	local Lifecycle = shim.module("ReplicatedStorage/Shared/Util/Lifecycle")
	local Signal = shim.module("ReplicatedStorage/Shared/Util/Signal")
	local Backoff = shim.module("ReplicatedStorage/Shared/Util/Backoff")
	local DeepFreeze = shim.module("ReplicatedStorage/Shared/Util/DeepFreeze")
	local expect = t.expect

	local function syncSpawn(callback)
		callback()
	end

	t.describe("Logger", function()
		t.it("filters by minimum level and formats fields deterministically", function()
			local records = {}
			local logger = Logger.new("Test", {
				minLevel = "info",
				sink = function(record)
					table.insert(records, record)
				end,
				clock = function()
					return 1
				end,
			})
			logger:debug("hidden")
			logger:info("Hello", { b = 2, a = "x y" })
			expect(#records).toBe(1)
			expect(Logger.format(records[1])).toBe('[EggVerse][INFO][Test] Hello a="x y" b=2')
		end)

		t.it("redacts sensitive field keys", function()
			local captured
			local logger = Logger.new("Test", {
				sink = function(record)
					captured = record
				end,
			})
			logger:warn("Auth", { apiKey = "abc", authToken = "def", userId = 7 })
			expect(captured.fields.apiKey).toBe("[REDACTED]")
			expect(captured.fields.authToken).toBe("[REDACTED]")
			expect(captured.fields.userId).toBe(7)
		end)

		t.it("child loggers extend the scope", function()
			local captured
			local logger = Logger.new("Server", {
				sink = function(record)
					captured = record
				end,
			})
			logger:child("Net"):error("boom")
			expect(captured.scope).toBe("Server/Net")
			expect(captured.level).toBe("error")
		end)
	end)

	t.describe("Lifecycle", function()
		local function module(name, deps, log)
			return {
				name = name,
				dependencies = deps,
				init = function()
					table.insert(log, "init:" .. name)
				end,
				start = function()
					table.insert(log, "start:" .. name)
				end,
			}
		end

		t.it("orders dependencies first and keeps registration order otherwise", function()
			local log = {}
			local report = Lifecycle.run({
				module("C", { "B" }, log),
				module("A", nil, log),
				module("B", { "A" }, log),
				module("D", nil, log),
			}, {}, { spawn = syncSpawn })
			expect(report.order).toEqual({ "A", "B", "C", "D" })
			expect(log).toEqual({
				"init:A",
				"init:B",
				"init:C",
				"init:D",
				"start:A",
				"start:B",
				"start:C",
				"start:D",
			})
		end)

		t.it("rejects cycles, unknown dependencies and duplicate names before any init", function()
			local log = {}
			expect(function()
				Lifecycle.run({ module("A", { "B" }, log), module("B", { "A" }, log) }, {}, { spawn = syncSpawn })
			end).toThrow("dependency cycle")
			expect(function()
				Lifecycle.run({ module("A", { "Missing" }, log) }, {}, { spawn = syncSpawn })
			end).toThrow("unknown module 'Missing'")
			expect(function()
				Lifecycle.run({ module("A", nil, log), module("A", nil, log) }, {}, { spawn = syncSpawn })
			end).toThrow("duplicate module name")
			expect(#log).toBe(0)
		end)

		t.it("aborts boot on init failure and does not start anything", function()
			local log = {}
			local bad = module("Bad", nil, log)
			bad.init = function()
				error("init exploded")
			end
			expect(function()
				Lifecycle.run({ module("A", nil, log), bad, module("C", nil, log) }, {}, { spawn = syncSpawn })
			end).toThrow("init failed for 'Bad'")
			expect(log).toEqual({ "init:A" })
		end)

		t.it("records start failures without stopping other modules", function()
			local log = {}
			local bad = module("Bad", nil, log)
			bad.start = function()
				error("start exploded")
			end
			local report = Lifecycle.run({ bad, module("Good", nil, log) }, {}, { spawn = syncSpawn })
			expect(report.startFailures.Bad ~= nil).toBe(true)
			expect(log).toContain("start:Good")
		end)

		t.it("passes the shared context to init and start", function()
			local seen = {}
			local context = { id = 42 }
			Lifecycle.run({
				{
					name = "X",
					init = function(_self, ctx)
						table.insert(seen, ctx.id)
					end,
					start = function(_self, ctx)
						table.insert(seen, ctx.id)
					end,
				},
			}, context, { spawn = syncSpawn })
			expect(seen).toEqual({ 42, 42 })
		end)
	end)

	t.describe("Signal", function()
		t.it("fires listeners in order, supports once and disconnect", function()
			local signal = Signal.new()
			local calls = {}
			local first = signal:connect(function(value)
				table.insert(calls, "a" .. value)
			end)
			signal:once(function(value)
				table.insert(calls, "once" .. value)
			end)
			signal:fire(1)
			first:disconnect()
			signal:fire(2)
			expect(calls).toEqual({ "a1", "once1" })
			expect(signal:listenerCount()).toBe(0)
		end)

		t.it("isolates listener errors", function()
			local errors = {}
			local signal = Signal.new(function(err)
				table.insert(errors, err)
			end)
			local reached = false
			signal:connect(function()
				error("bad listener")
			end)
			signal:connect(function()
				reached = true
			end)
			signal:fire()
			expect(reached).toBe(true)
			expect(#errors).toBe(1)
		end)
	end)

	t.describe("Backoff", function()
		t.it("grows exponentially up to the cap with full jitter", function()
			local options = { baseDelaySeconds = 0.5, maxDelaySeconds = 4 }
			expect(Backoff.ceiling(1, options)).toBe(0.5)
			expect(Backoff.ceiling(3, options)).toBe(2)
			expect(Backoff.ceiling(10, options)).toBe(4)
			local half = {
				baseDelaySeconds = 1,
				maxDelaySeconds = 8,
				random = function()
					return 0.5
				end,
			}
			expect(Backoff.delay(2, half)).toBe(1)
			expect(function()
				Backoff.ceiling(0, options)
			end).toThrow("positive integer")
		end)
	end)

	t.describe("DeepFreeze", function()
		t.it("freezes nested tables", function()
			local value = DeepFreeze({ a = { b = 1 } })
			expect(table.isfrozen(value)).toBe(true)
			expect(table.isfrozen(value.a)).toBe(true)
			expect(function()
				value.a.b = 2
			end).toThrow()
		end)
	end)
end
