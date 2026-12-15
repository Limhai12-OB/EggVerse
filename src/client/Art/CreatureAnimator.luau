--!strict
--[[
	CreatureAnimator — plays a creature model's imported animation clips (Idle / Walk) through the
	Animator on its AnimationController (docs/08-art-production/RIGGING_ANIMATION_GUIDE.md,
	ROBLOX_ASSET_IMPORT.md §6).

	Clips come from AssetManifest `animations` (slot -> rbxassetid://…, recorded only after an
	owner-authorised upload). Models without an AnimationController, or entries without clips, get
	an inert handle (`animated = false`) and callers keep their procedural bob/hop, so procedural
	fallback models behave exactly as before.

	Transitions: Idle <-> Walk with a short cross-fade. Reduced motion never plays Walk (Idle only).
	Presentation only: no gameplay state is read or written here.
]]

local CreatureAnimator = {}

local FADE_SECONDS = 0.2
local IDLE = "Idle"
local WALK = "Walk"

export type Handle = {
	animated: boolean,
	slot: string?,
	setMoving: (self: Handle, moving: boolean, reducedMotion: boolean) -> (),
	destroy: (self: Handle) -> (),
}

-- Pure transition rule (unit-tested): which slot should play, given what is loaded.
function CreatureAnimator.nextSlot(moving: boolean, reducedMotion: boolean, available: { [string]: boolean }): string?
	if moving and not reducedMotion and available[WALK] then
		return WALK
	end
	if available[IDLE] then
		return IDLE
	end
	return nil
end

local function findAnimator(model: Model): Animator?
	local controller = model:FindFirstChildWhichIsA("AnimationController")
	if controller == nil then
		return nil
	end
	local animator = controller:FindFirstChildOfClass("Animator")
	if animator == nil then
		local created = Instance.new("Animator")
		created.Parent = controller
		animator = created
	end
	return animator
end

-- Loads the model's clips. `clips` is the AssetManifest `animations` table (slot -> content id).
function CreatureAnimator.attach(model: Model, clips: { [string]: string }): Handle
	local tracks: { [string]: AnimationTrack } = {}
	local animator = if next(clips) ~= nil then findAnimator(model) else nil
	if animator then
		for _, slot in { IDLE, WALK } do
			local id = clips[slot]
			if type(id) == "string" and id ~= "" then
				local animation = Instance.new("Animation")
				animation.Name = slot
				animation.AnimationId = id
				local ok, track = pcall(function()
					return (animator :: Animator):LoadAnimation(animation)
				end)
				if ok and track then
					track.Looped = true
					track.Priority = if slot == WALK
						then Enum.AnimationPriority.Movement
						else Enum.AnimationPriority.Idle
					tracks[slot] = track
				else
					warn(string.format("[EggVerse] animation %s (%s) could not be loaded on %s", slot, id, model.Name))
				end
			end
		end
	end
	local available: { [string]: boolean } = {}
	for slot in tracks do
		available[slot] = true
	end

	local handle = {} :: Handle
	handle.animated = available[IDLE] == true
	handle.slot = nil

	function handle.setMoving(self: Handle, moving: boolean, reducedMotion: boolean)
		local target = CreatureAnimator.nextSlot(moving, reducedMotion, available)
		if target == self.slot then
			return
		end
		if self.slot and tracks[self.slot] then
			tracks[self.slot]:Stop(FADE_SECONDS)
		end
		if target then
			tracks[target]:Play(FADE_SECONDS)
		end
		self.slot = target
	end

	function handle.destroy(self: Handle)
		for _, track in tracks do
			track:Stop(0)
			track:Destroy()
		end
		table.clear(tracks)
		table.clear(available)
		self.animated = false
		self.slot = nil
	end

	return handle
end

return CreatureAnimator
