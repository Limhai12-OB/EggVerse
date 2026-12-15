# EggVerse — World Design (Long-Term Structure)

| Field | Value |
|---|---|
| Document ID | EV-GD-007 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Define the long-term world structure, each world's identity, and the rules that keep worlds consistent and expandable.

## 2. Scope

Five worlds [C]. Only **Green Valley** is in MVP [C]; its detailed design is in [GREEN_VALLEY](GREEN_VALLEY.md). Worlds 2–5 are conceptual and provisional.

## 3. World design principles [P]

- **WD-R-001:** Each world introduces **one signature element focus** and **one new traversal verb**, while reusing earlier verbs so older creatures stay useful.
- **WD-R-002:** Each world contains: a social hub, 6–9 zones, 3–5 egg types, ~12–18 new species, 1 co-op boss, 10–15 quests, 10–15 hidden nests, and 3 future-entrance hooks.
- **WD-R-003:** Main-path gates obey the Two-Solution Rule ([CREATURE_SYSTEM §6](CREATURE_SYSTEM.md#6-elements-c--list--p--verbs)), counting creatures obtainable in that world *or earlier*.
- **WD-R-004:** Returning to earlier worlds remains valuable: new-world creatures unlock optional secrets in old worlds ("backtracking rewards").
- **WD-R-005:** Worlds are separate Roblox places or streamed regions (decision deferred to technical architecture, OQ-020); players travel via the **World Gate** in each hub.

## 4. Worlds overview

| # | World | MVP | Theme | Signature element(s) | New verb | Boss concept | Unlock requirement [P] | New tiers |
|---|---|---|---|---|---|---|---|---|
| 1 | **Green Valley** | ✅ | Meadows, brooks, forest, ancient ruins | Nature, Earth, Water | Vines, digging, freezing | Thornroot Colossus | Start | C–L |
| 2 | Volcano Kingdom | — | Lava rivers, volcanic caves, obsidian forges | Fire (+Earth) | Lava-crossing (heat shields), forge mechanisms | Magma Warden | Q-010 complete, player level 20, 10 species registered | Mythical introduced |
| 3 | Frozen Realm | — | Frozen lakes, crystal caves, aurora skies | Ice (+Water, Light) | Ice sliding, crystal light-refraction puzzles | Glacier Matriarch | World 2 boss, level 30 (cap raised) | Secret introduced |
| 4 | Sky Kingdom | — | Floating islands, wind currents, sky temples | Air, Electric | Wind-current riding, mount-glide | Tempest Roc | World 3 boss, level 40 | — |
| 5 | Cosmic Universe | — | Asteroids, nebulae, celestial observatories | Cosmic, Shadow, Light | Low gravity, warp gates, shadow phasing | Eclipse Leviathan | World 4 boss, level 50 | Celestial stage |

```mermaid
flowchart LR
  GV[1 Green Valley] -->|Ember Pass| VK[2 Volcano Kingdom]
  VK --> FR[3 Frozen Realm]
  GV -. Frostgate hook .-> FR
  FR --> SK[4 Sky Kingdom]
  GV -. Sky Beacon hook .-> SK
  SK --> CU[5 Cosmic Universe]
  GV -. Starfall Observatory hook .-> CU
```

## 5. World summaries (future, provisional)

### 5.1 Volcano Kingdom
Lava obstacles (crossable via Fire-creature heat shields or Ice-crafted cooling paths), volcanic caves requiring light, forge puzzles powered by Fire + Electric. Egg types: Ember, Obsidian, Magma (hidden). Showcases Awakened stage as a long-term goal.

### 5.2 Frozen Realm
Frozen lakes with sliding physics, crystal caves where Light beams are bent by ice prisms, blizzards cleared by Fire/Air. First appearance of Secret-tier species with unusual discovery conditions (e.g., hatch during an aurora event — cosmetic-variant only).

### 5.3 Sky Kingdom
Floating islands connected by wind currents; aerial exploration with Gliderwing-line creatures; Electric storm towers; hidden sky locations above cloud layers.

### 5.4 Cosmic Universe
Endgame: low-gravity zones, warp gates (Cosmic), shadow realms (Shadow), celestial creatures; Celestial evolution stage unlock.

## 6. Hub & travel rules [P]

- Each world hub contains: Hatchery, Evolution Shrine, Style Studio, Quest Board, merchant, World Gate.
- Locked worlds are visible in World Selection with requirements and progress; no Robux unlocks for worlds.

## 7. Cross-references

[GREEN_VALLEY](GREEN_VALLEY.md) · [FEATURE_ROADMAP](../01-product/FEATURE_ROADMAP.md) · [PLAYER_PROGRESSION §7](PLAYER_PROGRESSION.md#7-world-unlock-requirements)

## 8. Assumptions

- A-WD-1: Player level cap is raised with each world (30 in MVP).
- A-WD-2: World 2 will ship ~2–3 months post-MVP launch (see roadmap; capacity-dependent).

## 9. Open questions

- OQ-020: Separate places vs. a single place with streaming per world.
