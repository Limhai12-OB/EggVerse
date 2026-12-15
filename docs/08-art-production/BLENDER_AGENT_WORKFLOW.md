# EggVerse — Blender Agent Workflow

| Field | Value |
|---|---|
| Document ID | EV-ART-008 |
| Version | 0.1.0 |
| Status | Active (Prompt 06) |
| Last updated | 2026-12-15 |

## 1. Purpose

The exact commands and rules an AI agent (or a person) follows to make, check and hand over 3D assets. Everything runs from the repository root with the system `python3`; Blender runs headless.

## 2. Commands

| Goal | Command | Notes |
|---|---|---|
| Verify the environment | `python3 assets/blender/scripts/evtool.py doctor` | Finds Blender, prints version/Python/exporters ([BLENDER_SETUP](BLENDER_SETUP.md)) |
| List assets | `python3 assets/blender/scripts/evtool.py list` | id, model name, category, version, production/validation status |
| Generate one | `python3 assets/blender/scripts/evtool.py build EGG-MEADOW` | generate → stats → export → .blend → previews → re-import → validate → **promote only if valid** |
| Generate all | `python3 assets/blender/scripts/evtool.py build --all` | Sequential (memory-safe on 16 GB) |
| Cheap iteration | `… build CRT-001_S1 --quick` | 256 px, 2 views, 8 samples |
| Render only | `… render CRT-001_S1` | Same as `build`: previews are part of every build, so they can never drift from the exports |
| Export / check only | `… build CRT-001_S1 --dry-run --keep-staging` | Everything in `assets/blender/.staging/…`; nothing promoted |
| Validate (no Blender) | `python3 assets/blender/scripts/evtool.py validate --static` | Manifests, files, recorded stats, hashes, GLB/PNG headers → `reports/validation.{json,md}` |
| Tests | `python3 assets/blender/scripts/evtool.py test` | 28 unit tests (stdlib) |
| Clean | `python3 assets/blender/scripts/evtool.py clean` | Removes staging, caches, `.blend1`; **never** tracked outputs |
| Rebuild everything | `python3 assets/blender/scripts/evtool.py rebuild` | clean → build --all → validate |
| CI parity | `scripts/check.sh assets` (part of `scripts/check.sh`) | Tests + static validation; CI has no Blender |

Exit codes:
- **0** ok
- **1** validation failed
- **2** environment or usage error (e.g. Blender not found)
- **3** refused: the asset is approved, so pass `--allow-approved` only after owner sign-off
- **4** the Blender build failed; the log is kept in staging

## 3. Safety rules built into the tool

1. **Staging first.** A build writes only to `assets/blender/.staging/<ID>-<time>/`. Tracked files change only after validation passes, so a failed generation never overwrites earlier or approved files.
2. **Approved assets are protected.** `status.production = "approved"` blocks rebuilds unless `--allow-approved` is passed (unit-tested).
3. **Hashes.** Every promoted file's SHA-256 is recorded in `reports/<ID>.build.json`. `validate` reports `file.stale` if an export was edited by hand.
4. **No network, no uploads.** The pipeline never talks to Roblox. Uploads are an owner action ([ROBLOX_ASSET_IMPORT](ROBLOX_ASSET_IMPORT.md)).
5. **Factory startup.** Blender runs with `--factory-startup`, so user add-ons and preferences cannot change the results.

## 4. Adding an asset

1. Write `assets/blender/manifests/<ID>.asset.json` (copy a prototype; schema in [ASSET_VALIDATION §2](ASSET_VALIDATION.md#2-manifest-schema-v1)). Keep `roblox.*` ids `null`.
2. Write `assets/blender/scripts/generators/<id>.py` with a `build(ctx)` function. Use `evblend.geo` shapes, `ctx.material([...])` (one palette atlas), `ctx.mesh(...)`, `ctx.attachments(...)`, and `evblend.rig` for rigs. Return `{"meshes": [...], "armature": arm?, "actions": {...}, "ref_avatar": x?}`.
3. Add any new colours to `assets/blender/materials/library.json` ([MATERIAL_TEXTURE_GUIDE](MATERIAL_TEXTURE_GUIDE.md)).
4. `evtool.py build <ID>`. Fix every error, then review the previews in `assets/blender/previews/<ID>/`.
5. If the asset backs gameplay content, add `pipelineId` to its `AssetManifest.luau` entry. `tests/specs/AssetPipeline.spec.luau` then enforces model name, height, folder and attachment parity.
6. `scripts/check.sh`, then commit the manifest, generator, `.blend`, exports, texture, previews and build report together.

## 5. Library layout (`assets/blender/scripts`)

| Module | Runs in | Role |
|---|---|---|
| `evtool.py` | host python3 | CLI: discovery, staging, validation, promotion, reports |
| `evpipe/conventions.py` | both | ids, names, axes, budgets, tolerances |
| `evpipe/manifest.py` | both | schema + stats validation (pure functions) |
| `evpipe/report.py` | host | build-consistency, static file checks, JSON/MD reports |
| `evblend/scene.py` | Blender | scene init (units None, 1 BU = 1 stud), collections EXPORT/REF/PREVIEW/TEST, empties, `REF_Avatar` |
| `evblend/geo.py` | Blender | watertight lathe / ellipsoid / box / cylinder / cone / tube / leaf; `MeshBuilder` (swatch + weights per part) |
| `evblend/materials.py` | Blender | palette atlas, single material, UVs, mesh object creation |
| `evblend/rig.py` | Blender | armature, skinning, actions, keys (slotted-action aware) |
| `evblend/stats.py` | Blender | geometry/UV/rig/animation/attachment statistics, deformation and attachment-follow checks |
| `evblend/render.py` | Blender | orthographic views, sheets, turntable, pose sheet, scale view |
| `evblend/export.py` | Blender | FBX/GLB with EggVerse settings; round-trip re-import |
| `evblend/run.py` | Blender | build entry point (called by `evtool.py`) |

## 6. What an agent must not do

- Upload, publish or insert assets into a Roblox place without explicit owner authorization.
- Invent Roblox asset ids: they stay `null` until an upload is recorded with `uploadedBy` / `uploadedOn`.
- Edit exports by hand: change the generator and rebuild.
- Use Toolbox, Creator Store or other games' assets, or copy protected designs.
- Mark an import, animation or Studio test as passed without evidence.
