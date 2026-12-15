# EggVerse — Asset Naming Conventions

| Field | Value |
|---|---|
| Document ID | EV-ART-010 |
| Version | 0.1.0 |
| Status | Active (Prompt 06) — enforced by `evpipe/conventions.py` and the validator |
| Last updated | 2026-12-15 |

| Thing | Pattern | Example | Checked by |
|---|---|---|---|
| Asset id (stable, never reused) | `CRT-###_S#`, `EGG-NAME`, `CSM-###`, `ENV-…`, `VFX-…`, `DEV-XXX-###` | `CRT-001_S1`, `EGG-MEADOW`, `DEV-CAL-001` | `id.format` |
| Manifest file | `<ID>.asset.json` | `CRT-001_S1.asset.json` | `id.filename` |
| Model name (Roblox) | PascalCase, = `AssetManifest.modelName` | `Sproutling`, `MeadowEgg` | `name.model`, Lune spec |
| Mesh object | `SM_<Model>` or `SM_<Model>_<Part>` | `SM_MeadowEgg_Shell` | `name.mesh` |
| Armature object | `RIG_<Model>` | `RIG_Sproutling` | build |
| Material | `M_<Model>` (one per asset, shared by its meshes) | `M_Sproutling` | build |
| Texture | `T_<Model>_<Slot>.png` (`Albedo`, later `Normal`, `Roughness`, `Emissive`) | `T_Sproutling_Albedo.png` | build |
| Bone | PascalCase, optional `_L` / `_R` side, optional `_<n>` chain index; root bone exactly `Root` | `Leaf_L`, `Tail_2` | `rig.bone_name`, `rig.root` |
| Action (clip) | `<Model>_<Clip>`; clip ∈ Idle, Walk, Ability, Celebrate, Sleepy, Spawn | `Sproutling_Idle` | `anim.clip` |
| Animation export | `<Model>_<Clip>.fbx` (one clip per file) | `Sproutling_Walk.fbx` | `anim.export` |
| Attachment marker | D-056 set: `RootAttachment`, `HeadAttachment`, `OverheadAttachment`, `BackAttachment`, `MouthAttachment`, `TrailAttachment0/1` | — | `attach.name` |
| Live attachment aliases | `RootAttachment`→`Aura`, `OverheadAttachment`→`Overhead`, `MouthAttachment`→`Mouth` | — | Lune spec |
| Blender collections | `EXPORT` (exported), `REF` (scale refs), `PREVIEW` (camera/lights), `TEST` (test props) | — | build |
| Scale reference | `REF_Avatar` (5 studs, not exported) | — | — |
| Test props | `TEST_<Name>` in `TEST`, never exported | `TEST_Cosmetic` | — |
| Source / exports | `source/<ID>.blend`, `exports/<ID>/<Model>.{fbx,glb}` | — | `file.*` |
| Previews | `previews/<ID>/<Model>_<view>.png` (`front`, `right`, `rear`, `threeq`, `top`, `sheet`, `scale`, `turntable`, `poses`) | — | — |
| Roblox runtime path | `ReplicatedStorage.EggVerseAssets.<Creatures/Eggs/Cosmetics>.<Model>` | `…Creatures.Sproutling` | `AssetResolver` |

Local paths and Roblox asset ids are separate fields: `exports[].path` versus `roblox.modelAssetId` / `roblox.animationAssetIds`. Ids are digits only, `null` until an owner upload is recorded, and never invented.
