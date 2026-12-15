# EggVerse — Blender Production Plan

| Field | Value |
|---|---|
| Document ID | EV-ART-006 |
| Version | 0.2.0 |
| Status | Pipeline ready (Prompt 06); production milestones B-1… still need owner approval |
| Last updated | 2026-12-15 |

## 1. Purpose and status

This document plans how the assets in the [ASSET_PRODUCTION_CATALOG](ASSET_PRODUCTION_CATALOG.md) get made in Blender and brought into Roblox through the existing manifest swap ([ASSET_PIPELINE §8](../06-architecture/ASSET_PIPELINE.md#8-asset-manifest-and-blender-readiness-prompt-04-d-048)).

**Prompt 06 (2026-12-15)** built the tooling and three proof-of-concept assets. No final art was produced and nothing was uploaded:
- headless Blender pipeline `assets/blender/` ([ASSET_PIPELINE_BLENDER](ASSET_PIPELINE_BLENDER.md), [BLENDER_AGENT_WORKFLOW](BLENDER_AGENT_WORKFLOW.md));
- DEV-CAL-001 calibration block, EGG-MEADOW test egg, CRT-001_S1 simplified Sproutling (rig + Idle/Walk);
- validation, CI checks and runtime `AssetResolver`.

## 2. Readiness (what is in place)

| Item | State |
|---|---|
| Visual direction for P0 assets | ✓ Concept sheets for 3 starters, Meadow Egg, Leaf Swirl, Hatchery, Bramble Knot, chest, environment kit |
| Specifications | ✓ Scale, triangle budget, textures, pivot, collision, attachments, export (catalog) |
| Engine side | ✓ `AssetManifest` with `Procedural` → `Imported` switch, fallback and manifest tests (Prompt 04, D-048) |
| Owner decisions blocking production | ✗ D-051 … D-061 (style, attachment names, Knot colour) |
| Tooling | ✓ Blender 5.3.0 (arm64) found at the standard location; `evtool.py` pipeline, validator and tests (Prompt 06) |
| Coordinate calibration | ◐ Verified in Blender (round trip) and in Studio via EditableMesh (no upload); **3D Importer behaviour pending owner import** ([ROBLOX_ASSET_IMPORT §4](ROBLOX_ASSET_IMPORT.md#4-calibration-procedure-owner)) |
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

Superseded by the Prompt 06 documents, which are enforced by the validator:
- [ASSET_NAMING_CONVENTIONS](ASSET_NAMING_CONVENTIONS.md): names, collections EXPORT/REF/PREVIEW/TEST, `SM_`/`RIG_`/`M_`/`T_` prefixes;
- [ASSET_PIPELINE_BLENDER §3–§5](ASSET_PIPELINE_BLENDER.md): files live in `assets/blender/` (not `art/blender/`), tracked without Git LFS (D-062). Units are system **None** with 1 BU = 1 stud, the model faces −Y, and the mapping is `roblox = (−x, z, y)`;
- [RIGGING_ANIMATION_GUIDE](RIGGING_ANIMATION_GUIDE.md) and [MATERIAL_TEXTURE_GUIDE](MATERIAL_TEXTURE_GUIDE.md).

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
