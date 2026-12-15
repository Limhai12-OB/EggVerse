--!strict
--[[
	Sfx — short 2D feedback sounds by slot name (AssetManifest.sounds).

	Uses the Audio API (AudioPlayer -> Wire -> AudioDeviceOutput; Roblox best practice for new
	audio). If the Audio API is unavailable it falls back to SoundService:PlayLocalSound. Slots
	currently point at Roblox built-in engine sounds as placeholders (no third-party uploads);
	original audio replaces them by editing AssetManifest only (D-047).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local AssetManifest = require(ReplicatedStorage.Shared.Content.AssetManifest)

local Sfx = {}

local players: { [string]: AudioPlayer } = {}
local fallbacks: { [string]: Sound } = {}
local output: AudioDeviceOutput? = nil
local useAudioApi = true

local function container(): Folder
	local existing = SoundService:FindFirstChild("EggVerseSfx")
	if existing and existing:IsA("Folder") then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = "EggVerseSfx"
	folder.Parent = SoundService
	return folder
end

local function ensureOutput(): AudioDeviceOutput
	if output == nil then
		local created = Instance.new("AudioDeviceOutput")
		created.Name = "Output"
		created.Parent = container()
		output = created
	end
	return output :: AudioDeviceOutput
end

local function audioPlayer(slot: string, spec: AssetManifest.SoundAsset): AudioPlayer
	local existing = players[slot]
	if existing then
		return existing
	end
	local player = Instance.new("AudioPlayer")
	player.Name = slot
	player.Asset = spec.asset
	player.Volume = spec.volume
	player.PlaybackSpeed = spec.speed
	player.Parent = container()
	local wire = Instance.new("Wire")
	wire.SourceInstance = player
	wire.TargetInstance = ensureOutput()
	wire.Parent = player
	players[slot] = player
	return player
end

local function fallbackSound(slot: string, spec: AssetManifest.SoundAsset): Sound
	local existing = fallbacks[slot]
	if existing then
		return existing
	end
	local sound = Instance.new("Sound")
	sound.Name = slot
	sound.SoundId = spec.asset
	sound.Volume = spec.volume
	sound.PlaybackSpeed = spec.speed
	sound.Parent = container()
	fallbacks[slot] = sound
	return sound
end

function Sfx.play(slot: string)
	local spec = AssetManifest.sounds[slot]
	if spec == nil or spec.asset == "" then
		return
	end
	if useAudioApi then
		local ok = pcall(function()
			local player = audioPlayer(slot, spec)
			player.TimePosition = 0
			player:Play()
		end)
		if ok then
			return
		end
		useAudioApi = false
	end
	pcall(function()
		SoundService:PlayLocalSound(fallbackSound(slot, spec))
	end)
end

-- Creates every slot up front so the first play is not delayed by loading.
function Sfx.preload()
	for slot, spec in AssetManifest.sounds do
		pcall(audioPlayer, slot, spec)
	end
end

return Sfx
