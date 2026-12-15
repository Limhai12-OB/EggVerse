# EggVerse — Egg Art Guide

| Field | Value |
|---|---|
| Document ID | EV-ART-002 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Define how eggs look in the world, in the UI and while hatching, starting with the Meadow Egg (the only egg in the slice). Sheet: `design/eggs/egg-art-direction.svg`. Hatch beats: `design/screens/hatch-storyboard.svg`.

## 2. Family rules

- **One shared silhouette** for all eggs, with a width-to-height ratio of 1 : 1.3. Eggs are recognised by shell colour + motif + tip, **never by colour alone**.
- The egg's look **never implies the rarity of its result.** The Glimmer and Guardian eggs are special because of their source, and their odds are always shown.
- **Height:** 2.2 studs in the world (`AssetManifest` `heightStuds` for EGG-MEADOW), sitting at the avatar's hip height so eggs read as pick-ups.

| Egg | Status | Shell / motif / tip | Source (EGG_SYSTEM §3) | Pool tiers |
|---|---|---|---|---|
| Meadow (EGG-MEADOW) | **Implemented** | Cream #FFF1D6, green zig-zag band #5DBB4F, peach base #FFD9B8, sprout tip | Meadows, Sprout Path | C (slice: the 3 starters) |
| Brook (EGG-BROOK) | Future | Pale blue, two wave bands | Babbling Brook, Mirror Lake; quests | C · U · R · E |
| Burrow (EGG-BURROW) | Future | Sandy brown, cracked-stone lines, pebble spots | Pebble Quarry, Ruins; quests, Egg Storm | C · U · R · E |
| Glimmer (EGG-GLIMMER) | Future | Iridescent lilac with sparkles; glow pulse ≤ 1 Hz | Hidden Glimmer Nests; Q-006 | U · R · E · L |
| Guardian (EGG-GUARDIAN) | Future | Bark brown, gold band with a heartbeat line | Thornroot Colossus | R · E · L |

## 3. Meadow Egg construction

The egg is built from these parts:
- sprout tip with two leaves (readable at 30 studs);
- zig-zag band with 3 peaks per face;
- speckled cream shell;
- peach base for grounding.

In 3D, use one mesh (≤ 400 triangles) with a 256² painted texture and a darker base rim instead of an outline. The sprout is a separate small mesh so it can sway.

## 4. States

| State | Visual | Duration | Reduced motion |
|---|---|---|---|
| Idle | Bob 0.25 stud, slow sparkle, soft ground ring | 2.4 s loop | Static |
| In range | Ring brightens; the ProximityPrompt appears | 150 ms | Same |
| Collected | Pop (scale 1.2 → 0) + 4–6 sparkles; flies to the egg chip | 250 + 400 ms | 200 ms fade |
| Bag full | Stays in the world; grey ring + "Bag full" label | — | Same |
| Respawn | Fades in at its spot | 600 ms | 200 ms |
| Hatching | Wobble → crack (neutral light) → burst | 1.0 + 1.5 + 1.5 s | 0.3 s cross-fade |

## 5. Hatch rules (from EGG_SYSTEM §8.3)

- The crack glow is always **neutral warm white**, the same for every result.
- The burst light, confetti and sound sting use the **actual** rarity colour and scale.
- No near-misses, slow-downs or fake-outs.
- "Skip" appears after 0.5 s once a rarity has been seen.
- Odds appear in % with rarity shape + label before every hatch.

## 6. Cross-references

- [EGG_SYSTEM](../02-game-design/EGG_SYSTEM.md)
- [ANIMATION_VFX_GUIDE](ANIMATION_VFX_GUIDE.md)
- [ASSET_PRODUCTION_CATALOG](ASSET_PRODUCTION_CATALOG.md)
