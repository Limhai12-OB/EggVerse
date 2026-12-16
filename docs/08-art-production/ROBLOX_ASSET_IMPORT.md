# EggVerse — Roblox Asset Import

| Field | Value |
|---|---|
| Document ID | EV-ART-012 |
| Version | 0.4.0 |
| Status | Active (Prompt 06.2, completed 2026-12-16). Static, skinned and animation imports are accepted (§5.3); Idle/Walk play on the imported Sproutling in gameplay (§5.5) |
| Last updated | 2026-12-15 |

## 1. Local Studio work vs cloud assets

| Path | Creates a Roblox cloud asset? | Who | Status |
|---|---|---|---|
| Studio **File → Import 3D** (3D Importer) | **Yes**: meshes, textures and animations are uploaded to the owner's account when inserted. Confirmed 2026-12-15: the calibration import created Mesh asset `116643674730221` and Image asset `131330768730271` (creator type User), read back from the MeshPart | Owner, in Studio | Calibration FBX done; GLB, egg, Sproutling and clips pending |
| Open Cloud `POST /assets/v1/assets` via the Studio MCP `open_cloud_invoke` tool, then `insert_asset` | **Yes** (permanent; Open Cloud cannot delete assets) | Agent, **only** with explicit owner authorization, approved scopes (`asset:read`, `asset:write`) and creator account | Not done; not authorised |
| `AssetService:CreateEditableMesh` + `CreateMeshPartAsync` in Studio | No (runtime-only content, **not saved** with the place) | Agent (used for verification) | Done 2026-12-15 (Prompts 06 and 06.1), including bones, skin weights and clips; then removed |
| `AnimationClipProvider:RegisterAnimationClip(KeyframeSequence)` | No (temporary id, this session only) | Agent (verification) | Done 2026-12-15 (Prompt 06.1) |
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

### 2.1 Prompt 06.1 verification (2026-12-15)

Method for everything that was not imported by the owner: the exported **GLB** files were parsed outside Studio and rebuilt in Studio with `EditableMesh` and the glTF → Roblox mapping `(x, y, z) → (−x, y, −z)`. This covered:

- vertices, faces and atlas colours (sampled per face);
- for the Sproutling, bones (`AddBone`), per-vertex skin weights (`SetVertexBones` / `SetVertexBoneWeights`), `Bone` instances under the MeshPart, and both clips converted to `KeyframeSequence`s and registered with `AnimationClipProvider`.

This verifies **our exported data inside the Roblox engine**. It does **not** verify the 3D Importer's handling of those files. The temporary converter scripts were not committed, and the temporary modules were deleted.

| Check | Result |
|---|---|
| Owner FBX import, measured in Studio (not the preview) | Model bbox **4 × 3 × 2**; MeshPart `Size` 4 × 3 × 2 with identity rotation; model pivot at the **bottom** (pivot Y = bbox centre − 1.5); `Anchored` true; 356 triangles / 714 vertices read back from the uploaded mesh; signed volume +8.0 (normals outward); atlas texture on `TextureID` (no SurfaceAppearance). Material Plastic, `DoubleSided` false |
| Orientation, read from the uploaded mesh's vertices | Top region (cap) centre X = **+1.5**, so the mast is on **+X / RightVector**; arrow tip Z = **−0.85**, so it points **−Z / LookVector**; green cap on top; F face at the front, L glyph on −X (screenshots `FBXCalFront`, `FBXCalTop`, `WalkPose`) |
| Pivot detail | `SM_EVCalibration.PivotOffset` carries a 90° X rotation (the Blender Z-up basis); the **Model** pivot is identity. AssetResolver uses `Root`, so this has no effect |
| GLB geometry (all three assets) | Calibration 4 × 3 × 2 on the ground; Meadow Egg shell **1.683 × 2.200 × 1.686**, egg + sprout height 2.625; Sproutling **1.318 × 2.360 × 1.578**, base at Y = 0, faces −Z. Shown next to a default R15 avatar (5.18 studs tall) in `GLBLineupFront` |
| Sproutling skeleton in Roblox | 10 bones, hierarchy Root → {Body → {Head → Sprout → Leaf_L/R, Tail_1 → Tail_2}, Foot_L, Foot_R}; ≤ 2 influences. Rotating `Head.Transform` 35° deforms only the head (`SkinBend2`) |
| Clips in a Roblox `Animator` | `Sproutling_Idle` Length **2.0 s**, `Sproutling_Walk` **1.0 s**, both `Looped`; bone transforms sampled with `Animator:StepAnimations` follow the Blender keys (e.g. Walk: alternate feet lift 20°, body bob 0.117); the loop wraps at 1.0 s |
| Cosmetic attachment on a bone | An attachment on the `Head` bone carrying a RigidConstraint flower moved 0.135 studs between Walk t = 0.5 and 0.75, so it follows the skinned head |

