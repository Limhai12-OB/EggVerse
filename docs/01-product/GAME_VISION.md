# EggVerse — Game Vision

| Field | Value |
|---|---|
| Document ID | EV-PRD-001 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Phase | 1 — Game Design & Product Foundation |
| Last updated | 2026-12-15 |

> Requirement tags: **[C]** = Confirmed (stated in the Phase 1 project brief). **[P]** = Provisional design recommendation, pending owner review and/or playtesting. See [README](../../README.md#conventions).

## 1. Purpose

Define *why* EggVerse exists, what experience it delivers, and the design pillars every later decision must be tested against.

## 2. Scope

Covers product vision, positioning, design pillars, and success criteria. Does not cover system details (see [GAME_DESIGN_DOCUMENT](GAME_DESIGN_DOCUMENT.md)) or numbers (see [GAME_ECONOMY](../02-game-design/GAME_ECONOMY.md)).

## 3. Vision statement

**Working title:** EggVerse [C]
**Tagline:** *Collect. Hatch. Evolve. Explore.* [C]
**Platform:** Roblox — desktop, mobile, tablet, console [C]

EggVerse is a multiplayer adventure where players explore mysterious worlds, discover eggs, hatch unique creatures, evolve them, customize their look, and use their creatures' **functional abilities** to open up the world [C]. A Fire creature burns a bramble wall; an Ice creature freezes a stream into a bridge; an Electric creature wakes an ancient machine. **Your collection is your toolkit.**

### 3.1 What makes EggVerse different

| Typical pet simulator | EggVerse |
|---|---|
| Pets are stat multipliers for clicking | Creatures have abilities that change what you can reach and do [C] |
| Progress = repetitive clicking / idling | Progress = exploring, solving, discovering [C] |
| Paid randomized eggs drive revenue | No paid randomized eggs; cosmetics-only monetization [C] |
| Rarity is the only goal | Each species has a gameplay role; commons stay useful [P] |
| Opaque odds and endless RNG | Published odds, visible pity meter, deterministic routes to every species [P] |

### 3.2 Experience goals

1. **Curiosity** — every area hints at something you can't reach *yet*, and at which creature might get you there.
2. **Delight** — hatching is a celebration; each creature has personality.
3. **Mastery** — evolving a creature visibly and mechanically improves what it can do.
4. **Togetherness** — other players make the world feel alive and help defeat the Colossus.
5. **Fairness** — players of every age and budget feel the game respects their time and money.

## 4. Design pillars [C — pillar list] / [P — interpretation]

Each pillar includes a **test question** that reviewers must apply to any proposed feature.

| # | Pillar | Influence on gameplay | Influence on product decisions | Test question |
|---|---|---|---|---|
| 1 | Accessible gameplay | One-button context interaction; abilities triggered from a 3-slot hotbar; no twitch skill required for progression | Mobile-first UI, readable fonts, reduced-motion and colorblind support are launch requirements, not polish | Could an 8-year-old on a phone complete this unaided? |
| 2 | Meaningful creature collection | Every species unlocks or improves an exploration interaction | Content is added as *species with roles*, not stat recolors | Does this creature change what the player can do? |
| 3 | Exploration and discovery | Hidden nests, puzzles, and gated areas reward curiosity | Level design budget prioritized over currency sinks | Is the reward for looking around better than the reward for standing still? |
| 4 | Long-term progression | Creature levels, 3 MVP evolution stages, player levels, collection index, achievements | Progression is pace-tuned for weeks, not hours, without hard walls | Is there always a next goal the player can see and pursue for free? |
| 5 | Creature customization | Skins, auras, trails, accessories, names | Cosmetics are fully separated from power | Does this item change power? (Must be "no") |
| 6 | Social multiplayer | Shared world, co-op boss, Egg Storm server goals | No PvP; no competitive loss caused by others | Is another player here a help, never a threat? |
| 7 | Fair monetization | Nothing purchasable affects progression speed or power | No paid random items, no timers to skip, no pressure tactics | Would we be comfortable explaining this purchase to a parent? |
| 8 | Replayability | Daily-refreshing nests, repeatable boss, Egg Storms, trials, collection goals | Content systems are data-driven to allow frequent additions | Is the 20th play session still interesting? |
| 9 | Player creativity | Multiple elemental solutions to puzzles; cosmetic combinations; naming | Puzzles authored with ≥2 valid solutions where on the main path | Can players solve this their own way? |
| 10 | Expandable content | Worlds, species, elements, cosmetics, quests defined as data | Identifier schemes and catalog formats designed for growth | Can we add World 2 without rewriting systems? |

## 5. Target positioning

- **Primary audience:** players aged ~9–15 who enjoy collection and adventure; **secondary:** older teens and adults who enjoy collection completion and co-op (see [TARGET_AUDIENCE](TARGET_AUDIENCE.md)).
- **Genre:** creature collection × adventure × light RPG × multiplayer progression [C].
- **Comparable genres** (not specific titles to copy): pet collection simulators, adventure-puzzle games with ability-gated exploration ("metroidvania-lite"), cooperative raid events.

## 6. Success criteria (provisional, for MVP evaluation) [P]

| Metric | Provisional target | Rationale |
|---|---|---|
| Tutorial completion (Q-001→Q-003) | ≥ 75% of new players | Validates first-session clarity |
| First evolution within first session | ≥ 40% of players who play 30+ min | Validates early progression pace |
| Day-1 retention | ≥ 25% | Typical healthy Roblox casual benchmark range (to be validated) |
| Day-7 retention | ≥ 8% | Long-term loop health |
| Average session length | 20–35 min | Active play without excessive grind |
| Share of players who complete Q-010 in week 1 | ≥ 30% of D7 retained | Boss accessible, not elite-only |
| Purchase-related negative feedback | Near zero; tracked qualitatively | Fair-monetization pillar |

All targets are hypotheses to be validated in beta; see [LIVE_OPERATIONS](../04-business/LIVE_OPERATIONS.md).

## 7. Non-goals

- Not an idle/AFK game; no rewards for being idle [P].
- Not a competitive PvP game [C — ranked PvP excluded from MVP].
- Not a gambling-adjacent product: no paid random items, ever [C].
- Not a replica of any existing franchise; all creatures, names, and worlds are original [C].

## 8. Cross-references

- [GAME_DESIGN_DOCUMENT](GAME_DESIGN_DOCUMENT.md) · [TARGET_AUDIENCE](TARGET_AUDIENCE.md) · [MVP_SCOPE](MVP_SCOPE.md) · [CORE_GAMEPLAY](../02-game-design/CORE_GAMEPLAY.md) · [MONETIZATION_STRATEGY](../04-business/MONETIZATION_STRATEGY.md) · [DECISION_LOG](../05-management/DECISION_LOG.md)

## 9. Assumptions

- A-VIS-1: The team can produce stylized original creature art at the volume required (15 species × 3 stages for MVP).
- A-VIS-2: Roblox continues to support the device set and social features assumed here.
- A-VIS-3: Retention benchmarks are illustrative; real targets will be recalibrated after soft launch.

## 10. Open questions

- OQ-001 (launch with or without paid cosmetics) and OQ-002 (age-rating/maturity questionnaire outcome) — see [OPEN_QUESTIONS](../05-management/OPEN_QUESTIONS.md).
