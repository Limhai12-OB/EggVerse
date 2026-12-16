# Sproutling (CRT-001_S1) production revision 0.2.0 — final visual review gate

| Field | Value |
|---|---|
| Document ID | EV-ART-016 |
| Version | 0.1.0 |
| Status | **Awaiting owner approval of the production model.** Nothing was uploaded; the runtime still uses revision 0.1.0 |
| Last updated | 2026-12-16 |

Prompt 07.1, after the owner approved concept A "Sunny Bean" (D-082). This is the review report the owner asked for before anything is published or replaced. The acceptance report follows after import and runtime integration.

## 1. What was built

- **Generator:** `assets/blender/scripts/generators/crt_001_s1.py`. It is deterministic; `python3 assets/blender/scripts/evtool.py build CRT-001_S1` rebuilds everything.
- **Shared rig:** `generators/sproutling_rig.py` holds the 10 bones and the published Idle/Walk keys, unchanged. The prototype generator is archived as `crt_001_s1_prototype.py`.
- **Painter:** `evblend/paint.py` paints the albedo atlas by UV rasterisation.
- **Review renders:** `assets/blender/scripts/previews/sproutling_review.py` (Cycles, the same studio rig as the concepts).
- **Parts:** the mesh has ten closed parts in one `SM_Sproutling`:
  - bean body;
  - two eyes;
  - two feet;
  - stem;
  - two leaves (wider, curved, asymmetric halves, painted veins);
  - curled tendril tail;
  - tail-tip bud.
- **Painted in the atlas:** mouth, blush, belly and back markings.

### Owner refinements, item by item

