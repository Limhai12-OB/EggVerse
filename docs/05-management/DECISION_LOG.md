# EggVerse — Decision Log

| Field | Value |
|---|---|
| Document ID | EV-MGT-002 |
| Version | 0.2.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Record significant design decisions, alternatives considered, and reasoning, so future changes are made deliberately.

## 2. Scope

Phase 1 and Phase 2 decisions. Status values: **Confirmed** (from brief) · **Proposed** (recommendation awaiting owner approval) · **Working assumption** (provisional, from the Phase 2 brief, awaiting owner review) · **Approved** · **Superseded**.

## 3. Decisions

| ID | Date | Decision | Alternatives considered | Reasoning | Status | Affects |
|---|---|---|---|---|---|---|
| D-001 | 2026-12-15 | **Hybrid egg ownership:** personal-instanced world eggs/nests/resources; shared Egg Storm goals; individual boss rewards | Fully shared; fully personal | Shared causes stealing/camping and harms young players; fully personal feels less social. Hybrid keeps fairness and adds shared moments | Proposed | EGG_SYSTEM, MULTIPLAYER_DESIGN |
| D-002 | 2026-12-15 | No paid randomized eggs or any paid random items | Paid eggs with disclosed odds | Brief requirement; ethical stance; young audience | Confirmed | EGG_SYSTEM, MONETIZATION |
| D-003 | 2026-12-15 | Coins are the only currency and are **never** sold; materials are non-currency and non-tradeable | Premium currency; sellable Coins | Keeps economy un-buyable; avoids obscured pricing | Proposed (Coins as primary: Confirmed) | GAME_ECONOMY |
| D-004 | 2026-12-15 | MVP uses 5 rarity tiers (Common–Legendary); Mythical & Secret deferred | All 7 tiers in MVP | 15 species can't meaningfully populate 7 tiers; saves rare tiers for new worlds | Proposed | EGG_SYSTEM |
| D-005 | 2026-12-15 | Visible Hatch Luck pity (Rare+ ≤ 10, Epic ≤ 50 standard hatches) + New Species Bias | Hidden pity; no pity | Transparency and fairness; limits RNG frustration | Proposed | EGG_SYSTEM |
| D-006 | 2026-12-15 | **Two-Solution Rule** for main-path obstacles | Single-element gates | Prevents RNG hard-blocking progression; supports player creativity | Proposed | CREATURE_SYSTEM, GREEN_VALLEY, QUESTS |
| D-007 | 2026-12-15 | Starter choice of 3 (Sproutling / Emberpup / Puddlet) | Random starter; single fixed starter | Early meaningful choice; ensures tutorial is deterministic | Proposed | QUESTS, CATALOG |
| D-008 | 2026-12-15 | Progression puzzle state is per-player; co-op puzzle P-16 shared | All shared; all personal | Prevents griefing/blocking while keeping some cooperation | Proposed | MULTIPLAYER, GREEN_VALLEY |
| D-009 | 2026-12-15 | Skins are universal material variations; cosmetics account-wide | Per-species bespoke skins | Scales across species cheaply; clear ownership | Proposed | COSMETIC_SYSTEM, ART |
| D-010 | 2026-12-15 | All 20 MVP cosmetics earnable through free play | Some MVP cosmetics Robux-only | Builds trust; paid cosmetics added separately later (OQ-001) | Proposed | COSMETIC_SYSTEM, MONETIZATION |
| D-011 | 2026-12-15 | 3 equip slots (L1 / L2 / L6) | 1, 2, 4–6 slots | Supports elemental problem-solving without cluttering mobile HUD; 36 followers max per server | Proposed | CREATURE_SYSTEM |
| D-012 | 2026-12-15 | Hatching is free and instant (no timers, no fee); renaming free | Incubation timers; coin hatch fee | Timers invite pay-to-skip pressure; fees punish collection | Proposed | EGG_SYSTEM, ECONOMY |
| D-013 | 2026-12-15 | Equal boss rewards above a participation threshold; no damage leaderboard | Contribution-ranked rewards | Fairness, supports helping play, reduces pressure | Proposed | MULTIPLAYER, QUESTS |
| D-014 | 2026-12-15 | Legendary (Verdantis) guaranteed at 14/14 species registered | Luck only; paid route | Deterministic route to every species | Proposed | EGG_SYSTEM, PROGRESSION |
| D-015 | 2026-12-15 | Level caps per stage 10 / 25 / 40; level does not reset on evolution | Reset levels per stage | Simpler mental model; evolution is a clear milestone | Proposed | CREATURE_SYSTEM, EVOLUTION |
| D-016 | 2026-12-15 | Three attributes: Power / Agility / Spirit | HP/Attack/Defense combat stats | No combat outside boss; attributes map to exploration (cooldown, duration) and boss damage | Proposed | CREATURE_SYSTEM |
| D-017 | 2026-12-15 | Duplicates: player chooses Keep or Convert; optional auto-convert by rarity | Auto-merge; forced release | Player agency; resources from duplicates fund evolution | Proposed | EGG_SYSTEM |
| D-018 | 2026-12-15 | No PvP; creatures non-colliding with players | Opt-in PvP | Audience & pillar 6 | Proposed (PvP ranked exclusion: Confirmed) | MULTIPLAYER |
| D-019 | 2026-12-15 | No idle/AFK rewards | Idle income | Pillar 3 (active exploration) and anti-bot | Proposed | CORE_GAMEPLAY, ECONOMY |
| D-020 | 2026-12-15 | Single source of truth per data domain (see README) | Repeat numbers across docs | Avoids drift and conflicts | Proposed | All |
| D-021 | 2026-12-15 | Daily boss first-clear bonus & Field Tasks, **no** streak systems or login calendars | Login streak calendar | Avoids manipulative retention | Proposed | QUESTS, PROGRESSION |

