# EggVerse — Roblox Asset Import

| Field | Value |
|---|---|
| Document ID | EV-ART-012 |
| Version | 0.1.0 |
| Status | Active (Prompt 06). **No asset has been imported or uploaded.** |
| Last updated | 2026-12-15 |

## 1. Local Studio work vs cloud assets

| Path | Creates a Roblox cloud asset? | Who | Status |
|---|---|---|---|
| Studio **File → Import 3D** (3D Importer) | **Yes**: meshes, textures and animations are uploaded to the owner's account when inserted | Owner, in Studio | Not done |
| Open Cloud `POST /assets/v1/assets` via the Studio MCP `open_cloud_invoke` tool, then `insert_asset` | **Yes** (permanent; Open Cloud cannot delete assets) | Agent, **only** with explicit owner authorization, approved scopes (`asset:read`, `asset:write`) and creator account | Not done; not authorised |
| `AssetService:CreateEditableMesh` + `CreateMeshPartAsync` in Studio | No (runtime-only content, not saved with the place) | Agent (used for verification) | Done 2026-12-15, then removed |
| Rojo | No (code only; never models) | — | Unchanged |

An agent must never upload, publish or insert assets without the owner saying so explicitly for that action. It also must not invent the resulting asset ids.

## 2. What was verified without uploading (2026-12-15, EggVerse-dev.rbxl, Edit mode)

- **Geometry/orientation of our exports:** DEV-CAL-001's GLB (slab, mast, cap, arrow) was rebuilt in Studio with `EditableMesh` using the documented mapping (glTF → Roblox: negate X and Z). Result:
  - MeshPart size 3.9 × 3 × 1.9 studs, as expected without the letter glyphs;
  - the red mast is on +X;
  - the arrow points to −Z (front);
  - the green cap is on top;
  - faces render outward.

  The temporary folder `Workspace.EV_PipelineCheck_TEMP` was deleted, and the place was not saved.
- **Resolution path:** `AssetResolver` was exercised with a temporary Part-based stand-in template in `ReplicatedStorage.EggVerseAssets.Creatures`. It produced:
  - Root as PrimaryPart, pivot at the origin;
  - Aura (0, 1.1, 0), Overhead (0, 3, 0), Mouth (0, 1.3, −1.1) created;
  - parts anchored and non-colliding, Massless;
  - `AssetSource = Imported`.

  The procedural, missing and Root-less cases returned nil (fallback), each logging one warning. The temporary folder was deleted.
- **Not verified:** the 3D Importer's handling of our FBX/GLB (unit scale, any automatic yaw, embedded texture, skinned mesh + bones, animation import). These need §4.

## 3. Expected importer settings (to confirm in §4)

From create.roblox.com (*Blender* and *Export settings*, read 2026-12-15):
- 3D Importer: **World Forward = Front**, **World Up = Top**, **File Geometry → Scale Unit = Stud**.
- Our FBX uses Forward Z / Up Y / FBX Unit Scale, as the docs recommend.
- Roblox notes that glTF needs no extra scaling.
- Known importer quirks to watch:
  - GLB metres treated as studs (correct for us, because 1 Blender unit = 1 stud);
  - FBX centimetres (100× too big if the scale unit is wrong);
  - an arbitrary yaw;
  - grey materials when a texture is not embedded;
  - unanchored parts.

## 4. Calibration procedure (owner)

1. In Studio (EggVerse-dev.rbxl), **File → Import 3D** → `assets/blender/exports/DEV-CAL-001/EVCalibration.fbx`. Use World Forward Front, World Up Top, Scale Unit Stud, and set Anchored. Insert. *(This uploads a dev-only mesh to your account.)*
2. Select the MeshPart and record `Size` (expect **4, 3, 2**). Check:
   - looking along the part's `LookVector`, the "F" face is at the front;
   - the red mast is on the `RightVector` side;
   - the green cap is on top;
   - the bottom is flat at the part's lowest Y.
3. Repeat with `EVCalibration.glb`.
4. Record the results in this document (§5) and in `DEV-CAL-001.asset.json` → `roblox.localImport` (`{format, date, size, orientationOk, notes}`). Delete the calibration part afterwards.

If the size is 100× too large, use Scale Unit Stud (FBX) or switch to GLB. If the model faces backwards, note the yaw: for static meshes, rotate the template Root in Studio, never the source. For a systematic offset, change `FBX_SETTINGS` in `evblend/export.py` and rebuild.

## 5. Calibration results

| Date | File | Size in Studio | Orientation | Texture | By |
|---|---|---|---|---|---|
| — | `EVCalibration.fbx` | pending owner import | pending | pending | — |
| — | `EVCalibration.glb` | pending owner import | pending | pending | — |

## 6. Importing a game asset (after calibration)

1. Import `exports/<ID>/<Model>.fbx` (static: Meadow Egg; rigged: Sproutling. Leave "Import only as model" off so bones are kept).
2. Package it as `ReplicatedStorage.EggVerseAssets.<Folder>.<Model>`:
   - a **Model** containing a 1 × 1 × 1 invisible Part named **`Root`** at the base centre (feet), plus the imported MeshPart(s);
   - no scripts.
   
   Attachments are optional: missing ones are created from `AssetManifest.ATTACHMENT_OFFSETS`. Extra D-056 attachments can be placed using the manifest positions (Roblox space, relative to Root).
3. Animations (rigged assets): import each `<Model>_<Clip>.fbx` with the Animation Editor / importer. This creates an Animation asset per clip. Record the ids in the manifest `roblox.animationAssetIds` and in `AssetManifest.luau` `animations` (slot → `rbxassetid://…`). Runtime playback of imported creature animations is **not implemented yet** (Prompt 07 scope): followers use procedural bob/hop.
4. Record `roblox.modelAssetId`, `uploadedBy`, `uploadedOn` in the manifest. `tests/specs/AssetPipeline.spec.luau` then permits flipping the `AssetManifest.luau` entry to `source = "Imported"`.
5. Playtest: collect → hatch → equip; confirm the model, scale and facing, and check the console for `[EggVerse] imported asset … missing` warnings.
6. **Revert:** set `source = "Procedural"` (or remove the template). The procedural model returns with no data migration.

Save places locally only. Do not publish.

## 7. Studio MCP capabilities relevant to import (investigated)

`execute_luau` (EditableMesh checks, packaging templates), `insert_asset` (inserting already-uploaded asset ids), `open_cloud_invoke` (uploads, which need consent and scopes), `screen_capture`, `start_stop_play`, `get_console_output`. There is **no** MCP tool that imports a local FBX/GLB into Studio without uploading it.
