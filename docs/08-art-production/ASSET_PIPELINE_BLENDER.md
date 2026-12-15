# EggVerse — Blender Asset Pipeline (architecture)

| Field | Value |
|---|---|
| Document ID | EV-ART-009 |
| Version | 0.1.0 |
| Status | Active (Prompt 06) — extends [06-architecture/ASSET_PIPELINE](../06-architecture/ASSET_PIPELINE.md) |
| Last updated | 2026-12-15 |

## 1. Purpose

The production side of the asset pipeline: how source assets are generated, checked and handed to Roblox. The runtime side (`AssetManifest`, procedural fallback) is in [ASSET_PIPELINE §8](../06-architecture/ASSET_PIPELINE.md#8-asset-manifest-and-blender-readiness-prompt-04-d-048) and is unchanged except for the resolver ([§6](#6-runtime-resolution-prompt-06)).

## 2. Flow

```
manifest (.asset.json) + generator (.py) + material library
        │  evtool.py build <ID>            (host python3)
        ▼
Blender -b --factory-startup  evblend/run.py   (staging folder only)
  generate → stats → deformation/attachment checks → FBX/GLB → .blend → previews → re-import
        │  build.json
        ▼
validate (schema + stats + round trip)  ──fail──▶ exit 1, staging kept, nothing promoted
        │ pass
        ▼
promote: source/ exports/ textures/ previews/ reports/<ID>.build.json (+ sha256) · manifest.geometry
        │
        ▼
owner: Studio 3D Importer / authorised upload → ReplicatedStorage.EggVerseAssets.<folder>.<Model>
        → AssetManifest source = "Imported"   (ROBLOX_ASSET_IMPORT.md)
```

## 3. Folder structure (`assets/blender/`)

| Folder | Content | Git |
|---|---|---|
| `manifests/` | `<ID>.asset.json`, one per asset (hand-authored + `geometry` block written by builds) | tracked |
| `scripts/` | `evtool.py`, `evpipe/`, `evblend/`, `generators/` | tracked |
| `materials/` | `library.json` (families + swatches) | tracked |
| `source/` | `<ID>.blend` (compressed, textures packed; ~95–115 KB each) | tracked |
| `exports/<ID>/` | `<Model>.fbx`, `<Model>.glb`, `<Model>_<Clip>.fbx` | tracked |
| `textures/` | `T_<Model>_Albedo.png` palette atlases (128², ~1.2 KB) | tracked |
| `previews/<ID>/` | views, sheet, turntable, scale and pose sheets (PNG) | tracked |
| `reports/` | `<ID>.build.json` (stats, timings, hashes), `validation.{json,md}` | tracked |
| `reports/*.local.json` | `environment.local.json` (machine paths) | **ignored** |
| `tests/` | `test_pipeline.py` | tracked |
| `rigs/` | reserved for shared archetype skeletons (B-2) | tracked (empty) |
| `.staging/` | in-progress builds, logs | **ignored** |

Binary sizes are small: about 4.9 MB for all tracked outputs of the three prototypes, ~3.7 MB of which is previews. **Git LFS is not needed** (D-062). Revisit LFS only if a single file exceeds ~5 MB; validation warns on exports > 5 MB.

## 4. Coordinate system and units (verified)

| Item | Convention |
|---|---|
| Units | Blender unit system **None**, scale 1.0: **1 Blender unit = 1 stud** |
| Blender axes | Z up; the model faces **−Y** (towards the Blender *Front* view); the model's right is −X |
| Roblox axes | Y up; the model faces **−Z** (`LookVector`); the model's right is +X (`RightVector`) |
| Mapping | `roblox = (−x, z, y)` of Blender — a proper rotation (det +1, no mirroring), unit-tested |
| Origin / pivot | base-centre at (0,0,0): lowest point on z = 0 (Roblox y = 0); becomes `Root` |
| Transforms | object location 0, rotation 0, scale 1 (validated: `xform.unapplied`) |
| FBX | Forward **Z**, Up **Y**, Apply Scalings **FBX Unit Scale**, no leaf bones, Path Mode Copy + Embed Textures, Bake Animation only for animation files (Roblox docs, read 2026-12-15) |
| GLB | glTF Y-up (`export_yup`), so the file's model faces **+Z**, the glTF convention; 1 glTF unit = 1 stud |
| Attachments | Positions travel in the manifest (Roblox space); empties are not exported (D-068) |

**Evidence (DEV-CAL-001, a 4 × 3 × 2-stud asymmetric block):**
- *Blender round trip:* both the FBX and GLB re-import at exactly 4 × 2 × 3 Blender units (= 4 × 3 × 2 studs), 356 triangles, ground at 0.
- *Static GLB read:* POSITION bounds 4.0 × 3.0 × 2.0 (unit test).
- *Studio (no upload):* the exported GLB geometry, rebuilt in Studio with `EditableMesh` using the mapping above, measures 3.9 × 3 × 1.9 studs, i.e. the slab without the letter glyphs, as intended. The red mast sits on Roblox +X, the blue arrow points to −Z, and faces are not inverted.
- *Not yet verified:* what Studio's **3D Importer** does with the FBX/GLB (scale unit, any yaw). This needs an owner-authorised import ([ROBLOX_ASSET_IMPORT §4](ROBLOX_ASSET_IMPORT.md#4-calibration-procedure-owner)).

## 5. Geometry standards and budgets

Roblox **platform limits** (create.roblox.com, updated 2026-12-14):
- ≤ 20,000 triangles per mesh;
- textures ≤ 1024² for UV space;
- one material and one UV set per mesh;
- ≤ 4 bone influences;
- root bone at the origin with no influences;
- one animation per FBX;
- watertight, no n-gons.

**EggVerse targets** (`evpipe/conventions.py`, internal budgets that can be tightened per asset in the manifest):

| Category | Max tris (whole asset) | Max texture | Material slots / mesh | Max bones |
|---|---|---|---|---|
| creature-small (Baby) | 2,000 | 512 | 1 | 20 |
| creature-large (Adult/Guardian) | 5,000 | 1024 | 1 | 40 |
| egg | 800 (EGG-MEADOW manifest: shell 400 + sprout 120) | 256 | 1 | 0 |
| cosmetic | 400 | 256 | 1 | 0 |
| tree | 1,500 | 512 | 1 | 0 |
| bush | 300 | 256 | 1 | 0 |
| rock | 400 | 256 | 1 | 0 |
| prop | 800 | 512 | 1 | 0 |
| building | 6,000 | 1024 | 1 | 0 |
| interactive | 2,500 | 512 | 1 | 4 |
| calibration | 3,000 | 256 | 1 | 0 |

Integrity rules:
- no loose vertices or edges;
- no degenerate faces;
- no duplicate vertices (< 1e-5 studs);
- no non-manifold edges;
- no n-gons;
- outward normals per island;
- island count equals `expectedComponents`;
- UVs within 0–1.

## 6. Runtime resolution (Prompt 06)

`src/client/Art/AssetResolver.luau` (new) is shared by `CreatureModels` and `EggModels`:

1. An entry whose `source = "Imported"` has a template at `ReplicatedStorage.EggVerseAssets.<folder>.<modelName>`, a Model with a BasePart `Root`. That template is cloned with Root as PrimaryPart and pivot at the origin, all parts non-physical, and missing attachments created from `AssetManifest.ATTACHMENT_OFFSETS`.
2. Otherwise the procedural model is built.
3. Otherwise a placeholder is used.

A missing or malformed template logs one warning per asset and falls back. An imported **egg** keeps the procedural pivot: `Root.PivotOffset = (0, heightStuds / 2, 0)`, so callers still place the shell centre (D-070).

Every entry is still `source = "Procedural"`, so gameplay is unchanged. `pipelineId` links `CRT-001` → `CRT-001_S1` and `EGG-MEADOW` → `EGG-MEADOW`, and `tests/specs/AssetPipeline.spec.luau` keeps both sides in sync. Reverting = setting `source` back to `"Procedural"` (or deleting the template).

## 7. Performance (M4, 16 GB, 2026-12-15)

| Asset | Tris | Bones | Build wall time | of which render | Exports |
|---|---|---|---|---|---|
| DEV-CAL-001 | 356 | 0 | 3.0–5.6 s | 2.3–4.9 s | FBX 24 KB, GLB 27 KB |
| EGG-MEADOW | 486 | 0 | 2.8–3.0 s | 2.2–2.3 s | FBX 31 KB, GLB 38 KB |
| CRT-001_S1 | 848 | 10 | 3.8–7.0 s | 3.0–5.5 s | FBX rig 58 KB, Idle 156 KB, Walk 144 KB, GLB 123 KB |
| CRT-001_S1 `--quick` | 848 | 10 | 2.1 s | 0.45 s | (dry run) |

The default render is EEVEE at 512 px with 16 samples:
- 5 views + sheet;
- scale view;
- 8-frame turntable at 256 px;
- 8-pose sheet at 256 px.

A full `evtool.py rebuild` of all three assets (clean, build, validate) took **12.9 s** wall. Timings vary run to run (disk cache, first EEVEE shader compile). Builds are sequential, and staging is removed after promotion (`--keep-staging` keeps it). These are workstation numbers only: they say nothing about mobile or multiplayer performance.

## 8. Cross-references

[BLENDER_SETUP](BLENDER_SETUP.md) · [BLENDER_AGENT_WORKFLOW](BLENDER_AGENT_WORKFLOW.md) · [ASSET_NAMING_CONVENTIONS](ASSET_NAMING_CONVENTIONS.md) · [ASSET_VALIDATION](ASSET_VALIDATION.md) · [ROBLOX_ASSET_IMPORT](ROBLOX_ASSET_IMPORT.md) · [MATERIAL_TEXTURE_GUIDE](MATERIAL_TEXTURE_GUIDE.md) · [RIGGING_ANIMATION_GUIDE](RIGGING_ANIMATION_GUIDE.md)
