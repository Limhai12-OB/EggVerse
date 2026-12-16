# EggVerse — Creature Art Guide

| Field | Value |
|---|---|
| Document ID | EV-ART-001 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review (D-056) |
| Last updated | 2026-12-15 |

## 1. Purpose

Turn the creature design language in [ART_DIRECTION §4](../03-experience/ART_DIRECTION.md#4-creature-design-language-p) into production-ready direction for the three starters. These are **2D concepts only**: no final 3D models, rigs or animations exist yet.

**Concept sheets:**
- `design/creatures/sproutling-concept.svg`
- `design/creatures/emberpup-concept.svg`
- `design/creatures/puddlet-concept.svg`
- `design/creatures/starter-lineup.svg`

Each sheet has PNG previews in `design/previews/creatures__*.png`.

## 2. Universal rules

1. **Silhouette first.** Each species must be identifiable as a black shape at 32 px and at 30 studs on a phone. Each sheet includes a 128 / 64 / 32 px silhouette test.
2. **One base shape per species**, chosen from the element motif:
   - Nature: circle / bean + leaves;
   - Fire: cloud / scallop + triangles;
   - Water: droplet + fins;
   - the other elements follow ART_DIRECTION §4.
3. **Head ≈ 55–65 % of body height at Baby stage.** Eyes are large, with a white catch-light. Cheeks blush.
4. **Palette:** at most 5 colours + outline per species. The main fill is the element fill or a tint of it; the belly is light; the accents are the element ink.
5. **Materials:** matte, smooth and softly painted. No photoreal fur, scales or skin, and no metalness. Emissive (Neon) is used only on small cores, under 5 % of the surface.
6. **Original designs only:** run the originality checklist (ART_DIRECTION §9) on every species before modelling.

## 3. Scale and stages

| Stage | Scale factor | Height (starters) | Status |
|---|---|---|---|
| Baby | 1.0 | 2.4 studs (`AssetManifest heightStuds`) | Slice (procedural placeholder today) |
| Juvenile | 1.25 | ≈ 3.0 studs | Future |
| Adult | 1.5 | ≈ 3.6 studs | Future |

The Roblox avatar is about 5 studs. ART_DIRECTION §4 lists 60 / 80 / 100 %, and ASSET_PIPELINE §3 lists 1.0 / 1.25 / 1.5. **Proposal:** use the ASSET_PIPELINE ratios, which are already applied via `Model:ScaleTo`, and update ART_DIRECTION once the owner approves.

## 4. Attachment points (unified proposal, D-056)

There are three naming sets today: ART_DIRECTION §4, ASSET_PIPELINE §3, and the live `AssetManifest` (`Aura`, `Overhead`, `Mouth`). The proposal below unifies them:

| Attachment | Parent | Purpose | Live alias today |
|---|---|---|---|
| `RootAttachment` | Root part, ground centre | Aura emitters (Leaf Swirl), shadow | `Aura` |
| `HeadAttachment` | Head top | Hats and head cosmetics | — |
| `OverheadAttachment` | HeadAttachment + 1 stud | Nameplate, emotes | `Overhead` |
| `BackAttachment` | Back centre | Back cosmetics (wings, packs) | — |
| `MouthAttachment` | Mouth / emitter point | Ability VFX origin | `Mouth` |
| `TrailAttachment0` / `1` | Tail base / tip, or the body sides | Trails | — |

During migration, both the old and new names are kept, so `AssetManifest` consumers don't break. The code change belongs to a later engineering milestone.

## 5. Starter direction (summary of the sheets)

| | Sproutling (CRT-001) | Emberpup (CRT-002) | Puddlet (CRT-003) |
|---|---|---|---|
| Element / ability | Nature · Vine Call (6 s, 12 studs) | Fire · Ember Snap (5 s, 10 studs) | Water · Splash Jet (5 s, 14 studs) |
| Personality | Sunny, curious, clumsy; the sprout shows its mood | Loyal, bouncy, brave; hums when napping | Gentle, wobbly, easily delighted |
| Base shape | Bean (circle family) + two-leaf sprout | Scalloped puffball + flame-tipped ears | Droplet + raised eye bumps + tadpole fin |
| Key colours | #A8D879 body · #438B59 leaf · #E9F6D6 belly | #F28C68 fur · #F6C453 ear flame · #FFB347 coal | #79C9EE jelly · #BDE5F7 belly · #3DA5FF fin |
| Signature | Sprout perks / droops; tendril tail | Glowing coal tail; forehead flame tuft | Translucent read; tiny puddles when hopping |
| Material | SmoothPlastic + gradient; leaf cards | Matte fur read through the silhouette; Neon only on the coal core | Outer shell ≤ 0.15 transparency + opaque core |
| Juvenile / Adult (catalog) | Longer legs, leafy mane / quadruped, flowering vine tail | Flame-tipped ears / lean, ember mane | Legs, fin crest / sleek frog, fin ribbons |

**Expressions** (each sheet): happy, curious, sleepy, determined. In 3D these become eye and brow texture swaps (a 2×2 atlas) plus mouth shapes. There is no facial rig.

**Views:** front, three-quarter, side and rear, on one ground line for proportion checking.

## 6. Animation set (per creature)

| Clip | Length | Loop | Notes |
|---|---|---|---|
| Idle | 1.6–2.4 s | Yes | Breathing + a species-specific secondary motion (sprout sway, tail wag, jelly wobble) |
| Follow (hop / trot) | 0.35 s cycle | Yes | Squash 0.9 / stretch 1.1 |
| Ability cast | 0.7–0.8 s | No | Anticipation, then action, then settle; the VFX event fires at the action frame |
| Happy | 0.6 s | No | On equip, hatch, puzzle solved |
| Sleepy / idle-long | 3 s | Yes | After 30 s without input |
| Spawn hop | 0.35 s | No | On equip |

Manifest animation slots today are `Idle`, `Walk` (= follow), `Ability` and `Celebrate` (= happy). Sleepy and Spawn are proposed additions. Timings and reduced-motion rules are in [ANIMATION_VFX_GUIDE](ANIMATION_VFX_GUIDE.md).

## 7. Budgets (PERFORMANCE_STRATEGY)

Per creature model:
- ≤ 2,000 triangles (exception: Sproutling `CRT-001_S1` ≤ 4,000 as the hero benchmark, owner-approved 2026-12-16, D-069 update);
- ≤ 3 textures at 512²;
- ≤ 20 parts.

LOD: full animation under 60 studs, simplified under 150, hidden beyond that. The production specifications are in the [ASSET_PRODUCTION_CATALOG](ASSET_PRODUCTION_CATALOG.md).

## 8. Cross-references

- [CREATURE_CATALOG](../02-game-design/CREATURE_CATALOG.md)
- [ASSET_PIPELINE](../06-architecture/ASSET_PIPELINE.md)
- [BLENDER_PRODUCTION_PLAN](BLENDER_PRODUCTION_PLAN.md)
- [COSMETIC_SYSTEM](../02-game-design/COSMETIC_SYSTEM.md)
