--!strict
--[[
	AssetResolver — finds and prepares imported (Blender) models for AssetManifest entries
	(docs/06-architecture/ASSET_PIPELINE.md §8, docs/08-art-production/ROBLOX_ASSET_IMPORT.md).

	Resolution order used by the builders (CreatureModels, EggModels):
	  1. AssetManifest entry with source = "Imported" AND a valid Studio template at
	     ReplicatedStorage.EggVerseAssets.<folder>.<modelName> (a Model with a BasePart "Root")
	  2. otherwise the procedural original in src/client/Art
	  3. otherwise a neutral placeholder.
	A missing or malformed template never breaks gameplay: it logs one warning and falls back.
	Presentation only: gameplay, ownership and persistence never read these models.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AssetManifest = require(ReplicatedStorage.Shared.Content.AssetManifest)

type ModelAsset = AssetManifest.ModelAsset

local AssetResolver = {}

local warned: { [string]: boolean } = {}

local function warnOnce(asset: ModelAsset, reason: string)
	if warned[asset.assetKey] then
		return
	end
	warned[asset.assetKey] = true
	warn(
		string.format(
			"[EggVerse] imported asset %s (%s/%s) %s; using the procedural fallback",
			asset.assetKey,
			asset.folder,
			asset.modelName,
			reason
		)
	)
end

-- The Studio template for an Imported entry, or nil (procedural entry, missing or malformed).
function AssetResolver.template(asset: ModelAsset): Model?
	if asset.source ~= "Imported" then
		return nil
	end
	local assets = ReplicatedStorage:FindFirstChild(AssetManifest.ASSET_ROOT)
	local folder = if assets then assets:FindFirstChild(asset.folder) else nil
	local template = if folder then folder:FindFirstChild(asset.modelName) else nil
	if template == nil or not template:IsA("Model") then
		warnOnce(asset, "is missing")
		return nil
	end
	local root = template:FindFirstChild(AssetManifest.ROOT_PART_NAME)
	if root == nil or not root:IsA("BasePart") then
		warnOnce(asset, "has no BasePart named " .. AssetManifest.ROOT_PART_NAME)
		return nil
	end
	return template
end

-- Clones the template and applies the shared conventions: Root is the PrimaryPart and pivot
-- (placed at the origin), every part is a non-physical client visual, and the named attachments
-- exist on Root (created from AssetManifest.ATTACHMENT_OFFSETS when the import lacks them).
function AssetResolver.instantiate(asset: ModelAsset, attachments: { string }?): Model?
	local template = AssetResolver.template(asset)
	if template == nil then
		return nil
	end
	local model = template:Clone()
	local root = model:FindFirstChild(AssetManifest.ROOT_PART_NAME) :: BasePart
	model.PrimaryPart = root
	root.Transparency = 1
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
			descendant.Massless = true
		end
	end
	local names: { string } = attachments or {}
	for _, name in names do
		if root:FindFirstChild(name) == nil then
			local offset = AssetManifest.ATTACHMENT_OFFSETS[name]
			local attachment = Instance.new("Attachment")
			attachment.Name = name
			attachment.Position = if offset then Vector3.new(offset[1], offset[2], offset[3]) else Vector3.zero
			attachment.Parent = root
		end
	end
	model:PivotTo(CFrame.identity)
	model:SetAttribute("AssetKey", asset.assetKey)
	model:SetAttribute("AssetSource", "Imported")
	return model
end

return AssetResolver