### 3.1 Phase 2 working assumptions (provisional — owner review required, **not** confirmed approvals)

Status **Working assumption** = recorded from the Prompt 02 brief so architecture can proceed; the owner may change any of them.

| ID | Date | Decision | Alternatives considered | Reasoning | Status | Affects |
|---|---|---|---|---|---|---|
| D-022 | 2026-12-15 | Team: one primary developer assisted by AI coding agents | Small team | Drives small explicit codebase, strong automated checks | Working assumption | All engineering |
| D-023 | 2026-12-15 | Milestone-based timeline, no fixed release date; vertical slice milestone before full MVP | Fixed date | Quality over date; reduces risk | Working assumption | MVP_SCOPE, ROADMAP |
| D-024 | 2026-12-15 | Reusable modular models and original placeholder assets | Bespoke final art from the start | Lets gameplay proceed before art; scales species | Working assumption | ASSET_PIPELINE, ART_DIRECTION |
| D-025 | 2026-12-15 | English launch; all text externalized and localization-ready | Multi-language launch | Lower scope; no rework later | Working assumption | CLIENT_ARCHITECTURE (resolves OQ-009 for MVP) |
| D-026 | 2026-12-15 | Roblox-native analytics only, minimal data collection | External analytics | Privacy, no backend, young audience | Working assumption | SECURITY, LIVE_OPERATIONS (resolves OQ-015) |
| D-027 | 2026-12-15 | One Roblox Place for the MVP; additional Places for future worlds only if justified | Place per world/zone | Simplicity, social density | Working assumption | WORLD_ARCHITECTURE, ADR-0006 (resolves OQ-020) |
| D-028 | 2026-12-15 | Fully free initial MVP; optional paid cosmetics possibly later | Paid cosmetics at launch | Focus on core loop; trust | Working assumption | MONETIZATION (resolves OQ-001 for MVP) |
| D-029 | 2026-12-15 | 12 players per server, subject to performance testing | 8 / 20 | Matches Phase 1 multiplayer design | Working assumption | PERFORMANCE_STRATEGY (resolves OQ-007 provisionally) |
| D-030 | 2026-12-15 | No custom external backend for the MVP | Custom web backend/DB | Cost, security, scope | Working assumption | SYSTEM_ARCHITECTURE |

### 3.2 Phase 2 technical decisions (Proposed; details in ADRs)

| ID | Date | Decision | Alternatives considered | Reasoning | Status | Affects |
|---|---|---|---|---|---|---|
| D-031 | 2026-12-15 | Environment isolation: Studio uses in-memory data by default; `studio`/`dev`/`prod` DataStore scopes; production only for listed PlaceIds | Single scope | Never touch production data from Studio | Proposed | ADR-0007, DATA_PERSISTENCE |
| D-032 | 2026-12-15 | Egg inventory stored as counts per egg type (supersedes EGG_SYSTEM §8.1 "stored individually") | Individual egg records | No per-egg properties in MVP | Proposed | ADR-0005, EGG_SYSTEM, DATA_MODEL |
| D-033 | 2026-12-15 | Toolchain Rojo + Rokit; no framework; native DataStore adapter (ProfileStore fallback); guarded RemoteFunctions; Lune CI tests; strict typing | Knit, ProfileStore, Studio-only tests | See ADR-0001…0004, 0008…0010 | Proposed | Engineering |
| D-034 | 2026-12-15 | Add a **vertical slice** milestone (M0.5) before full MVP, keeping the full MVP scope | Cut MVP scope | Validates tech and fun early | Proposed | MVP_SCOPE, VERTICAL_SLICE_PLAN |

## 4. Cross-references

[OPEN_QUESTIONS](OPEN_QUESTIONS.md) · [RISK_REGISTER](RISK_REGISTER.md) · [PROJECT_STATUS](PROJECT_STATUS.md)

## 5. Assumptions

- Decisions marked *Proposed* are recommendations until the owner approves them in review.

## 6. Open questions

- Owner to mark each Proposed decision Approved / changed.
