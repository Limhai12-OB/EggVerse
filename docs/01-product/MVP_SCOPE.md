# EggVerse — MVP Scope

| Field | Value |
|---|---|
| Document ID | EV-PRD-004 |
| Version | 0.2.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Define precisely what the first playable release contains, what it excludes, and whether the scope is realistic.

## 2. Scope

MVP feature list, exclusions, acceptance criteria, complexity validation, and a flex (cut) list.

## 3. In scope [C — items] / [P — detail]

| # | Feature | MVP definition | Source |
|---|---|---|---|
| 1 | One world | Green Valley: 9 zones, 20 puzzles, 12 Glimmer Nests | [GREEN_VALLEY](../02-game-design/GREEN_VALLEY.md) |
| 2 | Five egg types | Meadow, Brook, Burrow, Glimmer, Guardian | [EGG_SYSTEM](../02-game-design/EGG_SYSTEM.md) |
| 3 | Fifteen creature species | CRT-001 – CRT-015 | [CREATURE_CATALOG](../02-game-design/CREATURE_CATALOG.md) |
| 4 | Three evolution stages | Baby, Juvenile, Adult | [EVOLUTION_SYSTEM](../02-game-design/EVOLUTION_SYSTEM.md) |
| 5 | Twenty cosmetic variations | CSM-001 – CSM-020, all earnable | [COSMETIC_SYSTEM](../02-game-design/COSMETIC_SYSTEM.md) |
| 6 | One primary currency | Coins (+ Essence, Glimmer Stones, Berries as non-currency resources) | [GAME_ECONOMY](../02-game-design/GAME_ECONOMY.md) |
| 7 | Ten quests | Q-001 – Q-010 | [QUEST_AND_EVENT_SYSTEM](../02-game-design/QUEST_AND_EVENT_SYSTEM.md) |
| 8 | One cooperative boss | Thornroot Colossus | [QUEST_AND_EVENT_SYSTEM §8](../02-game-design/QUEST_AND_EVENT_SYSTEM.md#8-cooperative-boss--thornroot-colossus) |
| 9 | Twelve players per server | Hybrid ownership; LOD | [MULTIPLAYER_DESIGN](../02-game-design/MULTIPLAYER_DESIGN.md) |
| 10 | Basic creature abilities | 15 active abilities (3 ranks) + 15 Adult passives + Tackle | [CREATURE_CATALOG](../02-game-design/CREATURE_CATALOG.md) |
| 11 | Egg collection & hatching | Personal spawns, Hatch Luck, duplicates | [EGG_SYSTEM](../02-game-design/EGG_SYSTEM.md) |
| 12 | Creature inventory | 100 cap, filters, favorites | [CREATURE_SYSTEM](../02-game-design/CREATURE_SYSTEM.md) |
| 13 | Persistent player progression | Save all player data across sessions | Technical phase |
| 14 | Essential interfaces | 14 screens | [UI_UX_REQUIREMENTS](../03-experience/UI_UX_REQUIREMENTS.md) |

Supporting MVP features [P] (required to make the above work): Egg Storm event, Daily Field Tasks, 3 Ranger Trials, achievements & titles, collection milestones, settings & accessibility options, inspect card, emotes/quick reactions.

## 4. Explicitly excluded [C]

Player trading · creature breeding · large-scale open worlds · competitive ranked PvP · player marketplaces · personal island construction · advanced seasonal systems.

Additional exclusions [P]: Awakened/Celestial stages · Mythical/Secret tiers · Shadow/Cosmic species · Robux shop (pending OQ-001) · parties · day/night cycle · voice acting · localization beyond English (pending OQ-009) · outfit presets · portable hatching.

## 5. MVP acceptance criteria (design-level) [P]

1. A new player can complete Q-001 → Q-005 without external help on mobile, desktop, and gamepad.
2. Every main-path obstacle is solvable with at least two elements (verified by a puzzle-solver matrix during greybox).
3. All 15 species are obtainable without Robux; Verdantis via the 14-species milestone.
4. The Colossus is clearable solo (with Juvenile creatures) and with 12 players within 8 minutes.
5. No purchasable item affects gameplay (no purchasable items at all in MVP unless OQ-001 decides otherwise).
6. Player data persists reliably across sessions and server hops.
7. Accessibility checklist in [UI_UX_REQUIREMENTS §6](../03-experience/UI_UX_REQUIREMENTS.md#6-accessibility-checklist-launch-blocking-p) passes.

## 6. Complexity validation

Rating: **L** low · **M** medium · **H** high · **XH** very high (relative engineering + content effort).

| Area | Complexity | Main drivers | Risk notes |
|---|---|---|---|
| Player data persistence | H | Save schema, session locking, migrations, idempotent grants | Foundation for all other features — build first |
| Egg spawning (personal instances) | M | Per-player spawn tokens, client rendering of personal objects | Server-authoritative validation |
| Hatching & odds | M | Server RNG, pity, New Species Bias, UI | Must be unit-testable |
| Creature followers (36 on server) | H | Pathing, animation, LOD, network replication | Performance risk on mobile (R-006) |
| 15 abilities × 3 ranks | H | ~10 reusable verb components (burn, freeze, heave, dig, power, gust, glide, dive, reveal, grow) | Glide & dive are the most complex (custom movement) |
| Per-player puzzle state | M–H | Client-side state + server validation | Interaction with shared visuals |
| Evolution | M | Model swap, cosmetics refit, UI | Art-dependent |
| Cosmetics (20) | M | Material-zone skins cheap; accessories need attachment standard | Depends on rig standard (A-COS-1) |
| Art: 15 species × 3 stages = 45 models | **XH** | Modeling, rigging, animation | Largest schedule risk (R-001) |
| Green Valley (9 zones, 20 puzzles, 12 nests) | H | Level design, greybox → art pass | Moderate world size keeps it feasible |
| Boss (3 phases, scaling) | H | Encounter scripting, telegraphs, networking | Needs early prototype |
| Egg Storm | M | Scheduling + shared counter | Low risk |
| Quests (10) + tracker | M | Data-driven quest framework | Reusable for future worlds |
| UI (14 screens, 3 input modes) | H | Gamepad navigation, scaling, accessibility | Mobile-first reduces rework |
| Achievements, titles, milestones | L–M | Event counters | — |

**Assessment [P]:** The MVP is feasible for a small team if (1) the data layer and ability-verb framework are built first, (2) art uses a shared rig standard, and (3) the flex list below is applied if schedule slips. The highest risks are art volume and mobile performance with 36 followers.

## 6a. Vertical slice milestone (M0.5) [P — D-034]

The **full MVP scope above is unchanged.** Before building it, a much smaller vertical slice proves the riskiest technology and the core loop:

| In the slice | Not in the slice |
|---|---|
| One small area (part of Sprout Path / Blossom Meadows) | Other zones, boss, Egg Storm, Ranger Trials |
| One egg type (Meadow Egg) | Other eggs, Hatch Luck UI polish |
| Three starters (Sproutling, Emberpup, Puddlet) | Other 12 species |
| One hatching interaction | Batch hatching |
| One follower creature (equip 1) | 3 slots |
| One ability (starter ability) + one puzzle (P-01 Bramble Knot, solvable by all 3 starters) | Other puzzles |
| One cosmetic | Style Studio |
| Basic inventory and Coins | Evolution, essence, quests beyond a single objective |
| Real persistence with session locking | — |
| Minimal HUD | Full UI |

Details and exit criteria: [VERTICAL_SLICE_PLAN](../07-engineering/VERTICAL_SLICE_PLAN.md).

## 7. Flex list (cut/defer order if needed) [P]

| Order | Cut/defer | Impact |
|---|---|---|
| 1 | Ranger Trials (3) → v1.1 | Loses CSM-019 path (replace with coins unlock temporarily) |
| 2 | Rivertail Dive Bubble (custom swim) → replace with "Bubble Path" surface traversal | Simplifies N-05/CSM-015 |
| 3 | Juvenile unique models → scaled Baby + added parts | Reduces art by ~15 models |
| 4 | Batch hatch ×5 → single hatch with fast skip | Minor QoL loss |
| 5 | Egg Storm shared goal → storm without shared counter | Less social |
| Never cut | Two-Solution Rule, server-authoritative economy, accessibility checklist, no-paid-random-items | Core principles |

## 8. Cross-references

[FEATURE_ROADMAP](FEATURE_ROADMAP.md) · [GAME_DESIGN_DOCUMENT](GAME_DESIGN_DOCUMENT.md) · [RISK_REGISTER](../05-management/RISK_REGISTER.md) · [PROJECT_STATUS](../05-management/PROJECT_STATUS.md)

## 9. Assumptions

- A-MVP-1: Team size and capacity are unknown; complexity is relative (OQ-007).

## 10. Open questions

- OQ-001, OQ-007, OQ-009, OQ-012 — see [OPEN_QUESTIONS](../05-management/OPEN_QUESTIONS.md).
