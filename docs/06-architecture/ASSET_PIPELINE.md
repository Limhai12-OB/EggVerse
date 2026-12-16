# EggVerse — Asset Pipeline

| Field | Value |
|---|---|
| Document ID | EV-ARC-010 |
| Version | 0.1.4 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-16 |

## 1. Purpose

How 3D models, rigs, animations, textures, audio and VFX are created, named, imported, versioned and licensed — supporting reusable modular models and original placeholder assets [WA-3].

## 2. Principles

- **Original assets only.** No copyrighted creature designs; no Toolbox *scripts*; Toolbox meshes only if the license/creator is verified and the asset contains no scripts (checked in Explorer before use) — preference is to avoid them entirely.
- **Placeholders first.** Every creature starts as a primitive/blocky placeholder that satisfies the rig standard, so gameplay can be built before final art.
- **Reuse over uniqueness** (ART_DIRECTION): shared body archetypes, swappable parts, palette-driven variety.

## 3. Rig standard [P]

| Item | Standard |
|---|---|
| Root | `Model` with `PrimaryPart = Root` (invisible, non-colliding, anchored = false) |
| Archetypes | Quadruped, Biped-small, Flyer, Floater (shared skeleton per archetype) |
| Attachments | `HeadAttachment`, `BackAttachment`, `TrailAttachmentA/B`, `AuraAttachment`, `NameplateAttachment` — required for universal cosmetics |
| Animation | `AnimationController` + `Animator`; clips: Idle, Walk, Run, Jump, Ability, Happy, Hatch |
| Scale | Baby 1.0, Juvenile 1.25, Adult 1.5 via `Model:ScaleTo` |
| Collision | Followers `CanCollide = false`, `CanQuery = false`, `CanTouch = false`; massless |
| Budget | see [PERFORMANCE_STRATEGY](PERFORMANCE_STRATEGY.md) |

## 4. Storage & naming

| Asset | Location at runtime | Name pattern |
|---|---|---|
| Creature models | `ReplicatedStorage.Assets.Creatures` (client needs them) | `CRT-001_Sproutling_S1` (stage) |
| Cosmetic parts | `ReplicatedStorage.Assets.Cosmetics` | `CSM-002_Crystal` |
| Eggs | `ReplicatedStorage.Assets.Eggs` | `EGG-MEADOW` |
| VFX | `ReplicatedStorage.Assets.VFX` | `VFX_Hatch_Rare` |
| Server-only props | `ServerStorage.Assets` | — |

`ReplicatedStorage.Assets` is **Studio-managed** (not in the Rojo project) to keep binary assets out of the code sync. Reusable models are exported as `.rbxm` into `assets/models/…` for version history (allowed by `.gitignore`); large or frequently-changing world pieces stay in the place file only.

## 5. Import workflow

1. Model in Blender (free) or build in Studio from parts.
2. Import via the 3D Importer; check triangle count, materials, pivot, scale.
3. Add required attachments; run the rig checklist (§3).
4. Upload meshes/images/animations to the experience owner (user or group) so IDs work in published servers.
5. Place under `ReplicatedStorage.Assets.*` with the naming pattern; export `.rbxm` to `assets/` if reusable.
6. Reference by **name/content ID** in content config (species → model name), never hard-coded asset IDs in logic.

## 6. Audio & licensing

Use Roblox-uploaded audio the experience owner has rights to (own creations or Roblox-licensed library). Track every third-party asset in `assets/LICENSES.md` (created when the first third-party asset is added): name, source, license, creator, date.

## 7. Placeholder audio (Prompt 04, D-047)

The slice plays **Roblox built-in engine sounds** only (`rbxasset://sounds/…`, shipped with the client, no upload, no third-party rights). Creator Store results were rejected: their uploaders could not be verified and several were clearly ripped from commercial games. Original audio replaces the slots in `AssetManifest.sounds` (eggCollect, hatchCrack, hatchReveal, reward, ability, error, uiClick) without code changes; `Art/Sfx.luau` plays them through the Audio API (AudioPlayer → Wire → AudioDeviceOutput) with a `PlayLocalSound` fallback.

## 8. Asset manifest and Blender readiness (Prompt 04, D-048)

`src/shared/Content/AssetManifest.luau` maps gameplay ids to visual assets. Gameplay code only ever uses ids (`CRT-001`, `EGG-MEADOW`, `CSM-011`); replacing a procedural model with a Blender model changes **only** the manifest and Studio content.

| Convention | Value |
|---|---|
| Runtime folder (Studio-managed, not in Rojo) | `ReplicatedStorage.EggVerseAssets.<folder>.<modelName>`, e.g. `EggVerseAssets.Creatures.Sproutling` |
| Switch | manifest entry `source = "Procedural"` → `"Imported"`; missing/invalid imported model → procedural fallback; unknown species → placeholder |
| Root | a `BasePart` named `Root` at the model's feet-centre; the model's pivot = Root |
| Scale | creature height ≈ `heightStuds` (2.4 studs, follower scale applied at runtime) |
| Facing | front faces **−Z** (Roblox `LookVector`) |
| Attachments (on Root) | `Aura` (cosmetic emitters), `Overhead` (labels), `Mouth` (ability VFX) |
| Animation slots | `Idle`, `Walk`, `Ability`, `Celebrate` (AnimationController + Animator; ids in the manifest, not in code) |
| Collision | the client forces every part `Anchored`, `CanCollide/CanTouch/CanQuery = false`, `Massless` — followers never block players |
| Textures | ≤ 1024², PBR SurfaceAppearance optional; low-poly flat colours preferred (ART_DIRECTION) |
| Ownership | meshes, images and animations uploaded by the experience owner (never by an agent) |

