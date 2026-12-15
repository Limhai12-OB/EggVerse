# EggVerse — Brand Guidelines

| Field | Value |
|---|---|
| Document ID | EV-UX-004 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review (D-051, D-053) |
| Last updated | 2026-12-15 |

## 1. Purpose

Define the EggVerse brand mark, wordmark, colours, type and usage rules so every surface (game icon, thumbnails, in-game UI, store page, social) looks like one product. Source files are in [`design/brand/`](../../design/brand/); previews are in `design/previews/brand__*.png`.

## 2. Brand idea

**"Every egg is a world waiting to hatch."** EggVerse is cozy, curious and generous. The brand should feel hand-made and warm (storybook), not loud or casino-like. It should promise discovery and friendship, never pressure.

| Attribute | We are | We are not |
|---|---|---|
| Tone | Warm, playful, encouraging | Hype, urgent, "LIMITED!!" |
| Visual | Rounded, layered, softly outlined | Neon, chrome, glitch, photoreal |
| Reward | Joyful, readable, honest | Slot-machine, near-miss, fake-out |

## 3. Logo concepts (three explored)

| Concept | File | Idea | Verdict |
|---|---|---|---|
| A — World Egg | `logo-concept-a-world-egg.svg` | An egg that contains a little planet with orbit, valley and sky: "a whole verse inside an egg" | Strong story, but busy below 64 px and reads as "space game" |
| **B — Hatch Orbit** | `logo-concept-b-hatch-orbit.svg` | A Meadow Egg hatching with a sprout, circled by an amber orbit ring with one spark, on a deep-forest disc | **Selected.** Simple silhouette, readable at 32 px, ties the brand to the first in-game egg, and the orbit adds the "verse" |
| C — Shell Wordmark | `logo-concept-c-shell-wordmark.svg` | Wordmark where the "o"-shaped counters are cracked eggshells | Charming, but depends on the wordmark; there is no standalone icon |

Originality check (ART_DIRECTION §9): the concepts were drawn from scratch using basic shapes (egg, ring, sprout, spark). They use no third-party marks or fonts outside the OFL. A trademark search of the name and mark is still **owner-pending** before public use.

## 4. Lock-ups

| Asset | File | Use |
|---|---|---|
| Primary logo | `logo-primary.svg` | Emblem above the wordmark (stacked). Store page, loading screen, thumbnails |
| Secondary logo | `logo-secondary.svg` | Emblem left of the wordmark (horizontal). Headers, banners, in-game title bar |
| Game icon | `logo-icon.svg` (512 × 512) | Roblox experience icon, favicon, app tiles. Emblem on a sunlit gradient, rounded-square safe area |
| Wordmark | `wordmark.svg` | Where the emblem already appears nearby |
| Mono | `logo-mono.svg` | One-colour print, engraving, watermark |

**Wordmark construction:** Fredoka SemiBold. "Egg" is in Cream #FFF3DC and "Verse" in Amber #F6C453, with a 6 px Deep Forest #293D35 outline and a soft drop shadow. Before final release, **convert the wordmark to outlines** so it never depends on installed fonts.

## 5. Usage rules

- **Clear space:** keep a margin of at least ¼ of the emblem's width on every side.
- **Minimum sizes:** emblem 32 px; horizontal wordmark 120 px wide; stacked logo 96 px wide.
- **Approved backgrounds:**
  - Deep Forest #293D35
  - Cream #FFF3DC
  - Sky gradient (as in the icon)
  - Photography or game captures, only with a 40 % Deep Forest scrim behind the logo
- **Don't:**
  - stretch or skew;
  - recolour outside the palette;
  - add glow, bevel or neon;
  - rotate;
  - place on busy, high-contrast imagery without a scrim;
  - rebuild with another font.

These rules are shown on `brand-guidelines-sheet.svg`.

## 6. Colour

