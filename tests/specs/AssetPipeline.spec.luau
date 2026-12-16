-- Blender asset pipeline <-> runtime AssetManifest consistency (Prompt 06).
-- Reads assets/blender/manifests/*.asset.json (docs/08-art-production/ASSET_VALIDATION.md) and checks
-- them against src/shared/Content/AssetManifest.luau. The full validator is Python
-- (assets/blender/scripts/evtool.py validate); this spec guards the runtime contract only.
return function(t, shim)
	local fs = require("@lune/fs")
	local serde = require("@lune/serde")
	local expect = t.expect
	local AssetManifest = shim.module("ReplicatedStorage/Shared/Content/AssetManifest")

	local DIR = "assets/blender/manifests"
	local FOLDER_FOR_CATEGORY = {
		["creature-small"] = "Creatures",
		["creature-large"] = "Creatures",
		egg = "Eggs",
		cosmetic = "Cosmetics",
	}
	local ALIASES = { RootAttachment = "Aura", OverheadAttachment = "Overhead", MouthAttachment = "Mouth" }

	local manifests = {}
	for _, name in fs.readDir(DIR) do
		if string.match(name, "%.asset%.json$") then
			local data = serde.decode("json", fs.readFile(DIR .. "/" .. name))
			manifests[data.id] = data
		end
	end

	local runtime = {}
	for _, group in { AssetManifest.creatures, AssetManifest.eggs, AssetManifest.cosmetics } do
		for contentId, asset in group do
			runtime[contentId] = asset
		end
	end

	t.describe("Blender asset pipeline manifests", function()
		t.it("the prototype assets exist and every file name matches its id", function()
			expect(manifests["DEV-CAL-001"]).toBeTruthy()
			expect(manifests["EGG-MEADOW"]).toBeTruthy()
			expect(manifests["CRT-001_S1"]).toBeTruthy()
			for id, data in manifests do
				expect(fs.isFile(DIR .. "/" .. id .. ".asset.json")).toBe(true)
				expect(data.schemaVersion).toBe(1)
			end
		end)

		t.it("every runtime pipelineId points at a manifest with the same model name, height and folder", function()
			local linked = 0
			for _, asset in runtime do
				if asset.pipelineId then
					linked += 1
					local data = manifests[asset.pipelineId]
					expect(data).toBeTruthy()
					expect(data.modelName).toBe(asset.modelName)
					expect(data.dimensions.targetHeightStuds).toBeCloseTo(asset.heightStuds, 1e-6)
					expect(FOLDER_FOR_CATEGORY[data.category]).toBe(asset.folder)
				end
			end
			expect(linked >= 2).toBe(true)
		end)

		t.it("every production manifest is used by the runtime; dev-only assets never are", function()
			local used = {}
			for _, asset in runtime do
				if asset.pipelineId then
					used[asset.pipelineId] = true
				end
			end
			for id, data in manifests do
				if data.devOnly or string.match(id, "^DEV%-") then
					expect(used[id]).toBeNil()
				else
					expect(used[id]).toBe(true)
				end
			end
		end)

		t.it("creature attachment aliases match the runtime offsets (D-056)", function()
			for _, data in manifests do
				if string.match(data.category, "^creature") then
					for _, att in data.attachments do
						local alias = ALIASES[att.name]
						if alias then
							local offset = AssetManifest.ATTACHMENT_OFFSETS[alias]
							expect(offset).toBeTruthy()
							for axis = 1, 3 do
								expect(att.position[axis]).toBeCloseTo(offset[axis], 1e-3)
							end
						end
					end
				end
			end
			for _, name in AssetManifest.CREATURE_ATTACHMENTS do
				expect(AssetManifest.ATTACHMENT_OFFSETS[name]).toBeTruthy()
			end
		end)

		t.it("no Roblox asset id is invented: ids are null until an owner-authorised upload is recorded", function()
			for _, data in manifests do
				local id = data.roblox.modelAssetId
				if id ~= nil then
					expect(string.match(id, "^%d+$") ~= nil).toBe(true)
					expect(data.roblox.uploadedBy ~= nil).toBe(true)
				end
			end
			-- Importer-created ids (D-073) are numeric and carry provenance.
			for _, data in manifests do
				for _, group in
					{
						data.roblox.meshAssetIds or {},
						data.roblox.textureAssetIds or {},
						data.roblox.animationAssetIds or {},
					}
				do
					for _, value in group do
						expect(string.match(value, "^%d+$") ~= nil).toBe(true)
						expect(data.roblox.uploadedBy ~= nil and data.roblox.uploadedOn ~= nil).toBe(true)
					end
				end
			end
			-- A runtime entry may be Imported only once an upload is recorded in its pipeline manifest.
			for _, asset in runtime do
				if asset.source == "Imported" then
					expect(asset.pipelineId).toBeTruthy()
					local rb = manifests[asset.pipelineId].roblox
					expect(rb.modelAssetId ~= nil or next(rb.meshAssetIds or {}) ~= nil).toBe(true)
				end
			end
			-- Runtime clip ids must be exactly the owner uploads recorded in the pipeline manifest.
			for _, asset in runtime do
				for slot, contentId in asset.animations do
					expect(asset.pipelineId).toBeTruthy()
					local recorded = (manifests[asset.pipelineId].roblox.animationAssetIds or {})[slot]
					expect(recorded).toBeTruthy()
					expect(contentId).toBe("rbxassetid://" .. tostring(recorded))
				end
			end
		end)

		t.it("every declared export, texture and source file is in the repository", function()
			for _, data in manifests do
				expect(fs.isFile(data.source.generator)).toBe(true)
				expect(fs.isFile(data.source.blend)).toBe(true)
				for _, export in data.exports do
					expect(fs.isFile(export.path)).toBe(true)
				end
				for _, texture in data.textures do
					expect(fs.isFile(texture.path)).toBe(true)
				end
			end
		end)
	end)
end
