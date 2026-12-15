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

**Vertical slice playable (Prompts 03–04); art direction and design system proposed (Prompt 05).** The slice covers coins, egg collection, hatching of the 3 starters, equip and follow, the Bramble Knot puzzle, a reward and the Leaf Swirl aura, all server-authoritative and verified single-player in Studio. Prompt 05 added the brand, design tokens, UI components and screens, concept art and production guides in [`design/`](design/README.md) and `docs/08-art-production/`. These are all **Proposed**: there is no Figma file, and no final 3D assets exist yet. Prompt 06 added a headless Blender pipeline (`assets/blender/`, `python3 assets/blender/scripts/evtool.py`) with a calibration block, a test Meadow Egg and a rigged Sproutling prototype; nothing has been imported or uploaded to Roblox. Open items: multiplayer, real DataStore, device and controller testing, and 12-player performance. See [PROJECT_STATUS](docs/05-management/PROJECT_STATUS.md).

## Quick start

```bash
# once per machine: install Rokit 1.2.0 (see docs/07-engineering/DEVELOPMENT_SETUP.md)
rokit install            # rojo 7.7.1 · stylua 2.6.0 · selene 0.33.0 · lune 0.11.2 · luau-lsp 1.70.1
scripts/check.sh         # format · lint · strict typecheck · tests · build (same as CI)
rojo serve               # then Studio → Plugins → Rojo → Connect
```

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
| | [BRAND_GUIDELINES](docs/03-experience/BRAND_GUIDELINES.md) | EV-UX-004 | Logo, palette, type, usage |
| | [UI_DESIGN_SYSTEM](docs/03-experience/UI_DESIGN_SYSTEM.md) | EV-UX-005 | Tokens, contrast, components |
| | [UI_SCREEN_SPECIFICATIONS](docs/03-experience/UI_SCREEN_SPECIFICATIONS.md) | EV-UX-006 | Screens, states, flows A–E |
| | [FIGMA_HANDOFF](docs/03-experience/FIGMA_HANDOFF.md) | EV-UX-007 | Figma plan, Roblox primitive mapping |
| **04 Business** | [MONETIZATION_STRATEGY](docs/04-business/MONETIZATION_STRATEGY.md) | EV-BIZ-001 | Ethical cosmetic monetization |
| | [LIVE_OPERATIONS](docs/04-business/LIVE_OPERATIONS.md) | EV-BIZ-002 | Cadence, KPIs, safety operations |
| **05 Management** | [PROJECT_STATUS](docs/05-management/PROJECT_STATUS.md) | EV-MGT-001 | Status, consistency review, next steps |
| | [DECISION_LOG](docs/05-management/DECISION_LOG.md) | EV-MGT-002 | Decisions and reasoning |
| | [RISK_REGISTER](docs/05-management/RISK_REGISTER.md) | EV-MGT-003 | Risks and mitigations |
| | [OPEN_QUESTIONS](docs/05-management/OPEN_QUESTIONS.md) | EV-MGT-004 | Unresolved decisions with recommendations |
| **06 Architecture** | [SYSTEM_ARCHITECTURE](docs/06-architecture/SYSTEM_ARCHITECTURE.md) | EV-ARC-001 | Topology, layers, trust boundaries, stack, working assumptions (start here) |
| | [CLIENT_ARCHITECTURE](docs/06-architecture/CLIENT_ARCHITECTURE.md) | EV-ARC-002 | Controllers, UI, localization, accessibility |
| | [SERVER_ARCHITECTURE](docs/06-architecture/SERVER_ARCHITECTURE.md) | EV-ARC-003 | Lifecycle and the 16 services |
| | [DATA_MODEL](docs/06-architecture/DATA_MODEL.md) | EV-ARC-004 | Profile schema v1, limits, migrations |
| | [DATA_PERSISTENCE](docs/06-architecture/DATA_PERSISTENCE.md) | EV-ARC-005 | DataStores, session locking, saves, recovery |
| | [NETWORK_CONTRACTS](docs/06-architecture/NETWORK_CONTRACTS.md) | EV-ARC-006 | Request/event contracts |
| | [SECURITY_ARCHITECTURE](docs/06-architecture/SECURITY_ARCHITECTURE.md) | EV-ARC-007 | Threat model and controls |
| | [ABILITY_FRAMEWORK](docs/06-architecture/ABILITY_FRAMEWORK.md) | EV-ARC-008 | Verbs, interactables, Two-Solution validation |
| | [WORLD_ARCHITECTURE](docs/06-architecture/WORLD_ARCHITECTURE.md) | EV-ARC-009 | Place, tags, streaming, Studio vs Rojo |
| | [ASSET_PIPELINE](docs/06-architecture/ASSET_PIPELINE.md) | EV-ARC-010 | Rigs, naming, import, licensing |
| | [PERFORMANCE_STRATEGY](docs/06-architecture/PERFORMANCE_STRATEGY.md) | EV-ARC-011 | Provisional budgets and techniques |
| | [ADR index](docs/06-architecture/ADR/README.md) | — | Architecture decision records ADR-0001…0010 |
| **07 Engineering** | [DEVELOPMENT_SETUP](docs/07-engineering/DEVELOPMENT_SETUP.md) | EV-ENG-001 | Install, commands, troubleshooting |
| | [PROJECT_STRUCTURE](docs/07-engineering/PROJECT_STRUCTURE.md) | EV-ENG-002 | Repository and code layout |
| | [ROBLOX_STUDIO_INTEGRATION](docs/07-engineering/ROBLOX_STUDIO_INTEGRATION.md) | EV-ENG-003 | Studio/Rojo split, manual steps |
| | [CODING_STANDARDS](docs/07-engineering/CODING_STANDARDS.md) | EV-ENG-004 | Luau style and rules |
| | [TESTING_STRATEGY](docs/07-engineering/TESTING_STRATEGY.md) | EV-ENG-005 | Test layers, Lune harness |
| | [CI_CD](docs/07-engineering/CI_CD.md) | EV-ENG-006 | GitHub Actions pipeline |
| | [VERTICAL_SLICE_PLAN](docs/07-engineering/VERTICAL_SLICE_PLAN.md) | EV-ENG-007 | Next milestone (M0.5) |
| | [AI_AGENT_WORKFLOW](docs/07-engineering/AI_AGENT_WORKFLOW.md) | EV-ENG-008 | Studio MCP, Rojo/Studio ownership, agent rules ([AGENTS.md](AGENTS.md)) |
| **08 Art production** | [CREATURE_ART_GUIDE](docs/08-art-production/CREATURE_ART_GUIDE.md) | EV-ART-001 | Starter concepts, scale, attachments |
| | [EGG_ART_GUIDE](docs/08-art-production/EGG_ART_GUIDE.md) | EV-ART-002 | Egg family, states, hatch rules |
| | [ENVIRONMENT_ART_GUIDE](docs/08-art-production/ENVIRONMENT_ART_GUIDE.md) | EV-ART-003 | Green Valley direction |
| | [ANIMATION_VFX_GUIDE](docs/08-art-production/ANIMATION_VFX_GUIDE.md) | EV-ART-004 | Timing, VFX budgets, reduced motion |
| | [ASSET_PRODUCTION_CATALOG](docs/08-art-production/ASSET_PRODUCTION_CATALOG.md) | EV-ART-005 | Asset list and specifications |
| | [BLENDER_PRODUCTION_PLAN](docs/08-art-production/BLENDER_PRODUCTION_PLAN.md) | EV-ART-006 | Blender milestones (pipeline ready, B-1 needs approval) |
| | [BLENDER_SETUP](docs/08-art-production/BLENDER_SETUP.md) | EV-ART-007 | Blender install, discovery, verification, MCP evaluation |
| | [BLENDER_AGENT_WORKFLOW](docs/08-art-production/BLENDER_AGENT_WORKFLOW.md) | EV-ART-008 | `evtool.py` commands and agent rules |
| | [ASSET_PIPELINE_BLENDER](docs/08-art-production/ASSET_PIPELINE_BLENDER.md) | EV-ART-009 | Pipeline architecture, axes, budgets, performance |
| | [ASSET_NAMING_CONVENTIONS](docs/08-art-production/ASSET_NAMING_CONVENTIONS.md) | EV-ART-010 | Ids, objects, bones, clips, files |
| | [ASSET_VALIDATION](docs/08-art-production/ASSET_VALIDATION.md) | EV-ART-011 | Manifest schema and checks |
| | [ROBLOX_ASSET_IMPORT](docs/08-art-production/ROBLOX_ASSET_IMPORT.md) | EV-ART-012 | Studio import, calibration, owner steps |
| | [MATERIAL_TEXTURE_GUIDE](docs/08-art-production/MATERIAL_TEXTURE_GUIDE.md) | EV-ART-013 | Palette atlas, material library |
| | [RIGGING_ANIMATION_GUIDE](docs/08-art-production/RIGGING_ANIMATION_GUIDE.md) | EV-ART-014 | Rig and animation conventions |

## Conventions

- **Requirement tags:** **[C] Confirmed** means it was stated in a project brief. **[WA] Working assumption** is a provisional Phase 2 assumption awaiting owner confirmation. **[P] Provisional** means it is a design recommendation pending owner review and/or playtesting.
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
├── default.project.json · rokit.toml · stylua.toml · selene.toml
├── .github/workflows/ci.yml · scripts/check.sh
├── src/{shared,server,client}/   Luau source (Rojo)
├── tests/                        Lune unit & smoke tests
├── assets/                       exported models; assets/blender/ = Blender pipeline (Prompt 06)
├── design/                       brand, tokens, UI + concept SVGs, previews, prototype (Prompt 05)
└── docs/
    ├── 01-product/ … 05-management/   Phase 1 design
    ├── 06-architecture/               Phase 2 architecture + ADR/
    ├── 07-engineering/                setup, standards, testing, CI, vertical slice
    └── 08-art-production/             art guides, asset catalog, Blender pipeline docs
```

Details: [PROJECT_STRUCTURE](docs/07-engineering/PROJECT_STRUCTURE.md).