`Client.spec` checks the manifest: every slice species/egg/cosmetic has an entry, keys are unique, unknown ids fall back to the placeholder.

### 8.1 Blender production pipeline (Prompt 06)

Source assets are generated, validated and exported by the headless pipeline in `assets/blender/`; see [ASSET_PIPELINE_BLENDER](../08-art-production/ASSET_PIPELINE_BLENDER.md). At runtime `src/client/Art/AssetResolver.luau` resolves Imported → procedural → placeholder for creatures **and eggs**. Manifest entries link to their Blender source with `pipelineId`, and `AssetManifest.ATTACHMENT_OFFSETS` is the single source of the Aura/Overhead/Mouth positions. All entries remain `Procedural` until the owner imports models.

### 8.2 Import findings (Prompt 06.1, 2026-12-15)

Details in [ROBLOX_ASSET_IMPORT §2.1 and §5](../08-art-production/ROBLOX_ASSET_IMPORT.md).

- **Verified importer settings (FBX):** World Forward Front, World Up Top, Scale Unit Stud, Scale Factor 1. The calibration block arrived at 4 × 3 × 2 with the correct facing and a base pivot, so no runtime correction is needed.
- **Imports are uploads.** Templates in `ReplicatedStorage.EggVerseAssets` reference cloud `rbxassetid://` meshes and textures owned by the uploader. They persist across save and reopen. There is no local-only mesh that persists; `EditableMesh` content is runtime-only and is used only for verification.
- **The resolver contract held in a full playtest** with Imported templates (egg and skinned Sproutling): fallback warning, collection, hatch reveal, equip, follow at ×1.35, ability, aura, and character reset.
- Known gaps for Prompt 07:
  - the HatchPanel viewport framing crops the taller imported egg;
  - creature animation playback (an `Animator` on the template's `AnimationController`) is not implemented;
  - the aura orbit uses a hard-coded centre instead of `Root.Aura`.

### 8.3 Imported assets live (Prompt 06.2, 2026-12-15)

- `AssetManifest`: **CRT-001 and EGG-MEADOW are `Imported`**. Templates live in `ReplicatedStorage.EggVerseAssets` in `places/EggVerse-dev.rbxl` (Studio-managed). A Rojo-only build has no templates, so it falls back to procedural with one warning. To revert, set `source = "Procedural"`.
- `AssetPipeline.spec` allows `Imported` only when the pipeline manifest records importer ids with provenance.
- `src/client/Art/ViewportFraming.luau` fits ViewportFrame cameras to **imported** models: the HatchPanel stage (egg, wobble, reveal), the egg icon, and the inventory portrait (creature only). Procedural framing is unchanged.
- `src/client/Art/CreatureAnimator.luau` loads the `animations` slots onto the template's `AnimationController/Animator` and cross-fades Idle ↔ Walk (0.2 s).
  - Reduced motion plays Idle only.
  - Without clips it is inert, and the procedural bob/hop remains.
  - Used by FollowerController, and by the HatchPanel reveal inside a `WorldModel`, which a ViewportFrame needs for Animators to run.
- The Leaf Swirl orbit is centred on `Root.Aura` (falls back to the old offset).
- **Animations live (2026-12-16):** CRT-001 `animations = { Idle = 140125951536232, Walk = 96425174223682 }`, owner-published and verified by playback.
  - Clip sources are built by `assets/blender/scripts/anim_rbxm` (GLB → JSON → KeyframeSequence `.rbxm`, Lune).
  - `AssetPipeline.spec` requires runtime clip ids to equal `roblox.animationAssetIds`.
  - The validator rejects ids for undeclared clips (`roblox.anim_clip`).

### 8.4 Production revisions (Prompt 07.1, 2026-12-16)

- **Revisions:** a production model is a new revision of the same asset id (`CRT-001_S1` 0.1.0 → 0.2.0, D-083). The previous revision's files move to `prototype/` sub-folders and its live Roblox ids stay in the manifest under `roblox.liveRevision` until the new revision is accepted in game.
- **Painted atlases:** `evblend/paint.py` rasterises triangles in UV space, paints texels from 3D functions per part, dilates islands and box-filters 2× supersampling down to the atlas size (D-084). The palette atlas is still used for prototypes.
- **Budget overrides:** a manifest `budget.maxTriangles` above the category default needs `decision`, `approvedBy` and `approvedOn`; otherwise the validator reports `budget.exception` (D-069 update).
- **Animation sources:** `anim_rbxm/glb_clips.py <glb> <json> <manifest>` carries per-clip `rbxm` metadata (loop, priority, markers) for one-shot clips. Clips without it keep the looping/Core defaults the published Idle/Walk were built with, and they rebuild byte-identically. Their SHA-256 values are locked in the manifest (D-086).
- **Preview folders:** `evtool.py build` now replaces only the build's own top-level previews; sub-folders (`concepts/`, `production/`, `prototype/`) survive rebuilds.
- **Review renders:** `assets/blender/scripts/previews/sproutling_review.py` renders the review set (Cycles).

## 9. Open questions

- None new (art style questions remain in Phase 1 ART_DIRECTION).
