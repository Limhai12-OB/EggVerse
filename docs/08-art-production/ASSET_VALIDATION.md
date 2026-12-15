# EggVerse — Asset Validation

| Field | Value |
|---|---|
| Document ID | EV-ART-011 |
| Version | 0.1.0 |
| Status | Active (Prompt 06) |
| Last updated | 2026-12-15 |

## 1. Commands and outputs

| Command | Needs Blender | What it checks |
|---|---|---|
| `evtool.py build <ID>` | yes | schema + measured stats + round trip, **before** promotion |
| `evtool.py validate --static` | no | all manifests, cross-asset uniqueness, files, recorded stats, hashes, GLB/FBX/PNG headers |
| `evtool.py test` | no | 28 unit tests of the validator, conventions and CLI safety |
| `lune run tests/run.luau AssetPipeline` | no | runtime `AssetManifest` ↔ Blender manifests |

Reports are written to `assets/blender/reports/validation.json` (machine-readable) and `validation.md` (human-readable). Errors make the command exit **1**; warnings do not. CI runs `scripts/check.sh assets`.

## 2. Manifest schema (v1)

Required fields:
- `schemaVersion` (1)
- `id`
- `displayName`
- `modelName`
- `category` (see [ASSET_PIPELINE_BLENDER §5](ASSET_PIPELINE_BLENDER.md#5-geometry-standards-and-budgets))
- `version` (semver)
- `source{blend, generator}`
- `concept[]`
- `exports[{format fbx|glb, contents mesh|rig|animation, clip?, path}]`
- `dimensions{targetHeightStuds, tolerance, heightMesh?, expectedRobloxSize?}`
- `pivot` (base-centre|centre)
- `collision{mode none|box|hull|precise}`
- `materials[]`
- `textures[{path, size, kind}]`
- `attachments[{name, position (Roblox studs), alias?}]`
- `roblox{modelAssetId, animationAssetIds, localImport, uploadedBy, uploadedOn}`
- `status{production prototype|review|approved|deprecated, validation, approvedBy}`
- `license{type original|cc0|cc-by|licensed, author, thirdParty[]}`

Optional fields:
- `meshes[{name, maxTriangles}]`
- `expectedComponents`
- `budget{maxTriangles}`
- `rig{bones[], …}`
- `animations[{clip, frames, fps 24|30|60, loop}]`
- `devOnly`
- `description`

`geometry` is written by builds.

## 3. Checks

| Area | Code(s) | Level |
|---|---|---|
| Schema / types / enums | `schema.*` | error |
| Id format, filename, uniqueness | `id.format`, `id.filename`, `id.duplicate` | error |
| Names (model, mesh, bones) | `name.model`, `name.mesh`, `name.duplicate`, `rig.bone_name` | error |
| Files exist, repo-relative | `file.missing`, `file.path` (missing concept art = warning) | error |
| Stale files (hash ≠ last build) | `file.stale` | error |
| Triangles vs platform / category / per mesh | `geo.platform_tris`, `geo.budget_tris`, `geo.mesh_tris` | error |
| Integrity | `geo.loose_verts`, `geo.loose_edges`, `geo.degenerate`, `geo.duplicates`, `geo.non_manifold`, `geo.ngons`, `geo.normals`, `geo.components` | error |
| UVs | `uv.missing`, `uv.range`, `uv.layers` | error |
| Materials | `material.slots` (> 1 per mesh), `material.none` | error |
| Textures | `texture.size` (> 1024), `texture.budget`, `texture.size_mismatch`, `texture.format`; `texture.pot` | error / warning |
| Transforms | `xform.unapplied`, `rig.transform` | error |
| Dimensions / pivot | `dim.height`, `dim.size`, `pivot.ground`; `pivot.centre` | error / warning |
| Rig | `rig.root`, `rig.missing_bones`, `rig.bone_budget`, `rig.influences` (> 4), `rig.root_influence`, `rig.unweighted`; `rig.extra_bones` | error / warning |
| Animation | `anim.clip`, `anim.no_rig`, `anim.frames`, `anim.fps`, `anim.export`, `anim.missing`, `anim.length`, `anim.nan`, `anim.static`; `anim.loop`, `anim.ground`, `anim.extreme` | error / warning |
| Attachments | `attach.name`, `attach.duplicate`, `attach.missing` (creatures), `attach.scene`, `attach.mismatch`, `attach.follow`; `attach.static` | error / warning |
| Exports | `export.scale` (round-trip size), `export.triangles`, `export.bones`, `export.animation`, `export.format`, `export.glb_bounds`, `export.glb_anims`; `export.size` (> 5 MB) | error / warning |
| Roblox ids | `roblox.id` (digits only), `roblox.provenance` (uploadedBy/On required) | error |
| Status / licence | `status.approval` (approvedBy), `license.type`, `license.thirdParty` | error |

## 4. Current result (2026-12-15)

`validate --static`: **PASS, 3 assets, 0 errors, 0 warnings.** `test`: 28/28. Lune `AssetPipeline.spec`: 6/6.

During development the validator caught real problems, each fixed in the generator rather than suppressed:
- a duplicate vertex between two egg leaves;
- a wrong island count;
- the GLB round trip counting importer bone-shape helpers;
- a pose leaking between clips;
- a walk foot sinking below the ground (warning).

## 5. Not validated here

- Studio importer behaviour (pending an owner import).
- In-game appearance under Roblox lighting and on devices.
- Mobile performance.
- Final art approval.
