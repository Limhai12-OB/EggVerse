-- Design tokens (design/tokens/eggverse.tokens.json, Prompt 05): structure, references, contrast
-- and accessibility rules from docs/03-experience/UI_DESIGN_SYSTEM.md. Pure data checks; no Roblox APIs.
return function(t, _shim)
	local fs = require("@lune/fs")
	local serde = require("@lune/serde")
	local expect = t.expect

	local TOKENS_PATH = "design/tokens/eggverse.tokens.json"
	local tokens = serde.decode("json", fs.readFile(TOKENS_PATH))

	local function lookup(path: string): any
		local node = tokens
		for part in string.gmatch(path, "[^%.]+") do
			if type(node) ~= "table" then
				return nil
			end
			node = node[part]
		end
		return node
	end

	-- Resolves "{a.b.c}" references (depth-limited so a cycle fails instead of hanging).
	local function resolve(path: string, depth: number?): any
		local d = depth or 0
		assert(d < 10, "reference chain too deep (cycle?) at " .. path)
		local node = lookup(path)
		assert(node ~= nil, "missing token " .. path)
		local value = if type(node) == "table" and node["$value"] ~= nil then node["$value"] else node
		if type(value) == "string" then
			local ref = string.match(value, "^{(.+)}$")
			if ref then
				return resolve(ref, d + 1)
			end
		end
		return value
	end

	local function channel(hex: string, i: number): number
		local c = tonumber(string.sub(hex, i, i + 1), 16) / 255
		return if c <= 0.03928 then c / 12.92 else ((c + 0.055) / 1.055) ^ 2.4
	end

	local function luminance(hex: string): number
		local h = string.gsub(hex, "#", "")
		return 0.2126 * channel(h, 1) + 0.7152 * channel(h, 3) + 0.0722 * channel(h, 5)
	end

	local function contrast(a: string, b: string): number
		local la, lb = luminance(a), luminance(b)
		if la < lb then
			la, lb = lb, la
		end
		return (la + 0.05) / (lb + 0.05)
	end

	local function isHex(value: any): boolean
		return type(value) == "string" and string.match(value, "^#%x%x%x%x%x%x$") ~= nil
	end

	-- Visits every token ({ $value = ... }) and calls fn(path, token).
	local function eachToken(node: any, prefix: string, fn: (string, any) -> ())
		if type(node) ~= "table" then
			return
		end
		if node["$value"] ~= nil then
			fn(prefix, node)
			return
		end
		for key, child in node do
			if string.sub(key, 1, 1) ~= "$" then
				eachToken(child, if prefix == "" then key else prefix .. "." .. key, fn)
			end
		end
	end

	t.describe("design tokens: structure", function()
		t.it("has metadata with a version", function()
			expect(type(tokens.meta)).toBe("table")
			expect(type(resolve("meta.version"))).toBe("string")
		end)

		t.it("every colour token resolves to a #RRGGBB hex", function()
			local bad = {}
			for _, group in { "palette", "color", "element", "rarity" } do
				eachToken(tokens[group], group, function(path, token)
					if token["$type"] == "color" and not isHex(resolve(path)) then
						table.insert(bad, path)
					end
				end)
			end
			expect(bad).toEqual({})
		end)

		t.it("every {reference} points at an existing token", function()
			local broken = {}
			eachToken(tokens, "", function(path, token)
				local value = token["$value"]
				local refs = if type(value) == "table" then value else { value }
				for _, v in refs do
					local ref = if type(v) == "string" then string.match(v, "^{(.+)}$") else nil
					if ref and lookup(ref) == nil then
						table.insert(broken, path .. " -> " .. ref)
					end
				end
			end)
			expect(broken).toEqual({})
		end)
	end)

	t.describe("design tokens: contrast (WCAG 2.1 AA)", function()
		local TEXT_PAIRS = {
			{ "color.text.primary", "color.surface.panel" },
			{ "color.text.muted", "color.surface.panel" },
			{ "color.text.muted", "color.surface.raised" },
			{ "color.text.link", "color.surface.panel" },
			{ "color.action.primary.text", "color.action.primary.bg" },
			{ "color.action.primary.text", "color.action.primary.bgPressed" },
			{ "color.action.secondary.text", "color.action.secondary.bg" },
			{ "color.action.reward.text", "color.action.reward.bg" },
			{ "color.surface.hudText", "color.surface.hud" },
			{ "color.status.success", "color.surface.panel" },
			{ "color.status.warning", "color.surface.panel" },
			{ "color.status.error", "color.surface.panel" },
			{ "color.status.info", "color.surface.panel" },
			{ "color.currency.coinInk", "color.surface.panel" },
			{ "color.progress.xpInk", "color.surface.panel" },
			{ "color.progress.discoveryInk", "color.surface.panel" },
		}

		t.it("text pairs reach at least 4.5 : 1", function()
			local failing = {}
			for _, pair in TEXT_PAIRS do
				local ratio = contrast(resolve(pair[1]), resolve(pair[2]))
				if ratio < 4.5 then
					table.insert(failing, string.format("%s on %s = %.2f", pair[1], pair[2], ratio))
				end
			end
			expect(failing).toEqual({})
		end)

		t.it("every element and rarity ink is readable on panels", function()
			local failing = {}
			for _, group in { "element", "rarity" } do
				for name, entry in tokens[group] do
					if string.sub(name, 1, 1) ~= "$" and type(entry) == "table" then
						local ratio = contrast(resolve(group .. "." .. name .. ".ink"), resolve("color.surface.panel"))
						if ratio < 4.5 then
							table.insert(failing, string.format("%s.%s = %.2f", group, name, ratio))
						end
					end
				end
			end
			expect(failing).toEqual({})
		end)

		t.it("the contrast helper matches known WCAG values", function()
			expect(contrast("#000000", "#FFFFFF")).toBeCloseTo(21, 0.01)
			-- Documented reason forest.600 (not 500) carries white button text.
			expect(contrast("#FFFFFF", "#438B59") < 4.5).toBe(true)
		end)
	end)

	t.describe("design tokens: never colour alone", function()
		t.it("five rarity tiers, each with a distinct shape and tier number", function()
			local shapes, tiers, count = {}, {}, 0
			for name, entry in tokens.rarity do
				if string.sub(name, 1, 1) ~= "$" and type(entry) == "table" then
					count += 1
					local shape = resolve("rarity." .. name .. ".shape")
					local tier = resolve("rarity." .. name .. ".tier")
					expect(type(shape)).toBe("string")
					expect(shapes[shape]).toBeNil()
					expect(tiers[tier]).toBeNil()
					shapes[shape] = true
					tiers[tier] = true
				end
			end
			expect(count).toBe(5)
		end)

		t.it("ten elements, each with fill, ink and icon", function()
			local count = 0
			for name, entry in tokens.element do
				if string.sub(name, 1, 1) ~= "$" and type(entry) == "table" then
					count += 1
					expect(isHex(resolve("element." .. name .. ".fill"))).toBe(true)
					expect(type(resolve("element." .. name .. ".icon"))).toBe("string")
				end
			end
			expect(count).toBe(10)
		end)

		t.it("element fills match the live Theme.luau colours", function()
			local theme = fs.readFile("src/client/UI/Theme.luau")
			for _, name in { "Nature", "Fire", "Water" } do
				local hex = resolve("element." .. name .. ".fill")
				expect(string.find(theme, name .. ' = Color3.fromHex("' .. hex .. '")', 1, true) ~= nil).toBe(true)
			end
		end)
	end)

	t.describe("design tokens: size and type minimums (UX-R)", function()
		t.it("touch targets are at least 44 (primary 56)", function()
			expect(resolve("size.touchMin") >= 44).toBe(true)
			expect(resolve("size.touchPrimary") >= 56).toBe(true)
		end)

		t.it("body text is at least 18 px", function()
			expect(resolve("typography.style.body").fontSize >= 18).toBe(true)
			expect(resolve("typography.style.bodyLarge").fontSize >= 18).toBe(true)
		end)
	end)
end
