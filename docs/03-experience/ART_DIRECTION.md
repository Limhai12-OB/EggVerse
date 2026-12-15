# EggVerse — Art Direction

| Field | Value |
|---|---|
| Document ID | EV-UX-003 |
| Version | 0.2.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Define the visual and audio identity of EggVerse so that art produced later is consistent, readable on all devices, appealing to children and adults, and original.

## 2. Scope

Style pillars, creature design language, environment, color systems (rarity/element), UI style, VFX, audio direction, technical art constraints, originality review. No final assets are produced in Phase 1 [C].

## 3. Style pillars [P]

1. **Storybook premium** — soft, rounded, hand-crafted feel with clean materials; charming for kids, tasteful for adults.
2. **Readable silhouettes** — creatures identifiable at 30 studs on a phone.
3. **Elemental clarity** — every element has a distinct color, shape motif and VFX language.
4. **Warm wonder** — sunlight, soft glows, gentle mystery; never scary.

## 4. Creature design language [P]

| Rule | Detail |
|---|---|
| Proportions | Baby: large head (≈ 45% of height), round body. Juvenile: lengthened limbs, first element features. Adult: confident pose, full element features |
| Size | Baby ≈ 60%, Juvenile ≈ 80%, Adult = 100% reference height (reference 4–8 studs depending on species) |
| Shape motifs | Fire: flame tufts, triangles · Water: droplets, fins · Ice: crystals, facets · Earth: plates, stones · Nature: leaves, sprouts · Electric: zigzags · Air: swirls, feathers · Light: halos, lanterns · Shadow: wisps, crescents · Cosmic: stars, rings |
| Faces | Expressive, large eyes, simple mouths; no realistic teeth or menacing expressions |
| Rig standard | Shared attachment points: `HeadAttachment`, `BackAttachment`, `RootAttachment`, `TrailAttachment0/1` (enables universal cosmetics — [COSMETIC_SYSTEM](../02-game-design/COSMETIC_SYSTEM.md)) |
| Material zones | Body / Accent / Eyes zones per model for skin swaps |
| Poly/texture budget | Defined in technical phase; target low-poly with smooth shading for mobile |

## 5. Color systems [P]

### 5.1 Rarity (always color + shape + label)

| Rarity | Color | Frame shape |
|---|---|---|
| Common | Slate gray `#9AA5B1` | Circle |
| Uncommon | Leaf green `#4CAF50` | Rounded square |
| Rare | Sky blue `#2F80ED` | Diamond |
| Epic | Violet `#9B51E0` | Hexagon |
| Legendary | Gold `#F2C94C` | Star |
| Mythical (future) | Coral red `#EB5757` | Eight-point burst |
| Secret (future) | Animated prismatic on black | Keyhole |

### 5.2 Elements

| Element | Primary color | Icon |
|---|---|---|
| Fire | `#FF7A3D` | Flame |
| Water | `#3DA5FF` | Droplet |
| Ice | `#A8E6FF` | Snowflake |
| Earth | `#A47148` | Mountain |
| Nature | `#5CC85C` | Leaf |
| Electric | `#FFD93D` | Bolt |
| Air | `#C9F2E8` | Swirl |
| Light | `#FFF3B0` | Sun-star |
| Shadow | `#5B4B8A` | Crescent |
| Cosmic | `#7B6CFF` | Ringed planet |

Colorblind modes remap these hues; icons remain identical.

## 6. Environment — Green Valley [P]

- Palette: fresh greens, warm sunlight, sky blues; zone accents — Brook (aqua), Quarry (ochre), Hollow (dusky teal + firefly gold), Ruins (mossy stone + cyan glyph glow), Cliffs (pale lavender sky), Grove (deep green + corrupted purple thorns that cleanse to gold).
- Landmarks visible from far away (Great Oak, Ruins spire, Cliff beacon) for orientation.
- Interactable objects use a consistent visual grammar: each obstacle type has one unmistakable look (Bramble Knot = purple-thorned knot; Conduit = stone pillar with cyan socket).

