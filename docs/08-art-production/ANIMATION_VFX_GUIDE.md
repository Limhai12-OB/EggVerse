# EggVerse — Animation and VFX Guide

| Field | Value |
|---|---|
| Document ID | EV-ART-004 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

This guide defines the durations, easing, VFX budgets and reduced-motion alternatives for UI and world motion. Timing sheet: `design/motion/motion-vfx-timing.svg`. Hatch storyboard: `design/screens/hatch-storyboard.svg`.

## 2. Motion tokens

| Token | ms | Easing (TweenService) | Use |
|---|---|---|---|
| fast | 150 | Quad.Out | Hover, focus, small state changes |
| base | 220 | Quad.Out / Back.Out | Panels, toasts |
| slow | 350 | Back.Out | Objective advance, card slide |
| celebrate | 1500 | per beat | Hatch burst, rewards (always skippable) |

## 3. Timing table

| Moment | Duration | Easing / motion | Reduced motion |
|---|---|---|---|
| Button press | 100 ms | scale 0.96 | colour only |
| Hover / focus | 150 ms | lift 2 px + ring | ring only |
| Panel open / close | 220 / 150 ms | Back.Out scale 0.96 → 1 + fade / Quad.In fade | fade 150 ms / instant |
| Toast in, hold, out | 220 ms, 3 s (errors 5 s), 220 ms | slide 16 px | fade |
| Currency count-up | 600 ms | digits roll | instant value |
| Ability cooldown ring | = ability cooldown (5–6 s) | linear | same (it carries information) |
| Objective advance | 350 ms | check + slide | cross-fade |
| Egg pickup | 250 ms pop + 400 ms fly | Back.Out / Quad.In arc | 200 ms fade |
| Follower spawn | 350 ms | hop | fade in |
| Ability cast | 700–800 ms | anticipation → action → settle | particles × 0.5, no shake |
| Bramble clear | 800 ms | shrink + petals | fade 300 ms |
| Chest open | 900 ms | lid Back.Out + coin burst | lid only |
| Hatch | wobble 1.0 s → crack 1.5 s → burst 1.5 s → card 350 ms | see EGG_SYSTEM §8.3 | 0.3 s cross-fade to the card |

## 4. Element VFX

| Element | Shapes | Colours | Emitters (max 3) |
|---|---|---|---|
| Nature (Vine Call) | Leaves, petals, sprout ring | #A8D879, #438B59, #CDEBAE | Leaf burst · ground ring · vine Beam |
| Fire (Ember Snap) | Embers, one spark arc, cream smoke puffs | #F6C453, #F28C68, #FFF3DC | Ember burst · spark Beam · puffs |
| Water (Splash Jet) | Droplets, ripple rings, water ribbon | #79C9EE, #BDE5F7, white | Droplets · ripple decal · ribbon Beam |

Cosmetic VFX (Leaf Swirl, CSM-011): 3–5 leaves orbit `RootAttachment` at a radius of about 1.6 studs, completing one orbit every 4 s. In reduced motion the leaves are static.

## 5. Rules

- No more than 20 particles per emitter and 3 emitters per ability. VFX from other players is simplified (VFX tiers in ART_DIRECTION §8).
- No full-screen bloom or flash, and no flashing faster than 3 Hz (UX-R-009). Camera shake lasts at most 0.2 s and is turned off in reduced motion.
- Glow is reserved for interactables. Smoke is never black.
- Every celebratory beat is paired with a sound. Stings scale with the **actual** result, with no near-miss sounds.
- Reduced motion follows `GuiService.ReducedMotionEnabled` and the in-game setting, and applies everywhere: UI, world and hatching.

## 6. Cross-references

- [EGG_SYSTEM §8.3](../02-game-design/EGG_SYSTEM.md#83-hatching-animation-p)
- [UI_UX_REQUIREMENTS](../03-experience/UI_UX_REQUIREMENTS.md)
- [CREATURE_ART_GUIDE](CREATURE_ART_GUIDE.md)
