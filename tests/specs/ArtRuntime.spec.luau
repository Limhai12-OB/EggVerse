-- Pure parts of the imported-asset presentation layer (Prompt 06.2): animation slot transitions and
-- viewport camera fitting. Engine-dependent behaviour is verified in Studio (ROBLOX_ASSET_IMPORT §5).
return function(t, shim)
	local expect = t.expect
	local CreatureAnimator = shim.module("StarterPlayer/StarterPlayerScripts/Client/Art/CreatureAnimator")
	local ViewportFraming = shim.module("StarterPlayer/StarterPlayerScripts/Client/Art/ViewportFraming")

	t.describe("CreatureAnimator.nextSlot", function()
		local both = { Idle = true, Walk = true }
		t.it("walks while moving and idles at rest", function()
			expect(CreatureAnimator.nextSlot(true, false, both)).toBe("Walk")
			expect(CreatureAnimator.nextSlot(false, false, both)).toBe("Idle")
		end)
		t.it("reduced motion never plays Walk", function()
			expect(CreatureAnimator.nextSlot(true, true, both)).toBe("Idle")
		end)
		t.it("falls back to Idle without a Walk clip and to nothing without clips", function()
			expect(CreatureAnimator.nextSlot(true, false, { Idle = true })).toBe("Idle")
			expect(CreatureAnimator.nextSlot(true, false, {})).toBeNil()
			expect(CreatureAnimator.nextSlot(false, false, { Walk = true })).toBeNil()
		end)
	end)

	t.describe("ViewportFraming.distanceFor", function()
		t.it("fits a sphere to the vertical field of view in wide frames", function()
			-- radius 1, 40° vertical fov, wide aspect: d = 1 / sin(20°)
			expect(ViewportFraming.distanceFor(1, 40, 2, 1)).toBeCloseTo(1 / math.sin(math.rad(20)), 1e-6)
		end)
		t.it("uses the horizontal field of view in tall frames and scales with radius and padding", function()
			local tall = ViewportFraming.distanceFor(1, 40, 0.5, 1)
			expect(tall > ViewportFraming.distanceFor(1, 40, 1, 1)).toBe(true)
			expect(ViewportFraming.distanceFor(2, 40, 1, 1.1)).toBeCloseTo(
				ViewportFraming.distanceFor(1, 40, 1, 1) * 2.2,
				1e-6
			)
		end)
	end)
end
