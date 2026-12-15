# EggVerse

**Collect. Hatch. Evolve. Explore.**

EggVerse is a multiplayer Roblox adventure where players explore mysterious worlds, find eggs, hatch original creatures, evolve them, customize their look, and use each creature's **functional abilities** to open up the world. Fire burns brambles, Ice freezes streams into bridges, and Electric wakes ancient machines. Your collection is your toolkit.

| | |
|---|---|
| Platform | Roblox: desktop, mobile, tablet, console |
| Genre | Creature collection · adventure · exploration · simulation · multiplayer progression · casual RPG |
| Audience | Children, teenagers, adults |
| Server size | 12 players |
| Monetization | Optional cosmetics only. No pay-to-win, no paid random items |

## Project status

**Phase 1 (Game Design & Product Foundation) is documented and awaiting project owner review.** No gameplay code, technical infrastructure or final assets exist yet, and no gameplay feature has been implemented. See [PROJECT_STATUS](docs/05-management/PROJECT_STATUS.md).

## MVP at a glance

One world (**Green Valley**) · 5 egg types · 15 creature species · 3 evolution stages (Baby, Juvenile, Adult) · 20 cosmetics, all earnable · 1 currency (Coins) · 10 quests · 1 co-op boss (**Thornroot Colossus**) · 12 players per server · persistent progression · essential interfaces.

Excluded from MVP: trading, breeding, large open worlds, ranked PvP, marketplaces, personal islands, advanced seasonal systems.

## Documentation index

| Area | Document | ID | Covers |
|---|---|---|---|
| **01 Product** | [GAME_VISION](docs/01-product/GAME_VISION.md) | EV-PRD-001 | Vision, 10 design pillars, success criteria |
| | [GAME_DESIGN_DOCUMENT](docs/01-product/GAME_DESIGN_DOCUMENT.md) | EV-PRD-002 | Master overview and system map (start here) |
| | [TARGET_AUDIENCE](docs/01-product/TARGET_AUDIENCE.md) | EV-PRD-003 | Segments, devices, safety obligations |
| | [MVP_SCOPE](docs/01-product/MVP_SCOPE.md) | EV-PRD-004 | In/out of scope, acceptance criteria, complexity, flex list |
| | [FEATURE_ROADMAP](docs/01-product/FEATURE_ROADMAP.md) | EV-PRD-005 | Phases and post-MVP releases |
| **02 Game design** | [CORE_GAMEPLAY](docs/02-game-design/CORE_GAMEPLAY.md) | EV-GD-001 | Core and supporting loops, interaction model |
| | [EGG_SYSTEM](docs/02-game-design/EGG_SYSTEM.md) | EV-GD-002 | Egg types, odds, pity, hatching, duplicates |
| | [CREATURE_SYSTEM](docs/02-game-design/CREATURE_SYSTEM.md) | EV-GD-003 | Data model, elements, attributes, XP, abilities |
| | [CREATURE_CATALOG](docs/02-game-design/CREATURE_CATALOG.md) | EV-GD-004 | The 15 MVP species |
| | [EVOLUTION_SYSTEM](docs/02-game-design/EVOLUTION_SYSTEM.md) | EV-GD-005 | Stages, requirements, costs, presentation |
| | [COSMETIC_SYSTEM](docs/02-game-design/COSMETIC_SYSTEM.md) | EV-GD-006 | Cosmetic slots and the 20 MVP cosmetics |
| | [WORLD_DESIGN](docs/02-game-design/WORLD_DESIGN.md) | EV-GD-007 | Five-world structure |
| | [GREEN_VALLEY](docs/02-game-design/GREEN_VALLEY.md) | EV-GD-008 | MVP world: zones, puzzles, nests, arena |
| | [PLAYER_PROGRESSION](docs/02-game-design/PLAYER_PROGRESSION.md) | EV-GD-009 | Levels, unlocks, achievements, timeline |
| | [GAME_ECONOMY](docs/02-game-design/GAME_ECONOMY.md) | EV-GD-010 | Sources, sinks, balance model, exploits |
| | [MULTIPLAYER_DESIGN](docs/02-game-design/MULTIPLAYER_DESIGN.md) | EV-GD-011 | Ownership model, co-op, anti-griefing |
| | [QUEST_AND_EVENT_SYSTEM](docs/02-game-design/QUEST_AND_EVENT_SYSTEM.md) | EV-GD-012 | 10 quests, boss, Egg Storms, events |
| **03 Experience** | [UI_UX_REQUIREMENTS](docs/03-experience/UI_UX_REQUIREMENTS.md) | EV-UX-001 | Screens, input, accessibility |
| | [PLAYER_JOURNEY](docs/03-experience/PLAYER_JOURNEY.md) | EV-UX-002 | Emotional journey and friction points |
| | [ART_DIRECTION](docs/03-experience/ART_DIRECTION.md) | EV-UX-003 | Style, color systems, originality review |
| **04 Business** | [MONETIZATION_STRATEGY](docs/04-business/MONETIZATION_STRATEGY.md) | EV-BIZ-001 | Ethical cosmetic monetization |
| | [LIVE_OPERATIONS](docs/04-business/LIVE_OPERATIONS.md) | EV-BIZ-002 | Cadence, KPIs, safety operations |
| **05 Management** | [PROJECT_STATUS](docs/05-management/PROJECT_STATUS.md) | EV-MGT-001 | Status, consistency review, next steps |
| | [DECISION_LOG](docs/05-management/DECISION_LOG.md) | EV-MGT-002 | Decisions and reasoning |
| | [RISK_REGISTER](docs/05-management/RISK_REGISTER.md) | EV-MGT-003 | Risks and mitigations |
| | [OPEN_QUESTIONS](docs/05-management/OPEN_QUESTIONS.md) | EV-MGT-004 | Unresolved decisions with recommendations |

## Conventions

- **Requirement tags:** **[C] Confirmed** means it was stated in the Phase 1 project brief. **[P] Provisional** means it is a design recommendation pending owner review and/or playtesting.
- **All numeric values are provisional** until validated through playtesting.
- **Identifiers:** documents `EV-<AREA>-###` · species `CRT-###` · eggs `EGG-<NAME>` · cosmetics `CSM-###` · quests `Q-###` · puzzles `P-##` · nests `N-##` · zones `Z-##` · achievements `ACH-##` · decisions `D-###` · risks `R-###` · open questions `OQ-###`.
- **Single source of truth.** Each data area has exactly one owning document; other documents link to it rather than repeat it:

| Data | Owner |
|---|---|
| Egg types, odds, pity, duplicates | EGG_SYSTEM |
| Stat formulas, XP curve, elements, slots | CREATURE_SYSTEM |
| Species data | CREATURE_CATALOG |
| Evolution requirements and costs | EVOLUTION_SYSTEM |
| Cosmetic list and unlocks | COSMETIC_SYSTEM |
| Zones, puzzles, nests, resource nodes | GREEN_VALLEY |
| Player XP, unlocks, achievements, timeline | PLAYER_PROGRESSION |
| Currency sources, sinks, caps | GAME_ECONOMY |
| Quests, boss, events | QUEST_AND_EVENT_SYSTEM |

## Repository layout

```text
EggVerse/
├── README.md
└── docs/
    ├── 01-product/
    ├── 02-game-design/
    ├── 03-experience/
    ├── 04-business/
    └── 05-management/
```
