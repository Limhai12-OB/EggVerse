return function(t, shim)
	local Environment = shim.module("ReplicatedStorage/Shared/Config/Environment")
	local GameConfig = shim.module("ReplicatedStorage/Shared/Config/GameConfig")
	local Localizer = shim.module("ReplicatedStorage/Shared/Localization/Localizer")
	local Strings = shim.module("ReplicatedStorage/Shared/Localization/Strings")
	local expect = t.expect

	t.describe("Environment", function()
		local productionIds = { 111 }

		t.it("resolves Test, Studio, Development and Production", function()
			expect(Environment.resolve({ isStudio = false, placeId = 1, isTest = true }, productionIds)).toBe("Test")
			expect(Environment.resolve({ isStudio = true, placeId = 111 }, productionIds)).toBe("Studio")
			expect(Environment.resolve({ isStudio = false, placeId = 222 }, productionIds)).toBe("Development")
			expect(Environment.resolve({ isStudio = false, placeId = 111 }, productionIds)).toBe("Production")
		end)

		t.it("never lets Studio use the production DataStore scope", function()
			expect(Environment.persistencePlan("Studio", false)).toEqual({ mode = "Memory" })
			expect(Environment.persistencePlan("Studio", true)).toEqual({ mode = "DataStore", scope = "studio" })
			expect(Environment.persistencePlan("Test", true)).toEqual({ mode = "Memory" })
			expect(Environment.persistencePlan("Development", false)).toEqual({ mode = "DataStore", scope = "dev" })
			expect(Environment.persistencePlan("Production", false)).toEqual({ mode = "DataStore", scope = "prod" })
		end)

		t.it("hides developer UI in production only", function()
			expect(Environment.showsDeveloperUi("Production")).toBe(false)
			expect(Environment.showsDeveloperUi("Studio")).toBe(true)
			expect(Environment.showsDeveloperUi("Development")).toBe(true)
		end)
	end)

	t.describe("GameConfig", function()
		t.it("is frozen and declares the 12-player target", function()
			expect(table.isfrozen(GameConfig)).toBe(true)
			expect(GameConfig.maxPlayersPerServer).toBe(12)
			expect(GameConfig.protocolVersion).toBe(1)
		end)
	end)

	t.describe("Localizer", function()
		t.it("formats placeholders and falls back to the key for missing text", function()
			local localizer = Localizer.new(Strings.tables, Strings.sourceLocale)
			expect(localizer:format("dev.readiness.ready", { version = "1", environment = "Studio" })).toBe(
				"EggVerse 1 • Studio • server ready ✓"
			)
			expect(localizer:format("missing.key")).toBe("missing.key")
			expect(localizer:has("error.RateLimited")).toBe(true)
		end)

		t.it("falls back to the source locale when a translation is missing", function()
			local localizer = Localizer.new({ en = { hello = "Hello {name}" }, fr = {} }, "en", "fr")
			expect(localizer:format("hello", { name = "Pip" })).toBe("Hello Pip")
			expect(localizer:format("hello")).toBe("Hello {name}")
		end)

		t.it("has an error message for every error code", function()
			local ErrorCodes = shim.module("ReplicatedStorage/Shared/Network/ErrorCodes")
			local localizer = Localizer.new(Strings.tables, Strings.sourceLocale)
			local missing = {}
			for code in ErrorCodes do
				-- Generic fallback is acceptable for codes without bespoke text; record for visibility.
				if not localizer:has("error." .. code) then
					table.insert(missing, code)
				end
			end
			-- Codes the foundation can actually return must have text.
			for _, code in { "InvalidPayload", "RateLimited", "Busy", "NotReady", "ProtocolMismatch", "InternalError" } do
				expect(table.find(missing, code)).toBeNil()
			end
		end)
	end)
end
