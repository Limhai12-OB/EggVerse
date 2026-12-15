# EggVerse — Game Design Document (Master Overview)

| Field | Value |
|---|---|
| Document ID | EV-PRD-002 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Provide a single entry point summarizing the whole design and pointing to the authoritative document for every system. **This document intentionally contains summaries only**; detailed rules and numbers live in the linked source-of-truth documents to avoid duplication.

## 2. Scope

All Phase 1 design areas.

## 3. Game at a glance

| Item | Value |
|---|---|
| Title / tagline | EggVerse — *Collect. Hatch. Evolve. Explore.* [C] |
| Platform / devices | Roblox — desktop, mobile, tablet, console [C] |
| Genre | Creature collection · adventure · exploration · simulation · multiplayer progression · casual RPG [C] |
| Audience | Children, teenagers, adults [C] |
| Players per server | 12 [C] |
| MVP world | Green Valley [C] |
| Session target | 20–35 min [P] |
| Monetization | Optional cosmetics only; no paid random items [C] |

## 4. System summary

| System | Summary | Source of truth |
|---|---|---|
| Vision & pillars | 10 pillars with test questions | [GAME_VISION](GAME_VISION.md) |
| Core gameplay | Explore → Discover → Collect → Hatch → Train → Evolve → Unlock → New areas; context-highlight interaction; no idle rewards | [CORE_GAMEPLAY](../02-game-design/CORE_GAMEPLAY.md) |
| Eggs | 5 MVP egg types; 5 MVP rarity tiers (of 7); free-egg odds; visible Hatch Luck pity (Rare+ ≤10, Epic ≤50); hybrid ownership; free, timer-less hatching | [EGG_SYSTEM](../02-game-design/EGG_SYSTEM.md) |
| Creatures | Species/instance model; 10 elements with world verbs; Power/Agility/Spirit; 3 equip slots; Two-Solution Rule | [CREATURE_SYSTEM](../02-game-design/CREATURE_SYSTEM.md) |
| Catalog | 15 original species (5 C / 4 U / 3 R / 2 E / 1 L) | [CREATURE_CATALOG](../02-game-design/CREATURE_CATALOG.md) |
| Evolution | 5 stages long-term; Baby/Juvenile/Adult in MVP; level caps 10/25/40; Essence + Glimmer Stones + Coins + mastery | [EVOLUTION_SYSTEM](../02-game-design/EVOLUTION_SYSTEM.md) |
| Cosmetics | Power-neutral; universal account-wide unlocks; 20 MVP cosmetics all earnable | [COSMETIC_SYSTEM](../02-game-design/COSMETIC_SYSTEM.md) |
| Worlds | 5 worlds long-term; only Green Valley in MVP | [WORLD_DESIGN](../02-game-design/WORLD_DESIGN.md) |
| Green Valley | 9 zones, 6 stations/NPC hubs, 12 Glimmer Nests, 20 puzzles, boss arena, 4 expansion hooks | [GREEN_VALLEY](../02-game-design/GREEN_VALLEY.md) |
| Player progression | Level cap 30; unlocks; achievements; titles; collection milestones; timeline | [PLAYER_PROGRESSION](../02-game-design/PLAYER_PROGRESSION.md) |
| Economy | Coins + 3 non-currency resources; ~1,750 Coins/h steady; sinks ≈ 30+ h; server-authoritative | [GAME_ECONOMY](../02-game-design/GAME_ECONOMY.md) |
| Multiplayer | Hybrid ownership; personal puzzle state; equal boss rewards; no PvP | [MULTIPLAYER_DESIGN](../02-game-design/MULTIPLAYER_DESIGN.md) |
| Quests & events | 10 quests; Field Tasks; Ranger Trials; Thornroot Colossus; Egg Storms | [QUEST_AND_EVENT_SYSTEM](../02-game-design/QUEST_AND_EVENT_SYSTEM.md) |
| UI/UX | 14 screens; mobile-first; controller parity; accessibility checklist | [UI_UX_REQUIREMENTS](../03-experience/UI_UX_REQUIREMENTS.md) |
| Journey | Emotional journey & friction mitigation | [PLAYER_JOURNEY](../03-experience/PLAYER_JOURNEY.md) |
| Art | Storybook-premium; rarity/element color + shape systems; originality review | [ART_DIRECTION](../03-experience/ART_DIRECTION.md) |
| Monetization | Cosmetics-only; prohibited practices list | [MONETIZATION_STRATEGY](../04-business/MONETIZATION_STRATEGY.md) |
| Live ops | Cadence, KPIs, safety ops | [LIVE_OPERATIONS](../04-business/LIVE_OPERATIONS.md) |

## 5. System interaction map

```mermaid
flowchart TD
  World[Green Valley zones & puzzles] -->|eggs, caches, nests| Eggs[Egg system]
  Eggs -->|hatch| Creatures[Creature system]
  Creatures -->|abilities / element verbs| World
  Creatures -->|XP, mastery| Evolution[Evolution]
  Evolution -->|ranks, passives| Creatures
  Economy[Coins & materials] --> Evolution
  World --> Economy
  Eggs -->|duplicates| Economy
  Quests[Quests & events] --> Economy
  Quests --> World
  Boss[Thornroot Colossus] --> Economy
  Boss --> Eggs
  Progression[Player progression] --> Creatures
  Cosmetics[Cosmetics] -.->|visual only| Creatures
  Progression --> Cosmetics
```

## 6. Requirement status convention

All documents tag requirements as **[C] Confirmed** (from the Phase 1 brief) or **[P] Provisional** (design recommendation pending review/playtest). All numeric values are provisional. See the [README](../../README.md#conventions).

## 7. Cross-references

See §4. Management: [PROJECT_STATUS](../05-management/PROJECT_STATUS.md) · [DECISION_LOG](../05-management/DECISION_LOG.md) · [RISK_REGISTER](../05-management/RISK_REGISTER.md) · [OPEN_QUESTIONS](../05-management/OPEN_QUESTIONS.md)

## 8. Assumptions

Listed per document; global assumptions: Roblox platform features (DataStores, text filtering, private servers, Developer Products) remain available; no gameplay code exists yet.

## 9. Open questions

Consolidated in [OPEN_QUESTIONS](../05-management/OPEN_QUESTIONS.md).