## 7. UI style [P]

- Rounded panels, soft drop shadows, cream/white panels with deep-teal text; accent colors from the element/rarity systems.
- Icon style: filled, thick-outline, 2-color.
- Motion: snappy (150–250 ms) easing; celebratory moments may be longer but skippable.
- **Prompt 05 (v0.2.0):** these rules are now specified as tokens and components:
  - [BRAND_GUIDELINES](BRAND_GUIDELINES.md) — logo, palette, type;
  - [UI_DESIGN_SYSTEM](UI_DESIGN_SYSTEM.md) — tokens, contrast, components;
  - [UI_SCREEN_SPECIFICATIONS](UI_SCREEN_SPECIFICATIONS.md) — screens and flows;
  - [FIGMA_HANDOFF](FIGMA_HANDOFF.md) — Roblox mapping.

  Menus use cream panels; HUD elements over the 3D world use deep-forest chips (D-054). The live slice still uses the older dark-slate `Theme.luau` until the redesign is approved and implemented.

## 7a. Production guides (Prompt 05)

Art production direction lives in `docs/08-art-production/`:
- [CREATURE_ART_GUIDE](../08-art-production/CREATURE_ART_GUIDE.md)
- [EGG_ART_GUIDE](../08-art-production/EGG_ART_GUIDE.md)
- [ENVIRONMENT_ART_GUIDE](../08-art-production/ENVIRONMENT_ART_GUIDE.md)
- [ANIMATION_VFX_GUIDE](../08-art-production/ANIMATION_VFX_GUIDE.md)
- [ASSET_PRODUCTION_CATALOG](../08-art-production/ASSET_PRODUCTION_CATALOG.md)
- [BLENDER_PRODUCTION_PLAN](../08-art-production/BLENDER_PRODUCTION_PLAN.md)

The concept sheets are in `design/`.

**Known gaps between this document and the live slice** (owner decisions, nothing changed in Studio):
- The Bramble Knot is "purple-thorned" here but brown/red in the slice (D-059).
- §4's attachment names differ from `AssetManifest` (`Aura` / `Overhead` / `Mouth`). A unified set is proposed in D-056.
- Stage sizes: §4 says 60 / 80 / 100 %, while ASSET_PIPELINE says scale 1.0 / 1.25 / 1.5. CREATURE_ART_GUIDE §3 proposes using the ASSET_PIPELINE ratios.

## 8. VFX & audio [P]

- VFX budget tiers (Low/Medium/High) selectable; others' VFX simplified.
- Hatch & evolution sounds escalate with rarity but avoid slot-machine-like sounds (no coin-jingle cascades, no "near-miss" stings) — supports [EGG_SYSTEM EGG-R-006](../02-game-design/EGG_SYSTEM.md#83-hatching-animation-p).
- Music: light orchestral/acoustic per zone; boss theme energetic but not frightening.
- Creature voice: short, non-verbal chirps per species.

## 9. Originality review [C — no copying] / [P — process]

Every creature, NPC and logo concept must pass a checklist before production:
- [ ] Silhouette, color scheme and signature features not recognizably derived from an existing franchise character.
- [ ] Name searched against major game/creature franchises and trademarks.
- [ ] No reuse of third-party art, sounds or music without license.
- [ ] Reviewed by at least two team members; results logged.

## 10. Cross-references

[CREATURE_CATALOG](../02-game-design/CREATURE_CATALOG.md) · [COSMETIC_SYSTEM](../02-game-design/COSMETIC_SYSTEM.md) · [GREEN_VALLEY](../02-game-design/GREEN_VALLEY.md) · [UI_UX_REQUIREMENTS](UI_UX_REQUIREMENTS.md)

## 11. Assumptions

- A-ART-1: Art is produced in-house or by contractors under work-for-hire terms (OQ-007).

## 12. Open questions

- OQ-007 art production approach; OQ-012 model count; OQ-024 NPC voice.
