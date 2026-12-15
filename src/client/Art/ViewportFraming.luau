--!strict
--[[
	ViewportFraming — fits a ViewportFrame camera to whatever models it shows, so imported assets
	(whose proportions differ from the procedural ones) are never cropped (Prompt 06.2).

	Bounds are measured from the visible BaseParts (Transparency < 1) of the given container, using
	each part's oriented box; invisible helpers such as the `Root` pivot part are ignored. The camera
	keeps its current viewing direction and moves along it until the bounding sphere fits the
	smaller of the vertical / horizontal fields of view.
]]

local ViewportFraming = {}

export type Bounds = { min: Vector3, max: Vector3 }

-- Axis-aligned world bounds of the visible parts under `container` (nil when nothing is visible).
function ViewportFraming.bounds(container: Instance): Bounds?
	local lo: Vector3? = nil
	local hi: Vector3? = nil
	for _, part in container:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 1 then
			local half = part.Size / 2
			local cf = part.CFrame
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local corner = cf:PointToWorldSpace(Vector3.new(half.X * sx, half.Y * sy, half.Z * sz))
						lo = if lo then lo:Min(corner) else corner
						hi = if hi then hi:Max(corner) else corner
					end
				end
			end
		end
	end
	if lo == nil or hi == nil then
		return nil
	end
	return { min = lo, max = hi }
end

-- Camera distance that fits a sphere of `radius` (pure; unit-tested).
function ViewportFraming.distanceFor(
	radius: number,
	verticalFovDegrees: number,
	aspect: number,
	padding: number
): number
	local vertical = math.rad(verticalFovDegrees) / 2
	local horizontal = math.atan(math.tan(vertical) * math.max(aspect, 1e-3))
	local half = math.min(vertical, horizontal)
	return (radius * padding) / math.sin(half)
end

-- Re-aims `camera` (keeping its direction) so the visible contents of `container` fit the frame.
-- `aspect` = width / height of the ViewportFrame; `padding` > 1 leaves room for wobble/sway.
function ViewportFraming.fit(camera: Camera, container: Instance, aspect: number, padding: number?): boolean
	local bounds = ViewportFraming.bounds(container)
	if bounds == nil then
		return false
	end
	local centre = (bounds.min + bounds.max) / 2
	local radius = (bounds.max - bounds.min).Magnitude / 2
	local direction = camera.CFrame.LookVector
	local distance = ViewportFraming.distanceFor(radius, camera.FieldOfView, aspect, padding or 1.08)
	camera.CFrame = CFrame.lookAt(centre - direction * distance, centre)
	return true
end

-- True when the container shows an imported (Blender) model (AssetResolver tags AssetSource).
function ViewportFraming.hasImported(container: Instance): boolean
	if container:IsA("Model") and container:GetAttribute("AssetSource") == "Imported" then
		return true
	end
	for _, child in container:GetDescendants() do
		if child:IsA("Model") and child:GetAttribute("AssetSource") == "Imported" then
			return true
		end
	end
	return false
end

-- Fits only when an imported model is shown: the hand-tuned procedural framing stays unchanged.
function ViewportFraming.fitImported(camera: Camera, container: Instance, aspect: number, padding: number?): boolean
	if not ViewportFraming.hasImported(container) then
		return false
	end
	return ViewportFraming.fit(camera, container, aspect, padding)
end

return ViewportFraming
