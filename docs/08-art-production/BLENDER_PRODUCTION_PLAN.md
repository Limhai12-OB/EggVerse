# EggVerse — Blender Production Plan

| Field | Value |
|---|---|
| Document ID | EV-ART-006 |
| Version | 0.1.0 |
| Status | Draft — **Not started. Requires owner approval before any Blender work.** |
| Last updated | 2026-12-15 |

## 1. Purpose and status

This document plans how the assets in the [ASSET_PRODUCTION_CATALOG](ASSET_PRODUCTION_CATALOG.md) get made in Blender and brought into Roblox through the existing manifest swap ([ASSET_PIPELINE §8](../06-architecture/ASSET_PIPELINE.md#8-asset-manifest-and-blender-readiness-prompt-04-d-048)).

**Prompt 05 stops here:**
- no Blender install;
- no models, rigs or animations;
- no uploads;
- no Studio world changes.

## 2. Readiness (what is in place)

| Item | State |
|---|---|
| Visual direction for P0 assets | ✓ Concept sheets for 3 starters, Meadow Egg, Leaf Swirl, Hatchery, Bramble Knot, chest, environment kit |
| Specifications | ✓ Scale, triangle budget, textures, pivot, collision, attachments, export (catalog) |
| Engine side | ✓ `AssetManifest` with `Procedural` → `Imported` switch, fallback and manifest tests (Prompt 04, D-048) |
| Owner decisions blocking production | ✗ D-051 … D-061 (style, attachment names, Knot colour) |
| Tooling | ✗ Blender not installed by the agent (owner choice); version proposal is Blender 4.x LTS |
| Upload rights | ✗ Assets must be uploaded by the experience owner |

## 3. Proposed milestones (after approval)

| # | Milestone | Output | Exit check |
|---|---|---|---|
| B-1 | Blockout | Grey-box Sproutling, Meadow Egg, Hatchery at true scale | Side-by-side with a 5-stud avatar in Studio; silhouette test at 30 studs |
| B-2 | Hero creature | Sproutling Baby: final mesh, texture, rig, 5 clips | Catalog acceptance (§4) |
| B-3 | Starters + egg | Emberpup, Puddlet, Meadow Egg (+ crack states), Leaf Swirl | Manifest swap on all slice ids; fallback test |
| B-4 | Slice environment | Hatchery, Knot (2 states), chest, sign, lantern, pad, kit (trees, rocks, cliffs, shore) | ≤ 150 visible props; MicroProfiler check on a mid phone |
| B-5 | VFX + UI sprites | Ability VFX, collect, Common hatch; icon sprite sheet | Reduced-motion pass; no flashing faster than 3 Hz |

## 4. Blender conventions

- **Scene units:** Metric, unit scale 1.0, 1 BU = 1 stud. Keep a 5-BU avatar reference mesh (`REF_Avatar`) in every file, excluded from export.
- **Files:** `art/blender/<ID>.blend` (source, using Git LFS or kept outside Git; decide in B-1); exports go to `assets/models/<ID>.fbx`.
- **Collections:**
  - `EXPORT` (mesh + armature only);
  - `REF` (references, concept image planes);
  - `WIP`.
- **Naming:**
  - meshes `SM_<ID>_<part>`;
  - armature `RIG_<archetype>`;
  - actions `<ID>_<Clip>` (Idle, Walk, Ability, Celebrate, Sleepy);
  - attachment empties named exactly as the attachment list in CREATURE_ART_GUIDE §4 (converted to Attachments in Studio).
- **Topology:** quads where possible; triangulate at export. Bevel silhouettes where they matter for readability. No hidden interior faces.
- **Rig:** a shared skeleton per archetype. At most 20 bones for Baby creatures. Face expressions are texture swaps, not bones.
- **Export check:** apply transforms; −Z forward in Roblox verified with the 3D Importer preview; up to 4 influences per vertex.

## 5. Risks

| Risk | Mitigation |
|---|---|
| Style drift between sheets and models | B-1 blockout review with the owner before detailing |
| Performance on phones | Budgets per asset + LOD; test on a real device (outstanding requirement) |
| Rig incompatibility with future evolutions | Archetype skeletons defined in B-2 before B-3 |
| Legal / originality | ART_DIRECTION §9 checklist per asset; no Toolbox or Creator Store meshes |

## 6. Cross-references

- [CREATURE_ART_GUIDE](CREATURE_ART_GUIDE.md)
- [EGG_ART_GUIDE](EGG_ART_GUIDE.md)
- [ENVIRONMENT_ART_GUIDE](ENVIRONMENT_ART_GUIDE.md)
- [ANIMATION_VFX_GUIDE](ANIMATION_VFX_GUIDE.md)
- [ASSET_PIPELINE](../06-architecture/ASSET_PIPELINE.md)
