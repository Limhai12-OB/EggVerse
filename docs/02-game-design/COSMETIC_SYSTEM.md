# EggVerse — Cosmetic & Customization System

| Field | Value |
|---|---|
| Document ID | EV-GD-006 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

> **Source of truth** for: cosmetic categories, slots, the 20 MVP cosmetics and their unlock requirements.

## 1. Purpose

Let players express themselves through their creatures, fully independent of power progression [C].

## 2. Scope

Skins, color variations, auras, particle effects, accessories, wings, trails, hatch animations, name customization, ownership and equipping. Commercial strategy: [MONETIZATION_STRATEGY](../04-business/MONETIZATION_STRATEGY.md).

## 3. Core rules

- **COS-R-001 [C]:** Cosmetics never change attributes, abilities, cooldowns, movement, XP, drop rates or any other gameplay value.
- **COS-R-002 [P]:** Wings are purely visual — they never grant flight or glide.
- **COS-R-003 [P]:** Cosmetic unlocks are **account-wide** and **universal**: an owned cosmetic can be applied to any compatible creature, any number of times simultaneously.
- **COS-R-004 [P]:** **All 20 MVP cosmetics are earnable through free play** (D-010). Paid cosmetics, if any, are additional items introduced per [MONETIZATION_STRATEGY](../04-business/MONETIZATION_STRATEGY.md) (OQ-001).
- **COS-R-005 [P]:** Cosmetics must preserve readability: element and rarity indicators on nameplates remain visible regardless of skin; skins must keep the species silhouette recognizable.

## 4. Categories & equip slots [P]

| Category | Slot per creature | Implementation note |
|---|---|---|
| Skin / color variation | 1 (Skin) | Material/color/texture swap applied via per-species material zones (body, accent, eyes). Scales to all species cheaply |
| Aura | 1 (Aura, shared with Particle) | Particle emitter attached to root |
| Particle effect | (Aura slot) | Ambient particles |
| Trail | 1 (Trail) | Trail while moving |
| Accessory (head) | 1 (Head) | Attaches to a standardized `HeadAttachment` on every rig |
| Wings / back | 1 (Back) | Attaches to `BackAttachment`; hidden on species where it clips (e.g., Gliderwing Adult), with a UI note |
| Hatch animation | Player-level setting | Replaces burst VFX only; timing/information unchanged ([EGG_SYSTEM §8.3](EGG_SYSTEM.md#83-hatching-animation-p)) |
| Name customization | Per creature | Free, filtered ([CREATURE_SYSTEM §4](CREATURE_SYSTEM.md#4-names-p)) |

## 5. MVP cosmetic catalog (20) [C — count] / [P — items & costs]

| ID | Name | Category | Look | Unlock requirement | Type |
|---|---|---|---|---|---|
| CSM-001 | Golden | Skin | Polished gold body, warm sparkles | Register all 15 species | Collection |
| CSM-002 | Crystal | Skin | Translucent faceted crystal | Discover all 12 Glimmer Nests | Exploration |
| CSM-003 | Galaxy | Skin | Deep blue with moving starfield | Clear the Thornroot Colossus 10 times | Boss |
| CSM-004 | Shadow | Skin | Ink-dark with soft violet rim light | 5,000 Coins | Coins |
| CSM-005 | Cyber | Skin | Teal circuitry lines | Solve all 4 Ancient Ruins conduit puzzles | Puzzle |
| CSM-006 | Frost | Skin | Pale ice with frosted edges | Create 100 ice platforms (any Ice creature) | Ability |
| CSM-007 | Lava | Skin | Dark rock with glowing cracks | 4,000 Coins | Coins |
| CSM-008 | Neon | Skin | Bright outline glow on dark base | 3,000 Coins | Coins |
| CSM-009 | Pastel | Color variation | Soft pastel recolor | 1,500 Coins | Coins |
| CSM-010 | Autumn | Color variation | Orange-red-gold palette | Reach player level 15 | Progression |
| CSM-011 | Leaf Swirl | Aura | Orbiting leaves | Evolve 3 creatures to Adult | Progression |
| CSM-012 | Spark Halo | Aura | Gentle crackling ring | Complete 10 Egg Storm server goals | Event |
| CSM-013 | Firefly Glow | Particle effect | Drifting fireflies | Hatch 100 eggs | Milestone |
| CSM-014 | Petal Trail | Trail | Flower petals | 1,200 Coins | Coins |
| CSM-015 | Bubble Trail | Trail | Floating bubbles | Discover the Mirror Lake Grotto | Exploration |
| CSM-016 | Flower Crown | Accessory | Daisy crown | Complete Q-008 *Collector's Path* | Quest |
| CSM-017 | Explorer Scarf | Accessory | Striped scarf | Reach player level 5 | Progression |
| CSM-018 | Tiny Top Hat | Accessory | Small top hat with leaf | 2,500 Coins | Coins |
| CSM-019 | Butterfly Wings | Wings | Translucent butterfly wings | Earn gold on all 3 Ranger Trials | Challenge |
| CSM-020 | Confetti Burst | Hatch animation | Confetti + party popper burst | 800 Coins | Coins |

Coins-purchasable cosmetics total **18,000 Coins** (sink sized in [GAME_ECONOMY](GAME_ECONOMY.md)).

## 6. Ownership & equipment flow [P]

```mermaid
flowchart LR
  U[Unlock condition met] --> N[Notification + Wardrobe badge]
  N --> S[Style Studio / Wardrobe]
  S --> P[Preview on any creature, 360° rotate]
  P --> E[Equip to slot]
  E --> V[Visible to all players]
```

- Previewing **locked** cosmetics is allowed and shows the unlock requirement and progress (e.g., "Hatch 100 eggs — 63/100").
- Cosmetics equipped on a converted creature are returned to the wardrobe automatically (they are not consumed).
- **COS-R-006 [P]:** Outfit presets: 3 saved looks per creature (post-MVP nice-to-have; flagged in [MVP_SCOPE](../01-product/MVP_SCOPE.md)).

## 7. Future cosmetic categories [P]

Emotes (player + creature), player-character accessories, nest/island decorations, seasonal skins (returning yearly), name-plate frames, custom hatching pedestals.

## 8. Cross-references

[CREATURE_SYSTEM](CREATURE_SYSTEM.md) · [GAME_ECONOMY](GAME_ECONOMY.md) · [PLAYER_PROGRESSION](PLAYER_PROGRESSION.md) · [MONETIZATION_STRATEGY](../04-business/MONETIZATION_STRATEGY.md) · [ART_DIRECTION](../03-experience/ART_DIRECTION.md)

## 9. Assumptions

- A-COS-1: All rigs share standardized attachment points so accessories need not be authored per species (art pipeline requirement — see R-001).
- A-COS-2: Material-zone skins render acceptably on low-end mobile.

## 10. Open questions

- OQ-001 (paid cosmetics at launch), OQ-013 (accessory fit per species).