## 3. Importer settings (verified for FBX by the owner's import)

**Verified 2026-12-15 (EVCalibration.fbx, Studio 3D Importer):**

| Setting | Value |
|---|---|
| Rig Type | No Rig (static); **use the rig option for the Sproutling** |
| World Forward | **Front** |
| World Up | **Top** |
| Scale Unit | **Stud** |
| Scale Factor | **1** |
| Preview file dimensions | 4.00 × 3.00 × 2.00, 356 polygons, atlas colours visible |
| Result | Correct size, orientation and pivot (§2.1); no rotation or rescale needed |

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
| 2026-12-15 | `EVCalibration.fbx` | **4 × 3 × 2** (measured in Studio) | ✅ mast +X, arrow −Z, cap up, outward normals | ✅ atlas on `TextureID` | Owner import; agent measured |
| — | `EVCalibration.glb` | Importer: **not run**. Geometry rebuilt via EditableMesh: 4 × 3 × 2 | ✅ with the mapping (−x, y, −z), importer unverified | n/a | Agent (no upload) |

### 5.1 Persistence after save and reopen (2026-12-15)

The agent saved `places/EggVerse-dev.rbxl` with `save_place`, closed it, and reopened it with `open_place`. Results:
- `ServerStorage.EggVerseDev.EVCalibration` (the owner's import, moved out of the playable world) is still present after the reopen.
- It is still 4 × 3 × 2, and `MeshId`/`TextureID` are unchanged.
- `ContentProvider:PreloadAsync` returned `Success` for both ids, and the mesh read back with 356 triangles.

The reason is that the 3D Importer **uploads**: the place file stores only `rbxassetid://` references to cloud assets on the owner's account. There is **no local-only mesh** that survives a reopen. **EditableMesh-built models are runtime-only and never persist**, so they cannot be used as shipping templates.

Consequences:
- every shipping model needs an upload, and therefore owner authorization;
- the assets must belong to the creator that owns the experience (a group experience needs group-owned assets or permission);
- a published game cannot load assets the experience lacks permission to use.

### 5.2 Gameplay integration test (temporary, reverted)

Playtest on 2026-12-15:
- `AssetManifest` CRT-001 and EGG-MEADOW were temporarily set to `Imported` (repo edit, synced by Rojo, reverted before commit).
- Client-local templates were built from the GLB data in `ReplicatedStorage.EggVerseAssets` (Root part + MeshParts, plus bones and an AnimationController for the Sproutling).

| Step | Result |
|---|---|
| Missing asset fallback | Eggs spawned before the templates existed: one `imported asset egg.meadow (Eggs/MeadowEgg) is missing; using the procedural fallback` warning, then procedural eggs ✅ |
| Meadow Egg appearance | HatchPanel stage egg and the respawned world eggs used `AssetSource=Imported` ✅. ⚠ The HatchPanel viewport camera crops the top of the imported egg, including the sprout (`HatchPanelImportedEgg`). The framing fits the procedural egg; fix in Prompt 07 |
| Meadow Egg collection | ProximityPrompt is parented to `Root` on the imported egg; collected, and the server logged `Egg collected spawn=GV-EGG-01` ✅ |
| Hatch and reveal | The server rolled CRT-002 twice (procedural reveal, as expected), then CRT-001. The reveal used the Imported Sproutling (`SproutlingRevealImported`) ✅. The roll was not influenced |
| Equip | `Creature equipped` (first-of-species auto-equip); HUD "Sproutling is with you" ✅ |
| Follow | `Follower_*` `AssetSource=Imported`, scaled ×1.35, base on the ground, facing −Z, 10 bones, Aura/Overhead/Mouth created on Root ✅ |
| Animation playback | Idle played on the live follower through its Animator (harness-registered clip; TimePosition advancing, Length 2.0) ✅ **harness only**. EggVerse code does not play creature animations yet |
| Ability | `Ability applied puzzle=P-01 verb=Grow`, path opened, `Reward claimed reward=RWD-P01` ✅ |
| Cosmetic (Leaf Swirl aura) | Equipped from the Creatures panel; leaves orbit at 2.16 studs, centred on the Aura attachment height (±0.5 wave) ✅. FollowerController uses its own centre (`1.2 × FOLLOWER_SCALE`), not `Root.Aura` |
| Character reset | Respawn → Imported follower and aura restored 4.1 studs from the player ✅ |
| Errors | No EggVerse errors; only the known `rbxassetid://203785492` avatar message |

Note: `Model:GetBoundingBox()` reported about 5.5 studs of height for these runtime-built models, against about 3.1 measured from their parts. Measure individual parts instead of relying on it.

### 5.3 Acceptance status (updated in Prompt 06.2)

| Item | Status |
|---|---|
| FBX static import (calibration) | ✅ Accepted (06.1) |
| Meadow Egg FBX through the 3D Importer | ✅ Accepted (06.2, §5.4) |
| Sproutling skinned FBX through the 3D Importer (bones, weights) | ✅ Accepted (06.2, §5.4) |
| GLB import through the 3D Importer | ⏳ Not run (optional) |
| Idle/Walk as uploaded Animation assets, played on the imported skeleton | ✅ Accepted (2026-12-16, §5.5) |
| Runtime animation playback in game code | ✅ Accepted: `CreatureAnimator` with the real clips (Idle ↔ Walk 0.2 s cross-fade, reduced motion) in follower and hatch reveal (§5.5) |
| In-game reduced-motion toggle with the real clips | ⚠ Not exercised in a playtest (no in-game setting; would need the owner's Roblox Reduced Motion setting). The same code path was verified on the real controller and clips in Edit mode |

**The pipeline is accepted for static models, skinned models and animations.**

### 5.5 Animation acceptance (Prompt 06.2, 2026-12-16)

**Assets** (owner-published from Studio; creator type User, the same account that owns the private experience 10788694227 and the meshes; `PreloadAsync` Success):

| Slot | Asset id | Length | Loop | Motion on the imported skeleton |
|---|---|---|---|---|
| Idle | `140125951536232` | 2.000 s | yes | body bob up to 0.035 studs at 0.5 s; head sway up to 3.6°; feet still (0°) |
| Walk | `96425174223682` | 1.000 s | yes | feet alternate up to 20° (right at 0.5 s, left at 0.0 s), body hop 0.117 studs |

`75070291997757` is a **duplicate of Idle** (saved by mistake, verified by playback: 2.000 s, no foot motion). It is never referenced; the owner may archive it.

**How the clips were made:**
- `assets/blender/scripts/anim_rbxm/glb_clips.py` samples the Sproutling GLB clips at 30 fps in Roblox space.
- `build_rbxm.luau` (Lune) writes one looping KeyframeSequence per clip to `exports/CRT-001_S1/Sproutling_{Idle,Walk}.rbxm`. The build is reproducible: a rebuild is byte-identical.
- Check: the FBX clips re-imported in Blender match the GLB clips on every bone and frame (max 0.0001°).
- The owner inserted the `.rbxm` files in Studio and used **Save to Roblox**. The temporary KeyframeSequences were removed after verification.

**Open Cloud upload (not used):** the asset API accepts Animation `.rbxm`. After the owner enabled `asset:read`/`asset:write` and approved the upload folder, every Studio MCP Open Cloud request failed before reaching Roblox with `Header x-api-key has a value too long. Maximum length is 4480 characters.` No asset was created; the owner path was used instead.

**Controller test (Edit mode, real `CreatureAnimator`, real ids):**
- Idle weight 1.00.
- Idle→Walk is a linear 0.2 s cross-fade: Idle/Walk 0.75/0.25, 0.50/0.50, 0.25/0.75, 0.00/1.00 at +0.05…0.20 s. Walk→Idle is the mirror.
- Reduced motion while moving stays on Idle (foot swing 0°).
- `destroy()` stops every track.

**Gameplay (playtest, private experience place):**
1. Collect 5 eggs.
2. Hatch Puddlet and Emberpup: procedural, no tracks.
3. Hatch Sproutling: the reveal plays Idle in a `WorldModel` (`SproutlingRevealIdleAnim`).
4. Auto-equip. The follower is ×1.35 with 10 bones: standing plays Idle; moving plays Walk; stopping plays Idle; the fade was caught mid-way (Idle 0.25/Walk 0.75).
5. Vine Call `Grow` on P-01, then `Reward claimed reward=RWD-P01` (coins 25 → 125).
6. Leaf Swirl orbits `Root.Aura` at 2.16 studs while Walk plays (`CreaturesPanelAnimatedLeafSwirl`, `FollowerWalkAnim`).
7. Character reset: the follower returns Imported, Idle/Walk switching and the aura are intact.

No EggVerse errors.

**Persistence:** after save (Roblox place version 7, private; not published) → close → reopen:
- both ids still preload and play with the same lengths and motion;
- templates intact;
- no KeyframeSequence left in the place.

The local `places/EggVerse-dev.rbxl` backup was not modified.

### 5.4 Owner imports measured in Studio (Prompt 06.2, 2026-12-15)

| Asset | MeshParts and size (studs) | Ids (read from the instances; creator type User; `PreloadAsync` Success) | Checks |
|---|---|---|---|
| Meadow Egg | `SM_MeadowEgg_Shell` 1.683 × 2.200 × 1.686; `SM_MeadowEgg_Sprout` 0.786 × 0.492 × 0.197 | Mesh `115000690655885`, `114741855679310`; texture `133846471381242` (shared atlas) | Facing −Z, up +Y; base pivot (shell bottom); sprout on top; texture on `TextureID` (Plastic, no SurfaceAppearance) |
| Sproutling | `SM_Sproutling` 1.318 × 2.360 × 1.578; 848 triangles; 10 skin bones in the mesh | Mesh `118817883840081`; texture `118158464393032` | 10 `Bone` instances: Root → {Body → {Head → Sprout → Leaf_L/R, Tail_1 → Tail_2}, Foot_L, Foot_R}. Root bone at the mesh base. Foot_L on −X (character's left). The importer added an empty `AnimationController` and an `InitialPoses` folder (kept) |

**Deformation on the imported skeleton:** setting `Head`, `Foot_R` and `Leaf_L` `Bone.Transform` bends only those regions. An attachment on the `Head` bone carrying a RigidConstraint flower moved 0.368 studs with the head (`ImportedModelsFront`: posed clone on the left, rest pose in the middle, egg on the right).

**Packaging (Studio-managed, D-076):**
- `ReplicatedStorage.EggVerseAssets.Eggs.MeadowEgg` = Model + invisible 1³ `Root` at the shell base + the two MeshParts.
- `…Creatures.Sproutling` = Model + `Root` at the Root bone + `SM_Sproutling` (bones) + `AnimationController/Animator` + `InitialPoses`.
- Both pivots are at the origin. The Workspace originals were moved, not copied.

**Gameplay loop with the real imports (playtest):**
1. Collect: all world eggs and the HatchPanel icon are `Imported` from the first frame, with no missing-asset warning.
2. Hatch: an imported, framed egg on the stage (`HatchPanelFramedEgg`); reveals of procedural Puddlet and Emberpup, then the imported Sproutling (`SproutlingRevealFramed`).
3. Equip (auto) and follow: ×1.35, 10 bones, Aura/Overhead/Mouth.
4. Ability `Grow` on P-01, then `Reward claimed reward=RWD-P01`.
5. Leaf Swirl equipped; it orbits `Root.Aura` (2.16 studs).
6. Character reset: the follower and aura come back.

No EggVerse errors. Re-run after save and reopen: same result, and the inventory portrait is framed (`CreaturesPanelFramed`).

**Persistence:** after save → close → reopen, both templates are intact (10 bones, Animator, pivots), all five ids load, and the skinned mesh reads back as 848 triangles with 10 bones.

## 6. Importing a game asset (after calibration)

### 6.1 Remaining owner imports (each one uploads to your account)

Do these in `places/EggVerse-dev.rbxl` with **File → Import 3D**, using World Forward **Front**, World Up **Top**, Scale Unit **Stud** and Scale Factor **1**. Afterwards, tell the agent the names in Workspace; the agent will measure them and record the ids it reads from them.

| # | File (repository root) | Rig Type | Optional? | What it proves |
|---|---|---|---|---|
| 1 | `assets/blender/exports/DEV-CAL-001/EVCalibration.glb` | No Rig | Optional (the GLB path is a fallback) | Importer handling of glTF axes |
| 2 | `assets/blender/exports/EGG-MEADOW/MeadowEgg.fbx` | No Rig | Required for an imported egg | Two meshes (Shell + Sprout), atlas texture |
| 3 | `assets/blender/exports/CRT-001_S1/Sproutling.fbx` | **Custom** (keep bones; not R15) | Required | Skinned mesh, 10 bones |
| 4 | `assets/blender/exports/CRT-001_S1/Sproutling_Idle.fbx` and `Sproutling_Walk.fbx` | via the **Animation Editor → Import → From FBX** on the imported Sproutling rig, then **Publish to Roblox** | Required for animation acceptance | Creates Animation assets (ids) |

The `.glb` variants of the egg and Sproutling are alternatives and do not need to be imported as well. Skip any you do not want uploaded.

Rows 2 and 3 were done by the owner on 2026-12-15 (§5.4); row 4 (animations) on 2026-12-16 through the `.rbxm` route (§5.5).

### 6.2 Animation upload (done 2026-12-16 by the owner, §5.5; the procedure for future clips)

**Used for Sproutling:** build `.rbxm` with `assets/blender/scripts/anim_rbxm`. Then in Studio, right-click ServerStorage → **Insert from File…**, select the KeyframeSequence (check its Name), → **Save to Roblox…**. Verify each id by playback (length + motion) before recording it, because names can be wrong.

Earlier options (kept for reference):

Studio MCP cannot drive the Animation Editor's FBX import, which needs a native file dialog. Open Cloud can upload an Animation from an `.rbxm` file, but only with explicit owner authorization and the `asset:write` scope. Choose one:

**A. Owner, in Studio (recommended):**
1. Open `places/EggVerse-dev.rbxl`.
2. Temporarily drag `ReplicatedStorage.EggVerseAssets.Creatures.Sproutling` into Workspace.
3. Open **Avatar → Animation Editor** and select the Sproutling model.
4. Use **⋯ → Import → From FBX Animation**, pick `assets/blender/exports/CRT-001_S1/Sproutling_Idle.fbx`, and set the loop on.
5. Use **⋯ → Publish to Roblox**, name it `Sproutling_Idle`, and copy the id.
6. Repeat steps 4–5 for `Sproutling_Walk.fbx`.
7. Move the model back to `ReplicatedStorage.EggVerseAssets.Creatures`.
8. Give the agent the two ids. The agent records them in `CRT-001_S1.asset.json` (`roblox.animationAssetIds`) and in `AssetManifest.luau` (`animations = { Idle = "rbxassetid://…", Walk = "rbxassetid://…" }`), then verifies playback.

**B. Agent via Open Cloud:** only after an explicit "yes", with the `asset:write` scope enabled for MCP. Clips must be saved from Studio as `.rbxm`. Animation assets must belong to the experience owner to play in the published game.

1. Import `exports/<ID>/<Model>.fbx` (static: Meadow Egg; rigged: Sproutling. Leave "Import only as model" off so bones are kept).
2. Package it as `ReplicatedStorage.EggVerseAssets.<Folder>.<Model>`:
   - a **Model** containing a 1 × 1 × 1 invisible Part named **`Root`** at the base centre (feet), plus the imported MeshPart(s);
   - no scripts.
   
   Attachments are optional: missing ones are created from `AssetManifest.ATTACHMENT_OFFSETS`. Extra D-056 attachments can be placed using the manifest positions (Roblox space, relative to Root).
3. Animations (rigged assets): import each `<Model>_<Clip>.fbx` with the Animation Editor / importer. This creates an Animation asset per clip. Record the ids in the manifest `roblox.animationAssetIds` and in `AssetManifest.luau` `animations` (slot → `rbxassetid://…`). `CreatureAnimator` plays them (Idle/Walk). The specs require the runtime ids to equal the recorded ones.
4. Record `roblox.modelAssetId`, `uploadedBy`, `uploadedOn` in the manifest. `tests/specs/AssetPipeline.spec.luau` then permits flipping the `AssetManifest.luau` entry to `source = "Imported"`.
5. Playtest: collect → hatch → equip; confirm the model, scale and facing, and check the console for `[EggVerse] imported asset … missing` warnings.
6. **Revert:** set `source = "Procedural"` (or remove the template). The procedural model returns with no data migration.

Save places locally only. Do not publish.

## 7. Studio MCP capabilities relevant to import (investigated)

`execute_luau` (EditableMesh checks, packaging templates), `insert_asset` (inserting already-uploaded asset ids), `open_cloud_invoke` (uploads, which need consent and scopes), `screen_capture`, `start_stop_play`, `get_console_output`. There is **no** MCP tool that imports a local FBX/GLB into Studio without uploading it.
