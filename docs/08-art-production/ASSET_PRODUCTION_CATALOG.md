# EggVerse — Asset Production Catalog

| Field | Value |
|---|---|
| Document ID | EV-ART-005 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review. **No asset in this catalog has been produced yet.** |
| Last updated | 2026-12-15 |

## 1. Purpose

This is the list of 3D and 2D assets needed to replace the procedural slice placeholders, with the production specification for each. It builds on [ASSET_PIPELINE §3 and §8](../06-architecture/ASSET_PIPELINE.md#8-asset-manifest-and-blender-readiness-prompt-04-d-048) for the rig, manifest, facing (−Z), collision and ownership conventions, and does not repeat them. The direction for each asset is in the art guides of this folder.

**Priorities:**

| Priority | Meaning |
|---|---|
| **P0** | Replaces a visible slice placeholder |
| **P1** | Polish for the slice |
| **P2** | Needed for the next content (future) |

## 2. Shared specifications

| Spec | Value |
|---|---|
| Units | 1 Blender unit = 1 stud (scene unit system None, scale 1.0); verified by the DEV-CAL-001 round trip; 3D Importer check pending ([ROBLOX_ASSET_IMPORT](ROBLOX_ASSET_IMPORT.md)) |
| Facing | Front faces −Z in Roblox (Blender: model facing −Y; FBX Forward Z / Up Y). Mapping `roblox = (−x, z, y)` ([ASSET_PIPELINE_BLENDER §4](ASSET_PIPELINE_BLENDER.md#4-coordinate-system-and-units-verified)) |
| Pivot | Feet-centre / base-centre at the origin, which becomes `Root` (creatures) or the model pivot (props) |
| Materials | One material + one palette atlas per asset (Roblox: one material per mesh; [MATERIAL_TEXTURE_GUIDE](MATERIAL_TEXTURE_GUIDE.md)); SurfaceAppearance only where noted; no metalness on organics |
| Textures | ≤ 512² for creatures and eggs, ≤ 1024² for large props; PNG; names `T_<ID>_<slot>` |
| Collision | Followers, eggs and VFX: no collision (the client forces it). Props: `CollisionFidelity = Box` or `Hull`; walkable surfaces `PreciseConvexDecomposition` only if needed |
| Export | `evtool.py build <ID>` → `assets/blender/exports/<ID>/<Model>.fbx` + `.glb` (+ one FBX per animation clip); transforms applied; no cameras/lights; validated ([ASSET_VALIDATION](ASSET_VALIDATION.md)) |
| Upload | By the experience owner only (never by an agent); asset ids go into `AssetManifest` |

## 3. Catalog

### 3.1 Creatures

| ID | Asset | Pri | Scale (height) | Tris | Materials / textures | Rig / animation | Attachments | Status |
|---|---|---|---|---|---|---|---|---|
| CRT-001_S1 | Sproutling (Baby) | P0 | 2.4 studs | ≤ 2,000 | Body gradient 512², leaf cards 256², 2×2 eye atlas | Small biped/floater archetype; Idle, Walk, Ability, Celebrate (manifest slots) + Sleepy | Root, Head, Overhead, Back, Mouth, Trail0/1 | Concept ✓ · **pipeline prototype ✓** (848 tris, 10 bones, Idle+Walk; not final art) · import ✗ |
| CRT-002_S1 | Emberpup (Baby) | P0 | 2.4 studs | ≤ 2,000 | Fur gradient 512²; Neon coal core < 5 % | Quadruped-small; same clips | same | Concept ✓ · model ✗ |
| CRT-003_S1 | Puddlet (Baby) | P0 | 2.4 studs | ≤ 1,600 | Outer shell (Transparency ≤ 0.15) + opaque core; painted highlight | Floater/hopper; same clips | same | Concept ✓ · model ✗ |
| CRT-00x_S2/S3 | Starter Juvenile / Adult | P2 | × 1.25 / × 1.5 | ≤ 2,000 each | as above | Shared archetype skeleton | same | Direction only (catalog text) |

### 3.2 Eggs

| ID | Asset | Pri | Scale | Tris | Materials | Notes |
|---|---|---|---|---|---|---|
| EGG-MEADOW | Meadow Egg | P0 | 2.2 studs | ≤ 400 + sprout ≤ 120 | 256² painted shell; sprout separate for sway | Crack-state textures ×2 (or decals) for hatching. **Pipeline prototype ✓** (shell 384 + sprout 102 tris, 128² atlas; not final art) · import ✗ |
| EGG-BROOK, -BURROW, -GLIMMER, -GUARDIAN | Other eggs | P2 | 2.2 studs | ≤ 400 | Same mesh, different textures | Glimmer pulse ≤ 1 Hz |

### 3.3 Cosmetics

| ID | Asset | Pri | Spec |
|---|---|---|---|
| CSM-011 | Leaf Swirl aura | P0 | 1 leaf mesh (≤ 60 tris) or a ParticleEmitter texture (128²); 3–5 leaves orbit RootAttachment at r ≈ 1.6 studs, one orbit per 4 s |

### 3.4 Environment (Green Valley slice)

| ID | Asset | Pri | Size | Tris | Collision | Variants |
|---|---|---|---|---|---|---|
| ENV-HATCHERY | Hatchery pavilion (eggshell-crown roof, zig-zag band, sprout finial, crystal incubator) | P0 | ≈ 18 × 14 studs | ≤ 6,000 | Hull (floor walkable) | 1 |
| ENV-KNOT | Bramble Knot, intact + cleared | P0 | ≈ 10 × 8 | ≤ 2,500 | Box (blocks path) | 2 states |
| ENV-CHEST | Reward chest, lid separate | P0 | 3 × 2.5 | ≤ 800 | Box | open / closed |
| ENV-SIGN | Signboard (SurfaceGui face) | P1 | 5 × 4 | ≤ 300 | Box | 1 |
| ENV-LANTERN | Lantern post | P1 | 7 tall | ≤ 400 | Box (post) | lit / unlit |
| ENV-PAD | Egg spawn ring | P0 | Ø 4 | ≤ 200 | none | 1 |
| ENV-TREE-OAK | Oak | P1 | 14–22 tall | ≤ 1,500 | Hull trunk only | 3 tints |
| ENV-TREE-PINE / BIRCH | Pine, birch | P1 | 12–20 | ≤ 1,000 | Hull trunk | 2 each |
| ENV-ROCK | Mossy rocks | P1 | 1–8 | ≤ 400 | Hull | 5 |
| ENV-CLIFF | Rounded strata cliff modules with grass caps | P1 | 20–40 | ≤ 2,000 | Hull | 4 |
| ENV-BUSH / FLOWER / FUNGI | Small dressing | P1 | 0.5–4 | ≤ 300 | none | 2 / 4 / 2 |
| ENV-SHORE | Shoreline, reed beds, mist cards | P1 | modular | ≤ 1,500 | none | 3 |

### 3.5 VFX and UI

| ID | Asset | Pri | Spec |
|---|---|---|---|
| VFX_Ability_Nature / Fire / Water | Leaf, ember, droplet textures (128² each) + Beam textures | P0 | ≤ 20 particles × ≤ 3 emitters (ANIMATION_VFX_GUIDE §4) |
| VFX_Egg_Collect | Sparkle burst | P0 | 4–6 particles |
| VFX_Hatch_<Rarity> | Burst light + confetti per rarity; one shared neutral crack glow | P0 (Common), P2 (others) | No flashing faster than 3 Hz |
| UI_Icons | Sprite sheet: 22 UI icons + 10 element icons + 5 rarity shapes + coin + egg | P0 | Exported from `design/foundations/iconography-shapes.svg` at 2× (64 px cells) |
| UI_Brand | Game icon 512², logo lock-ups | P1 | From `design/brand/` (outline the wordmark first) |

## 4. Acceptance per asset

- [ ] Matches the concept sheet: silhouette, palette, proportions.
- [ ] Within the triangle, texture and part budgets.
- [ ] Pivot, facing (−Z) and scale are verified in Studio against a 5-stud avatar.
- [ ] Attachments are present and named (§3.1).
- [ ] Animations are uploaded by the owner; ids are in `AssetManifest`; `source = "Imported"`.
- [ ] Fallback tested: deleting the imported model still shows the procedural placeholder.
- [ ] `Client.spec` manifest checks pass.

## 5. Cross-references

- [BLENDER_PRODUCTION_PLAN](BLENDER_PRODUCTION_PLAN.md)
- [ASSET_PIPELINE](../06-architecture/ASSET_PIPELINE.md)
- [PERFORMANCE_STRATEGY](../06-architecture/PERFORMANCE_STRATEGY.md)