The brand palette is the refined version of the provisional palette. The full token table, with measured contrast, is in [UI_DESIGN_SYSTEM §3](UI_DESIGN_SYSTEM.md#3-colour).

| Name | Hex | Role |
|---|---|---|
| Forest | #438B59 (500) / #2F7A4B (600) | Brand green. **600** is used for white-text buttons, because 500 with white is only 4.14 : 1 |
| Meadow | #A8D879 | Fresh accents, progress, Nature |
| Amber | #F6C453 | Rewards, coins, focus ring, "Verse" |
| Cream | #FFF3DC (100) / #FFFDF7 (50) | Panels and cards |
| Sky | #79C9EE | XP, Water, info |
| Mystic | #9274D9 (renamed from "Purple") | Discovery and Index. Decor only on cream (3.34 : 1); use #6B4FBF for text |
| Deep Forest | #293D35 | Text, outlines, HUD chips |
| Coral | #F28C68 | Fire, warmth, errors (text #B8463A) |
| Soft White | #FFFDF7 (= Cream 50) | Raised cards, secondary buttons |

## 7. Typography

| Role | Typeface | Licence | Roblox mapping |
|---|---|---|---|
| Display (titles, buttons, numbers in the logo) | **Fredoka** SemiBold 600 | SIL OFL 1.1 | `Font.new("rbxasset://fonts/families/FredokaOne.json")` |
| Body (labels, descriptions, numbers) | **Nunito** Bold 700 / Black 900 | SIL OFL 1.1 | `Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold)` |

Both fonts are free for commercial use. The font files and licences are in `design/fonts/`.

## 8. Shape language

| Shape | Meaning | Used in |
|---|---|---|
| Egg / circle | Potential, safety, friendliness | Logo, cards, Common rarity, avatars |
| Soft rounded rectangle (r 12–24) | Containers, calm UI | Panels, buttons, slots |
| Leaf and sprout | Growth, Nature, "new" | Logo, Meadow Egg, Sproutling |
| Orbit ring | Exploration, the "verse" | Logo, discovery, world map |
| Spark (4-point star) | Moments of delight | Rewards, sparkle VFX, Legendary |

Corners are always rounded. Hard angles appear only in small accents: ear flames, thorns, the Rare diamond. Shapes have a 2–3 px Deep Forest outline and a soft top highlight.

## 9. Illustration, iconography, material and VFX style

- **Illustration:**
  - flat fills plus one shade and one highlight;
  - 2–6 px Deep Forest outline, scaled with the object;
  - no gradients, except sky and glow;
  - no textures in UI art.
- **Icons:**
  - drawn on a 24 grid with a 2.4 stroke;
  - rounded caps and joins;
  - two colours (ink plus a fill);
  - filled silhouettes for element icons;
  - see `foundations/iconography-shapes.svg`.
- **3D material:**
  - Roblox SmoothPlastic or custom matte materials, with soft painted gradients;
  - no metalness on creatures;
  - Neon only on tiny emissive cores (< 5 % of an asset);
  - Glass used sparingly (D-050).
- **VFX:**
  - soft shapes (leaves, droplets, embers, sparkles);
  - at most 20 particles per emitter;
  - no full-screen flashes;
  - never flashing above 3 Hz;
  - see [ANIMATION_VFX_GUIDE](../08-art-production/ANIMATION_VFX_GUIDE.md).

## 10. Voice in UI copy

- Short, friendly and concrete: "Hatch a Meadow Egg", not "Initiate incubation".
- Celebrate effort: "The path is open!"
- Make errors kind and actionable: "Bag full! Hatch some eggs."
- Never pressure: no countdown FOMO, no "only 2 left", no guilt.
- All player-facing text goes through localization keys (`Strings.luau`).

## 11. Cross-references

- [ART_DIRECTION](ART_DIRECTION.md)
- [UI_DESIGN_SYSTEM](UI_DESIGN_SYSTEM.md)
- [FIGMA_HANDOFF](FIGMA_HANDOFF.md)
- [MONETIZATION_STRATEGY](../04-business/MONETIZATION_STRATEGY.md)

## 12. Open questions

- Owner to approve Concept B or pick another (D-051).
- Trademark search for the name "EggVerse" and the Hatch Orbit mark before any public use.
