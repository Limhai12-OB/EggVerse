# Sproutling production revision 0.2.0 — Roblox Studio import checklist

| Field | Value |
|---|---|
| Document ID | EV-ART-017 |
| Version | 0.1.0 |
| Status | **Do not start until the owner approves the production model** (Prompt 07.1 final visual review gate) |
| Last updated | 2026-12-16 |

One checklist for every file the production Sproutling needs in Roblox. The owner performs the steps that create Roblox assets (Studio 3D Importer, Save to Roblox). The agent does not upload anything, and does not retry the failing Open Cloud upload through Studio MCP (D-080). After the owner reports the new ids, the agent verifies them by inspection and playback, then integrates them.

Work in the private experience **EggVerse** (place 76241524178831). Do not publish the experience. Keep `places/EggVerse-dev.rbxl` untouched as the local backup.

## 0. Before you start

- [ ] Owner approval of the production model is recorded (reply to the Prompt 07.1 review gate).
- [ ] `git pull`. The files below must match the commit that was approved.
- [ ] Studio is open on EggVerse, Rojo is connected (`rojo serve`), and you are signed in as the experience owner (asset ownership must match: D-081).

## 1. Files

All paths are relative to the repository root.

| # | File | What it is | Action |
|---|---|---|---|
| 1 | `assets/blender/exports/CRT-001_S1/Sproutling.fbx` | Skinned mesh `SM_Sproutling` (3,368 tris) + `RIG_Sproutling` (10 bones), texture embedded | **Import** with the 3D Importer (§2) |
| 2 | `assets/blender/textures/T_Sproutling_Albedo.png` | 512×512 albedo atlas (same image as the one embedded in 1) | Only if the importer does not create the texture (§2 step 6) |
| 3 | `assets/blender/exports/CRT-001_S1/Sproutling_Hatch.rbxm` | KeyframeSequence, 1.60 s, not looped, Action | **Save to Roblox** (§3) |
| 4 | `assets/blender/exports/CRT-001_S1/Sproutling_Ability.rbxm` | KeyframeSequence, 0.80 s, not looped, Action, marker `Cast` at 0.367 s | **Save to Roblox** (§3) |
| 5 | `assets/blender/exports/CRT-001_S1/Sproutling_Celebrate.rbxm` | KeyframeSequence, 0.60 s, not looped, Action | **Save to Roblox** (§3) |
| — | `Sproutling_Idle.rbxm`, `Sproutling_Walk.rbxm` | Already published: Idle `140125951536232`, Walk `96425174223682`. Rebuilt from 0.2.0 with identical bytes | **Do not re-upload.** Never use `75070291997757` |
| — | `Sproutling_*.fbx` (animation FBX), `Sproutling.glb` | Pipeline round-trip / alternate formats | Not needed in Studio |

## 2. Mesh and texture (3D Importer)

1. Rename the existing template: `ReplicatedStorage.EggVerseAssets.Creatures.Sproutling` → **`SproutlingPrototype`**. Keep it; it is the fallback and the comparison until production acceptance.
2. Avatar tab → **Import 3D** → `Sproutling.fbx`. Use the same settings as the 06.1 Sproutling import (ROBLOX_ASSET_IMPORT §3 and §6.2):
   - Rig Type = **Custom** (keep the bones; not R15).
   - Leave **"Import only as model" off**, so the bones are kept.
   - Do not change the scale (1 stud = 1 unit).
3. Check the preview before confirming:
   - about 2.45 studs tall;
   - faces −Z;
   - feet on the ground;
   - texture visible;
   - 10 bones.
4. Import. Note the new **MeshId** and **TextureID**.
5. Package it exactly like the prototype, as `ReplicatedStorage.EggVerseAssets.Creatures.Sproutling` (a Model):
   - `Root` Part: 1×1×1, Anchored, CanCollide off, Transparency 1, at the Root bone (the mesh base) = origin, **PrimaryPart**;
   - `SM_Sproutling` MeshPart (with its Bones) whose base sits on y = 0;
   - `AnimationController` › `Animator`;
   - keep the importer's `InitialPoses` folder;
   - model pivot at (0, 0, 0).
6. If the MeshPart shows no texture, upload `T_Sproutling_Albedo.png` (Asset Manager → Bulk Import) and set it as `SM_Sproutling.TextureID`.
7. Tell the agent the **MeshId** and **TextureID** (numbers only).

## 3. New animations (Insert from File → Save to Roblox)

Repeat for **Hatch**, **Ability** and **Celebrate**, one at a time:

1. Right-click Workspace → **Insert from File…** → `Sproutling_<Clip>.rbxm`. A `KeyframeSequence` named `Sproutling_<Clip>` appears.
2. Right-click it → **Save to Roblox…** → title `Sproutling_<Clip>`, creator = **you** (the experience owner) → Submit. Copy the id.
3. Leave the KeyframeSequence in Workspace until the agent has verified the id; the agent removes it afterwards (as in 06.2).
4. Upload each clip **once**. If a dialog fails, report the error instead of retrying blindly (duplicates are permanent).
5. Tell the agent the three ids and which clip each belongs to. The agent verifies each id **by playback** (length, loop flag, motion) before recording it. Names alone are not trusted (06.2 duplicate lesson).

## 4. What the agent does after receiving the ids (not before)

1. Verify the mesh:
   - size about 1.68 × 2.45 × 1.64 studs (X × Y × Z);
   - 10 bones with the original names;
   - texture loads;
   - creator = owner.
2. Play the **existing** Idle/Walk ids and the three new ids on the production mesh (Edit mode + playtest):
   - lengths 2.0 / 1.0 / 1.6 / 0.8 / 0.6 s;
   - the Cast marker fires;
   - no deformation errors.
3. Record the ids in `assets/blender/manifests/CRT-001_S1.asset.json`:
   - `roblox.meshAssetIds` / `textureAssetIds`;
   - `animationAssetIds` Hatch/Ability/Celebrate;
   - provenance;
   - move the prototype ids under `liveRevision`.
4. Extend `AssetManifest`/`CreatureAnimator` for one-shot clips:
   - Hatch on reveal;
   - Ability on Vine Call (VFX on `Cast`);
   - Celebrate on reward;
   - all skipped under reduced motion;
   - Idle/Walk unchanged, and the procedural fallback kept.
5. Tests, full gameplay regression playtest, save → close → reopen, docs, commit and push.
6. `SproutlingPrototype` stays until the owner accepts the production revision in game.

## 5. Not covered here

- Concepts B (Bloom Bud) and C (Eggshell Sprout) are preserved designs only. They need no import.
- Evolution stages and other creatures are out of scope (Prompt 07.2 and later).
