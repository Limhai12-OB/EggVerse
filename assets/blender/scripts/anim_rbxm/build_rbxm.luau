--[[
	Step 2 of the Studio-free animation source build (Prompt 06.2, D-080).
	Reads glb_clips.py JSON and writes one looping KeyframeSequence .rbxm per clip:
		lune run assets/blender/scripts/anim_rbxm/build_rbxm.luau <clips.json> <out_dir>
	Pose tree: a top "SM_<mesh>" pose (the MeshPart that owns the bones) -> bone hierarchy.
	Pose.CFrame = rest⁻¹ · animated (local bone space), linear easing, 30 fps keyframes.
	Optional data.meta[clip] = { loop, priority, markers = { Name = frame (1-based) } } for one-shot
	clips; without it a clip loops at Core priority (how the published Idle/Walk were built).
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local Instance, CFrame, Enum = roblox.Instance, roblox.CFrame, roblox.Enum
local data = serde.decode("json", fs.readFile(process.args[1]))
local outDir = process.args[2]
local meshPose = process.args[3] or "SM_Sproutling"

local rest = {}
for _, b in data.bones do
	rest[b.name] = CFrame.new(b.p[1], b.p[2], b.p[3], b.q[1], b.q[2], b.q[3], b.q[4])
end
for name, clip in data.anims do
	local ks = Instance.new("KeyframeSequence")
	ks.Name = name
	local meta = (data.meta or {})[name] or {}
	ks.Loop = if meta.loop == nil then true else meta.loop
	ks.Priority = if meta.priority then (Enum.AnimationPriority :: any)[meta.priority] else Enum.AnimationPriority.Core
	for f = 0, clip.frames - 1 do
		local kf = Instance.new("Keyframe")
		kf.Name = "Keyframe"
		kf.Time = f / 30
		local top = Instance.new("Pose")
		top.Name = meshPose
		top.Parent = kf
		local poses = {}
		for _, b in data.bones do
			local d = clip.bones[b.name]
			local o = f * 7
			local anim = CFrame.new(d[o + 1], d[o + 2], d[o + 3], d[o + 4], d[o + 5], d[o + 6], d[o + 7])
			local p = Instance.new("Pose")
			p.Name = b.name
			p.CFrame = rest[b.name]:Inverse() * anim
			p.EasingStyle = Enum.PoseEasingStyle.Linear
			p.EasingDirection = Enum.PoseEasingDirection.In
			p.Parent = if b.parent == "" then top else poses[b.parent]
			poses[b.name] = p
		end
		for markerName, frame in meta.markers or {} do
			if frame - 1 == f then
				local marker = Instance.new("KeyframeMarker")
				marker.Name = markerName
				marker.Parent = kf
			end
		end
		kf.Parent = ks
	end
	local path = `{outDir}/{name}.rbxm`
	fs.writeFile(path, roblox.serializeModel({ ks }))
	print(path, clip.frames, "keyframes")
end
