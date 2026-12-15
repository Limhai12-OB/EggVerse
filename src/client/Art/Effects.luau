--!strict
--[[
	Short, cheap client-side effects: ability bursts and the hatch sparkle. All effects clean
	themselves up. With reduced motion, effects are shorter and emit fewer particles.
]]

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Effects = {}

local VERB_COLORS: { [string]: { string } } = {
	Burn = { "#FF7A3D", "#FFD23F" },
	Grow = { "#5CC85C", "#B8F08A" },
	Soak = { "#3DA5FF", "#CDEBFF" },
}

local function anchor(position: Vector3): Part
	local p = Instance.new("Part")
	p.Name = "EffectAnchor"
	p.Size = Vector3.one * 0.2
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CFrame = CFrame.new(position)
	p.Parent = workspace
	return p
end

function Effects.burst(position: Vector3, colors: { string }, reducedMotion: boolean)
	local holder = anchor(position)
	local attachment = Instance.new("Attachment")
	attachment.Parent = holder
	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(Color3.fromHex(colors[1]), Color3.fromHex(colors[2] or colors[1]))
	emitter.LightEmission = 0.6
	emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0) })
	emitter.Lifetime = NumberRange.new(0.5, 1)
	emitter.Speed = NumberRange.new(6, 12)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Rate = 0
	emitter.Parent = attachment
	emitter:Emit(if reducedMotion then 12 else 40)
	Debris:AddItem(holder, 2)
end

-- Beam-like streak from the creature to the target, coloured by verb.
function Effects.ability(verb: string, from: Vector3, to: Vector3, reducedMotion: boolean)
	local colors = VERB_COLORS[verb] or { "#FFFFFF" }
	local distance = (to - from).Magnitude
	local streak = Instance.new("Part")
	streak.Name = "AbilityStreak"
	streak.Anchored = true
	streak.CanCollide = false
	streak.CanQuery = false
	streak.CanTouch = false
	streak.Material = Enum.Material.Neon
	streak.Color = Color3.fromHex(colors[1])
	streak.Size = Vector3.new(0.35, 0.35, distance)
	streak.CFrame = CFrame.lookAt(from, to) * CFrame.new(0, 0, -distance / 2)
	streak.Parent = workspace
	local tween = TweenService:Create(
		streak,
		TweenInfo.new(if reducedMotion then 0.2 else 0.45),
		{ Transparency = 1, Size = Vector3.new(0.05, 0.05, distance) }
	)
	tween:Play()
	Debris:AddItem(streak, 1)
	Effects.burst(to, colors, reducedMotion)
end

return Effects
