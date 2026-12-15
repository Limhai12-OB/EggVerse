# EggVerse — World 1: Green Valley

| Field | Value |
|---|---|
| Document ID | EV-GD-008 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

> **Source of truth** for: Green Valley zones, stations, NPCs, resource nodes, hidden areas (Glimmer Nests), environmental puzzles, boss arena layout, expansion entrances.

## 1. Purpose

Provide a conceptual level design for the only MVP world [C], detailed enough for greyboxing.

## 2. Scope

Layout, zones, stations, NPCs, resources, hidden areas, puzzles, boss arena, future entrances. Quests: [QUEST_AND_EVENT_SYSTEM](QUEST_AND_EVENT_SYSTEM.md). Boss mechanics: [QUEST_AND_EVENT_SYSTEM §8](QUEST_AND_EVENT_SYSTEM.md#8-cooperative-boss--thornroot-colossus).

## 3. World overview [P]

- Footprint ≈ **1,400 × 1,200 studs**; traversal from village to the farthest zone ≈ 90 s on foot.
- Mood: sunny storybook valley; mysteries signalled by ancient stonework and glowing glyphs.
- Day/night: not in MVP (Whisperwood Hollow is permanently dusky).

```mermaid
flowchart TB
  SV[Z-01 Sunrise Village<br/>spawn & hub] --> SP[Z-02 Sprout Path<br/>tutorial]
  SP -->|P-01 Bramble Knot| BM[Z-03 Blossom Meadows]
  BM -->|Q-004 rope bridge| BB[Z-04 Babbling Brook & Mirror Lake]
  BM -->|P-07 Quarry entrance| PQ[Z-05 Pebble Quarry]
  BM --> WH[Z-06 Whisperwood Hollow]
  PQ --> AR[Z-07 Ancient Ruins]
  WH --> AR
  BM --> WC[Z-08 Windy Cliffs]
  AR -->|P-19 Thornroot Gate| TG[Z-09 Thornroot Grove<br/>boss arena]
  PQ -.-> EP((Ember Pass → World 2))
  BB -.-> FG((Frostgate → World 3))
  WC -.-> SB((Sky Beacon → World 4))
  AR -.-> SO((Starfall Observatory → World 5))
```

## 4. Zones

| ID | Zone | Role | Unlocked by | Egg spawns | Key elements needed (optional content in *italics*) |
|---|---|---|---|---|---|
| Z-01 | **Sunrise Village** | Spawn, social hub, all stations | Start | — | — |
| Z-02 | **Sprout Path** | Tutorial corridor | Q-001 | Meadow (tutorial-scripted 3) | Starter ability |
| Z-03 | **Blossom Meadows** | First open zone; berries, Sprout Soil, windmills | Q-001 | Meadow | *Nature, Air, Water* |
| Z-04 | **Babbling Brook & Mirror Lake** | Water zone; ice/glide crossings, underwater grotto | Q-004 | Brook | *Ice, Air, Water (dive)* |
| Z-05 | **Pebble Quarry** | Boulders, dig spots, clay walls | P-07 (Air or Earth) | Burrow | *Earth, Fire* |
| Z-06 | **Whisperwood Hollow** | Dusky forest; light puzzles, Essence Blooms | Q-006 (accessible earlier) | Meadow (lower rate) | Fire / Nature-glow / Light |
| Z-07 | **Ancient Ruins** | Conduit mechanisms; story lore | Q-007 | Burrow | Electric / Earth (crank) / Air (windmill) |
| Z-08 | **Windy Cliffs** | Vertical exploration, fog, Ranger Trial 3 | Open after Q-004 | Meadow | *Air, Nature* |
| Z-09 | **Thornroot Grove** | Boss arena + Guardian Trials | Q-009 (level 10) | — | Fire / Nature (gate) |

## 5. Stations & NPCs (Sunrise Village) [P]

| Station / NPC | Function | Notes |
|---|---|---|
| **Elder Bram** (village elder) | Main quest giver; story | Stands by the Great Oak at spawn |
| **Hatchery** — Pip the Hatchkeeper | Hatching, Hatch Luck meter, odds display | 6 hatch pedestals so several players can hatch simultaneously |
| **Evolution Shrine** — Sage Ofelia | Evolution | Circular stone shrine with element glyphs |
| **Style Studio** — Tilly the Tailor | Cosmetics preview/equip; Coins cosmetics | Mirror stage for photos |
| **Quest Board** | Side quests & daily challenges list | Mirrors the quest tracker |
| **Berry Stall** — Mira | Sells Valley Berries (Coins) | Economy sink |
| **Ranger Post** — Ranger Koa (Meadows edge) | Exploration side quests, Ranger Trials | Unlocks at player level 10 for trials |
| **World Gate** | World selection (only Green Valley available) | Shows future worlds as locked with requirements |
| **Spawn plaza** | Spawn point, notice board for events | Egg Storm & Colossus announcements |

## 6. Tutorial area — Sprout Path [P]

1. Exit spawn → Elder Bram greets (≤ 2 short lines).
2. Three starter eggs on pedestals (Sproutling / Emberpup / Puddlet) with a one-line description and ability preview loop. Player picks one.
3. Walk 30 studs to a mini-hatch pedestal (scripted hatch, full animation).
4. **P-01 Bramble Knot** blocks the path; the context highlight shows the starter's element icon; the starter clears it (each starter has a distinct visual: burn / untangle / wash away).
5. Three scripted Meadow Eggs along the path teach pickup.
6. Path opens into Blossom Meadows with a vista of the whole valley (Ruins and Cliffs visible).

## 7. Hidden areas — Glimmer Nests [P]

| ID | Location | Access (≥1 required) | Main-path? |
|---|---|---|---|
| N-01 | Meadows — under the giant leaf pile | Air Gust · Earth Dig | No |
| N-02 | Meadows — top of the Old Oak | Nature vine ladder · Air Updraft | No |
| N-03 | Brook — behind the waterfall | Ice (R3 freeze waterfall) · Water Dive | No |
| N-04 | Mirror Lake — islet | Ice platform/bridge · Air glide | No |
| N-05 | Mirror Lake Grotto (underwater) | Water Dive Bubble | No |
| N-06 | Quarry — behind clay wall | Fire Burrow Blaze · Earth Dig (R2) | No |
| N-07 | Quarry — pressure-plate vault | Earth Heave (2 boulders) | No |
| N-08 | Whisperwood — hollow log | Fire lantern · Nature glow · Light | No |
| N-09 | Whisperwood — spirit ravine | Light Truthlight · Air glide | No |
| N-10 | Ruins — sealed vault (P-16) | 3 simultaneous conduits (Electric R2+, Voltstag, or co-op) | No |
| N-11 | Windy Cliffs — high ledge | Air Updraft · Nature ladder (R2) | No |
| N-12 | Heartwood Ledge (above the Grove) | Nature Bloom Bridge · Air glide (R3) | No |

Other hidden areas: Mirror Lake Grotto (CSM-015 trigger), Fog Maze shrine (lore tablet), Quarry Echo Cave (Dig Spots cluster).

## 8. Environmental puzzles (20) [P]

| ID | Zone | Puzzle | Solutions | Main path? | First-solve reward |
|---|---|---|---|---|---|
| P-01 | Sprout Path | Bramble Knot | Fire · Nature · Water (all starters) | ✅ | Tutorial |
| P-02 | Meadows | Wilted Bloom bounce pads to a ledge | Water | No | 100 Coins |
| P-03 | Meadows | Sprout Soil ladders up the Old Oak | Nature · Air | No | Leads to N-02 |
| P-04 | Meadows | Windmill gate to the orchard | Air · Earth (crank) | No | Berry orchard access |
| P-05 | Brook | Stepping-ice crossing | Ice · Air glide | No | 100 Coins |
| P-06 | Brook | Fill the three basins | Water | No | 2 Essence |
| P-07 | Meadows→Quarry | Quarry entrance (leaf-choked soft earth) | Air Gust · Earth Dig | ✅ | Opens Z-05 |
| P-08 | Quarry | Boulder pressure plates | Earth Heave | No | Leads to N-07 |
| P-09 | Quarry | Clay wall shortcut | Fire (Cindermole) · Earth (R2) | No | Leads to N-06 |
| P-10 | Hollow | Lantern Path | Fire · Nature glow · Light | Side (Q-006) | Q-006 progress |
| P-11 | Hollow | Glyph Door | Nature glow · Light | No | 2 Essence |
| P-12 | Hollow | Spirit Bridge | Light · Air glide | No | Leads to N-09 |
| P-13 | Ruins | Conduit Gate A | Electric · Earth crank · Air windmill | ✅ | Q-007 progress |
| P-14 | Ruins | Conduit Gate B | Electric · Earth crank · Air windmill | ✅ | Q-007 progress |
| P-15 | Ruins | Conduit Gate C | Electric · Earth crank · Air windmill | ✅ | Q-007 progress |
| P-16 | Ruins | Conduit Vault (3 at once within 10 s) | Electric R2+ · Voltstag dash · 2–3 players cooperating | No | Leads to N-10 |
| P-17 | Cliffs | Updraft climb | Air · Nature | No | 100 Coins |
| P-18 | Cliffs | Fog Maze | Air · Light | No | Lore + 2 Essence |
| P-19 | Ruins→Grove | Thornroot Gate | Fire · Nature | ✅ | Opens Z-09 |
| P-20 | Grove | Guardian Trials (3 altars) | Each altar accepts any element verb | ✅ | Q-009 progress |

**Puzzle state rule [P]:** progression puzzles are **per-player** (solving for yourself doesn't solve for others, and nobody can undo yours). P-16 is a **shared co-op puzzle** (resets 60 s after success). See [MULTIPLAYER_DESIGN §6](MULTIPLAYER_DESIGN.md#6-shared-vs-personal-world-state-p).
Repeat-solve rewards: 25 Coins + 20 creature XP, once per puzzle per 20 h.

## 9. Resource locations [P]

| Node | Count | Zones | Yield | Respawn (per player) |
|---|---|---|---|---|
| Valley Berry bush | 40 | Meadows, Brook banks, Hollow | 2 berries (+1 with Green Thumb) | 8 min |
| Sparkle Cache | 60 | All zones (more in off-path spots) | 10–20 Coins | 10 min |
| Dig Spot | 30 | Meadows, Quarry | Table: 60% 2 berries · 30% 25 Coins · 10% 1 Essence | 15 min |
| Essence Bloom | 10 | Hollow, Ruins | 1 Essence | 15 min |

## 10. Boss arena — Thornroot Grove [P]

- Circular clearing, **120-stud diameter**, ringed by roots; the Colossus rises from the center.
- **Four Root Pillars** (N/E/S/W) — Phase 1 objectives.
- **Two boulder racks** — Earth players heave boulders into pillars.
- **Four water basins** and **four wind vents** — Phase 2 spore clearing.
- **Altar of Awakening** at the entrance — summon point; seats a 30 s gathering countdown.
- Safe ring (outer 10 studs) where knocked-out players respawn after 5 s and creatures can be switched.

## 11. Future expansion entrances [P]

| Hook | Location | Look | In-game message |
|---|---|---|---|
| Ember Pass | East edge of Quarry | Obsidian door with glowing cracks, warm air | "Something stirs beyond the volcano path… (Future world)" |
| Frostgate | North of Mirror Lake | Frozen waterfall with an ice sigil | "A frozen gate. Not yet." |
| Sky Beacon | Windy Cliffs summit | Broken beacon pointing skyward | "The beacon is dark… for now." |
| Starfall Observatory | Ancient Ruins | Sealed dome with star map | "The stars are not aligned yet." |

**GV-R-001 [P]:** Hooks show no countdown timers and no purchase prompts.

## 12. Cross-references

[WORLD_DESIGN](WORLD_DESIGN.md) · [EGG_SYSTEM](EGG_SYSTEM.md) · [CREATURE_CATALOG](CREATURE_CATALOG.md) · [QUEST_AND_EVENT_SYSTEM](QUEST_AND_EVENT_SYSTEM.md) · [GAME_ECONOMY](GAME_ECONOMY.md) · [ART_DIRECTION](../03-experience/ART_DIRECTION.md)

## 13. Assumptions

- A-GV-1: Zone sizes fit within Roblox streaming budgets on mobile.
- A-GV-2: 20 puzzles and 12 nests are achievable greybox scope for MVP.

## 14. Open questions

- OQ-021: Should Whisperwood Hollow be accessible before Q-006 (currently: yes, quest just guides there)?
