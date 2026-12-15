# EggVerse — Feature Roadmap

| Field | Value |
|---|---|
| Document ID | EV-PRD-005 |
| Version | 0.2.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Sequence development phases and post-MVP features. Dates are not committed; durations are relative and depend on team capacity (OQ-007).

## 2. Scope

Development phases through launch and the post-launch feature pipeline.

## 3. Development phases [P]

| Phase | Name | Goal | Exit criteria |
|---|---|---|---|
| **1** | Game Design & Product Foundation | This documentation set | Owner review & sign-off; open questions triaged |
| 2 | Technical Architecture | Architecture, data schema, networking model, tooling, coding standards ([docs/06-architecture](../06-architecture/SYSTEM_ARCHITECTURE.md)) | Architecture docs approved |
| 3 | Project Initialization | Rojo project, pinned toolchain, bootstrap/lifecycle, contracts, persistence primitives, tests, CI | Foundation checks green; owner review |
| 3a | **M0.5 Vertical Slice** (D-034) | One small area, one egg type, 3 starters, hatching, 1 follower, 1 ability, 1 puzzle, 1 cosmetic, basic inventory & Coins, real persistence, minimal HUD ([VERTICAL_SLICE_PLAN](../07-engineering/VERTICAL_SLICE_PLAN.md)) | Tech risks retired (persistence, networking, followers on mobile); core loop feels good |
| 3b | Expanded Slice | Sunrise Village + Sprout Path + Meadows; 3 starters + 3 species; equip/1 evolution | Fun & clarity validated in playtest (incl. mobile) |
| 4 | MVP Content Build (Alpha) | All MVP features greyboxed then art-passed; boss prototype | All acceptance criteria testable |
| 5 | Beta | Balance, performance, accessibility, safety review; closed/open beta | KPIs within provisional targets; no S1/S2 bugs |
| 6 | Launch (v1.0) | Public release | Launch checklist complete |

```mermaid
flowchart LR
  P1[1 Design] --> P2[2 Tech architecture] --> P3[3 Project init] --> VS[3a Vertical slice M0.5] --> XS[3b Expanded slice] --> P4[4 MVP alpha] --> P5[5 Beta] --> P6[6 Launch v1.0]
  P6 --> V11[v1.1 QoL & cosmetic shop]
  V11 --> V12[v1.2 World 2 Volcano Kingdom]
  V12 --> V13[v1.3 Social: parties, trading study]
  V13 --> V20[v2.0 Frozen Realm + Awakened stage]
```

## 4. Post-MVP pipeline [P]

| Release | Candidate features | Dependencies |
|---|---|---|
| v1.1 | Cosmetic shop (if not at launch, OQ-001), outfit presets, emotes pack, Ranger Trials (if cut), QoL from beta feedback | Monetization policy re-check |
| v1.2 | **World 2 — Volcano Kingdom** (new species, eggs, boss), level cap raise, Mythical tier | World framework from MVP |
| v1.3 | Parties (shared quest progress); **trading** design study with safety review | Safety/legal review; economy model update |
| v1.4 | Seasonal event framework (returning cosmetics) | Live-ops tooling |
| v2.0 | **World 3 — Frozen Realm**, Awakened stage, Secret tier | Art pipeline maturity |
| v2.x | Sky Kingdom, **breeding** (transparent outcomes), **personal islands** with decorations | Economy & data model extensions |
| v3.0 | Cosmic Universe, Celestial stage, Shadow & Cosmic elements | — |
| Later | Opt-in **competitive racing** (cosmetic rewards only) | Anti-cheat |

Trading, breeding, competitive racing and personal islands are documented here as **future features, not MVP requirements** [C].

## 5. Cross-references

[MVP_SCOPE](MVP_SCOPE.md) · [WORLD_DESIGN](../02-game-design/WORLD_DESIGN.md) · [MULTIPLAYER_DESIGN §11](../02-game-design/MULTIPLAYER_DESIGN.md#11-future-multiplayer-features-not-mvp-c) · [LIVE_OPERATIONS](../04-business/LIVE_OPERATIONS.md)

## 6. Assumptions

- A-RM-1: Each post-launch release is ~4–10 weeks apart, capacity permitting.

## 7. Open questions

- OQ-007 (team capacity) determines dates.
