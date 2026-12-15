return function(t, shim)
	local BootGate = shim.module("ServerScriptService/Server/BootGate")
	local ContentValidator = shim.module("ReplicatedStorage/Shared/Content/ContentValidator")
	local expect = t.expect

	local function realBundle()
		return {
			creatures = shim.module("ReplicatedStorage/Shared/Content/Creatures"),
			abilities = shim.module("ReplicatedStorage/Shared/Content/Abilities"),
			eggs = shim.module("ReplicatedStorage/Shared/Content/Eggs"),
			world = shim.module("ReplicatedStorage/Shared/Content/World"),
			quests = shim.module("ReplicatedStorage/Shared/Content/Quests"),
		}
	end

	t.describe("BootGate.checkContent", function()
		t.it("passes the real MVP content", function()
			local verdict = BootGate.checkContent(ContentValidator.validate, realBundle())
			expect(verdict.ok).toBe(true)
			expect(#verdict.problems).toBe(0)
		end)

		t.it("fails when the validator reports problems", function()
			local bundle = realBundle()
			-- Break a critical rule without mutating frozen content: drop all species.
			bundle.creatures = { list = {}, attributeBudget = bundle.creatures.attributeBudget }
			local verdict = BootGate.checkContent(ContentValidator.validate, bundle)
			expect(verdict.ok).toBe(false)
			expect(#verdict.problems > 0).toBe(true)
		end)

		t.it("fails (does not throw) when the validator crashes", function()
			local verdict = BootGate.checkContent(function(): { string }
				error("boom")
			end, nil)
			expect(verdict.ok).toBe(false)
			expect(verdict.problems[1]).toContain("crashed")
		end)

		t.it("fails when the validator returns a non-table", function()
			local verdict = BootGate.checkContent(function(): any
				return "nope"
			end, nil)
			expect(verdict.ok).toBe(false)
		end)
	end)

	t.describe("BootGate.checkLifecycle", function()
		t.it("is ready when every service initialized and started", function()
			local verdict = BootGate.checkLifecycle({
				order = { "A", "B" },
				initialized = { "A", "B" },
				startFailures = {},
			})
			expect(verdict.ok).toBe(true)
		end)

		t.it("is not ready when any start failed", function()
			local verdict = BootGate.checkLifecycle({
				order = { "A", "B" },
				initialized = { "A", "B" },
				startFailures = { B = "kaput" },
			})
			expect(verdict.ok).toBe(false)
			expect(verdict.problems[1]).toContain("'B'")
		end)

		t.it("is not ready when initialization was incomplete", function()
			local verdict = BootGate.checkLifecycle({ order = { "A", "B" }, initialized = { "A" }, startFailures = {} })
			expect(verdict.ok).toBe(false)
		end)
	end)

	t.describe("BootGate.summarize", function()
		t.it("limits the listed problems and counts the rest", function()
			local message = BootGate.summarize("Content validation", {
				ok = false,
				problems = { "a", "b", "c", "d", "e" },
			}, 2)
			expect(message).toBe("Content validation failed (5 problem(s)): a; b (+3 more)")
		end)
	end)
end