| Request | Result |
|---|---|
| Keep the rounded body, expressive eyes, blush, small mouth and two-leaf silhouette | Kept. Concept A body function reused; eyes slightly larger (0.28 × 0.36 studs) with two painted glints and a lower iris glow |
| Wider, more organic, gently curved head leaves | Width 0.50 (concept 0.40); S-curved midrib, cupped edges, tip curl, 7% asymmetric halves, lens cross-section (thick midrib, thin edge) |
| Better botanical leaf detail, not too complex | Painted midrib and four pairs of side veins; darker edge; lighter, desaturated underside |
| Small tail-tip bud | Closed three-petal bud with pointed green sepals, soft coral (#F2A08C → #FAD5C6), not neon |
| Better rear silhouette and botanical markings | Tail curl enlarged and turned 35° so the loop and bud read from behind; three back leaf markings with lighter midribs, crisper edges |
| Organic feet | Bean-shaped feet: flat sole, wider toes, slight toe upturn, 10° outward splay, two painted toe creases |
| Better body gradient and cream-belly transition | Three-stop vertical gradient (#8CC663 → #A8D879 → #BDE491), soft seat shading, wide feathered belly edge with a deeper cream at the bottom |
| No excess gloss, neon or noise | Roughness 0.62, no metal, no clear coat; palette within the approved family |
| Readable at gameplay distance and 64 px | See `Sproutling_gameplay_scale.png` (follower scale ×1.35 next to a 5-stud avatar block and the Meadow Egg; 64 px portrait at ×4 and true size) |

## 2. Measured results (build report `assets/blender/reports/CRT-001_S1.build.json`)

| Metric | Value | Limit |
|---|---|---|
| Triangles | **3,368** (1,704 vertices) | ≤ 4,000 (D-069 Sproutling exception) |
| Meshes / materials | **1 / 1** (`SM_Sproutling`, `M_Sproutling`) | 1 / 1 |
| Texture | **1 × 512 × 512** PNG (`T_Sproutling_Albedo.png`, sRGB albedo) | 1 × 512² |
| Bones | **10**, unchanged names, hierarchy and rest positions | 10 (existing) |
| Max bone influences | **2** | ≤ 4 |
| Size (Roblox X × Y × Z) | **1.68 × 2.45 × 1.64 studs** | height 2.4 ± 5% |
| Topology | 10 closed parts; 0 non-manifold edges, 0 duplicate vertices, 0 degenerate faces, 0 n-gons, 0 inverted parts; one UV set, all UVs in 0–1 | — |
| Pivot / transforms | Base-centre at the origin; object and armature transforms applied | — |
| Attachments | All 7 D-056 markers at their existing manifest positions; a test cosmetic on HeadAttachment follows all clips with 0.0 drift | — |
| Clips | Idle 61 f (2.00 s, loop), Walk 31 f (1.00 s, loop), Hatch 49 f (1.60 s), Ability 25 f (0.80 s, `Cast` at f 12 = 0.367 s), Celebrate 19 f (0.60 s) | 30 fps |
| Deformation (max vertex travel) | Idle 0.18, Walk 0.28, Hatch 0.94, Ability 0.92, Celebrate 0.59 studs; nothing below the ground; no NaN | warning > 1.5 |
| Export round trip | FBX rig and 5 animation FBX files + GLB re-imported: 3,368 triangles, 10 bones, same size | — |
| Validation | `evtool.py build`: **pass, 0 errors, 0 warnings**. `evtool.py validate`: 3 assets, 0 errors, 0 warnings. `evtool.py test`: **33 tests OK** | — |

### Published animation compatibility

- **Byte identity.** `Sproutling_Idle.rbxm` and `Sproutling_Walk.rbxm` rebuilt from the production `Sproutling.glb` are byte-identical to the sources of the published Idle `140125951536232` and Walk `96425174223682`:
  - Idle SHA-256 `fa87a5dd…a72`;
  - Walk SHA-256 `eca684b6…8b9`.
  
  A `.rbxm` encodes rest⁻¹ · pose for every bone, so identical bytes prove identical bone rest transforms and keys. The hashes are now locked in the manifest and tested.
- **Blender playback.** The clips were played on the production mesh in Blender (contact sheets below).
- **Studio playback, temporary in-memory test (2026-12-16).**
  - Built the production geometry, 10 bones and skin weights from `Sproutling.glb` as an `EditableMesh` → `MeshPart` in edit mode. Size 1.680 × 2.453 × 1.644; 2,019 vertices (split at UV seams); 3,368 triangles. No texture, no upload.
  - Played the **published** ids on it with an `AnimationController`/`Animator`:
    - Idle `140125951536232`: length 2.000 s, looped; Head 3°, leaves 8°, Tail_2 14°, Body bob 0.035.
    - Walk `96425174223682`: length 1.000 s, looped; leaves 11.6°, Body bob 0.117, alternating feet, Foot_R 20° at 0.5 s.
  - A screenshot showed the skinned mesh deforming (lifted foot, swung leaves).
  - The test model and the temporary data module were then deleted; the place was not saved and the live template is unchanged.
  - Playback on the **imported** production asset is still checklist step §4.2.

### New one-shot clips (`.rbxm`, inspected with Lune)

| File | Class | Loop | Priority | Keyframes | Length | Marker |
|---|---|---|---|---|---|---|
| `Sproutling_Hatch.rbxm` | KeyframeSequence | false | Action | 49 | 1.600 s | — |
| `Sproutling_Ability.rbxm` | KeyframeSequence | false | Action | 25 | 0.800 s | `Cast` at 0.367 s |
| `Sproutling_Celebrate.rbxm` | KeyframeSequence | false | Action | 19 | 0.600 s | — |

Secondary motion on the existing bones:
- leaves lag and overshoot (lift, sweep, twist);
- the tail whips and wags with Tail_1/Tail_2 follow-through;
- the sprout bends ahead of the head.

No bone was added.

## 3. Preview files

Directory: `/Users/macbookpro/Developer/EggVerse/assets/blender/previews/CRT-001_S1/production/`

```bash
open /Users/macbookpro/Developer/EggVerse/assets/blender/previews/CRT-001_S1/production
```

| File | Content |
|---|---|
| `Sproutling_threeq_hero.png` | Three-quarter hero render, 1200 px |
| `Sproutling_front.png`, `Sproutling_side.png`, `Sproutling_rear.png` | Beauty renders, 900 px |
| `Sproutling_wireframe.png` | Triangle wireframe over clay, four views, with counts |
| `Sproutling_rig.png` | Bones (orange) and attachments (blue) inside the translucent mesh, three views |
| `Sproutling_atlas.png` | The 512² atlas, and the atlas with the UV layout drawn on it |
| `Sproutling_vs_prototype.png` | Revision 0.1.0 prototype vs production, same scale and light, four views |
| `Sproutling_vs_concept.png` | Approved concept A vs production, same scale and light, four views |
| `Sproutling_gameplay_scale.png` | 5-stud avatar block, Meadow Egg, prototype, production at follower scale ×1.35; 64 px portrait |
| `Sproutling_anim_{Idle,Walk,Hatch,Ability,Celebrate}.png` | Animation contact sheets (sampled frames, labelled) |
| `review_stats.json` | Measured counts written by the review script |

**Other folders:**
- the pipeline's standard previews (turntable, pose sheet, scale view) are in `assets/blender/previews/CRT-001_S1/`;
- the concept renders are in `…/concepts/`;
- the archived prototype renders are in `…/prototype/`.

## 4. Not verified (honest limits)

- Roblox import of the production asset (3D Importer), its textured look under Roblox lighting, and playback on the imported asset. These wait for approval and the owner import (checklist). Only the in-memory test above was run.
- The three new one-shot clips have not been played in Studio: they are unpublished; they were checked in Blender playback and by inspecting the `.rbxm` files.
- Mobile devices, real DataStores, multiplayer, and 12-player performance with 36 followers: not tested.
- The rig render shows `MouthAttachment` about 0.3 studs in front of the face. That is the existing manifest position, left unchanged (see DECISION_LOG 3.9).

## 5. Next steps after approval

1. The owner follows [SPROUTLING_PRODUCTION_IMPORT_CHECKLIST](SPROUTLING_PRODUCTION_IMPORT_CHECKLIST.md) and reports:
   - the mesh id;
   - the texture id;
   - three animation ids.
2. The agent then:
   - verifies each id by inspection and playback;
   - records them;
   - adds runtime one-shot playback (reduced motion skips it), keeping the procedural fallback;
   - runs the tests, the gameplay regression, and save/reopen;
   - writes the acceptance report;
   - commits and pushes.
