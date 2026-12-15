# EggVerse — Rigging & Animation Guide

| Field | Value |
|---|---|
| Document ID | EV-ART-014 |
| Version | 0.1.0 |
| Status | Active (Prompt 06) — conventions proven on the CRT-001_S1 prototype only |
| Last updated | 2026-12-15 |

## 1. Skeleton conventions (D-067)

| Rule | Value |
|---|---|
| Armature object | `RIG_<Model>`, identity transform, in `EXPORT` |
| Root bone | `Root` at (0,0,0), parent of everything, **no skin weights** (Roblox requirement), never animated in clips |
| Core bones | `Body` (hips/torso) → `Head` → extras (`Sprout`, `Ear_L/R`, `Leaf_L/R`); limbs `Foot_L/R`, `Arm_L/R`, `Wing_L/R`; tails `Tail_1..n` |
| Sides | `_L` = the model's left (Blender +X), `_R` = model's right (Blender −X, Roblox +X) |
| Budget | Baby ≤ 20 bones; large ≤ 40 |
| Weights | ≤ 4 influences per vertex (prototype uses ≤ 2); every vertex weighted; rigid parts (eyes, leaves, feet) 100 % to one bone; body↔head blended with a smoothstep band |
| Rest pose | The modelled pose; bone scale 1, no rotation on the armature object |
| Bone axes | Y along the bone, roll 0 (FBX exported with primary Y / secondary X) |

## 2. Animation conventions

| Rule | Value |
|---|---|
| Frame rate | **30 fps** (24/60 allowed by the validator) |
| Clip names | `<Model>_<Clip>`; clips = AssetManifest slots Idle, Walk, Ability, Celebrate (+ Sleepy, Spawn) |
| Loops | Last frame equals first (Idle 1–61, Walk 1–31); validated `loopsCleanly` |
| Root motion | **None.** Clips are in place; gameplay moves the model (`FollowerController`) |
| Channels | Rotation + location only. **No bone scale keys** (Roblox bone animation is CFrame-based) |
| Every clip keys every animated bone | Unkeyed bones keep the previous clip's pose. The validator caught this on the prototype (Idle inherited Walk's feet) |
| Ground | Feet never sink below z = 0 (`anim.ground` warning) |
| Export | One FBX per clip (`<Model>_<Clip>.fbx`, Bake Animation on); rig FBX without animation; the GLB carries all clips |
| Cosmetics | Attach to D-056 attachments; Head/Overhead/Mouth follow `Head`, Back/Root/Trail follow `Body` |

## 3. Prototype rig: CRT-001_S1 (verified in Blender, 2026-12-15)

The rig has 10 bones:
- `Root`
- `Body`
- `Head`
- `Sprout`
- `Leaf_L`, `Leaf_R`
- `Tail_1`, `Tail_2`
- `Foot_L`, `Foot_R`

It skins one 848-triangle mesh with at most 2 influences, 0 unweighted vertices and 0 Root-weighted vertices.

| Check | Result |
|---|---|
| Idle (61 f) | max vertex travel 0.167 studs, ground min z 0.000, no NaN, loops cleanly |
| Walk (31 f) | max vertex travel 0.255 studs, ground min z 0.000, no NaN, loops cleanly |
| Cosmetic follow test | `TEST_Cosmetic` (gold flower) on `HeadAttachment`: offset drift 0.0 while the attachment travels 0.115 studs |
| Export round trip | Rig FBX, Idle FBX, Walk FBX and GLB re-import with 10 bones and 848 triangles at the same size; the GLB holds both actions |
| Previews | `previews/CRT-001_S1/Sproutling_poses.png` (4 frames × 2 clips) |
| Roblox | **Not tested**: needs an owner import ([ROBLOX_ASSET_IMPORT §6](ROBLOX_ASSET_IMPORT.md#6-importing-a-game-asset-after-calibration)); runtime animation playback is Prompt 07 scope |

## 4. Not covered yet

Shared archetype skeletons for Emberpup and Puddlet, the Ability and Celebrate clips, face expressions (texture swaps), evolution stages, and animation priorities and blending in Roblox (Animation Graphs are the current Roblox recommendation).
