# EggVerse — Project Status

| Field | Value |
|---|---|
| Document ID | EV-MGT-001 |
| Version | 0.2.0 |
| Status | Current |
| Last updated | 2026-12-15 |

## 1. Purpose

Record where the project stands, what was delivered, what was checked for consistency, and what happens next.

## 2. Scope

Project-level status across phases.

## 3. Current phase

| Item | Status |
|---|---|
| **Phase** | 2 — Technical Architecture & 3 — Project Initialization |
| **State** | ✅ Architecture docs + foundation code complete — ⏸ **awaiting project owner review** |
| Phase 1 | ✅ Complete (design docs); corrections applied in Phase 2 (see §5.1) |
| Gameplay code | **None.** No gameplay feature (currency, hatching, evolution, monetization) has been implemented |
| Technical infrastructure | ✅ Rojo project, pinned toolchain (Rokit), bootstrap & lifecycle, logging, environment, typed contracts, readiness handshake, persistence primitives (in-memory), content data + validator, Lune tests, CI workflow |
| Final assets | None |
| Foundation verification (Prompt 02.1) | ✅ 2026-12-15: checks green (107 tests), Rojo build + `rojo serve` OK, Rojo plugin installed; boot now fails closed on invalid content. Studio MCP server registered for Claude Code (awaiting Studio toggle + client restart, [AI_AGENT_WORKFLOW](../07-engineering/AI_AGENT_WORKFLOW.md)). ⏳ **Studio runtime smoke test not yet run** ([ROBLOX_STUDIO_INTEGRATION §4](../07-engineering/ROBLOX_STUDIO_INTEGRATION.md#4-verifying-the-foundation-in-studio)) |
| Next milestone | M0.5 Vertical Slice ([VERTICAL_SLICE_PLAN](../07-engineering/VERTICAL_SLICE_PLAN.md)) — after owner review |

## 4. Phase 1 deliverables

| Area | Document | ID | Status |
|---|---|---|---|
| Product | GAME_VISION | EV-PRD-001 | Draft v0.1.0 |
| Product | GAME_DESIGN_DOCUMENT | EV-PRD-002 | Draft v0.1.0 |
| Product | TARGET_AUDIENCE | EV-PRD-003 | Draft v0.1.0 |
| Product | MVP_SCOPE | EV-PRD-004 | Draft v0.1.0 |
| Product | FEATURE_ROADMAP | EV-PRD-005 | Draft v0.1.0 |
| Game design | CORE_GAMEPLAY | EV-GD-001 | Draft v0.1.0 |
| Game design | EGG_SYSTEM | EV-GD-002 | Draft v0.1.0 |
| Game design | CREATURE_SYSTEM | EV-GD-003 | Draft v0.1.0 |
| Game design | CREATURE_CATALOG | EV-GD-004 | Draft v0.1.0 |
| Game design | EVOLUTION_SYSTEM | EV-GD-005 | Draft v0.1.0 |
| Game design | COSMETIC_SYSTEM | EV-GD-006 | Draft v0.1.0 |
| Game design | WORLD_DESIGN | EV-GD-007 | Draft v0.1.0 |
| Game design | GREEN_VALLEY | EV-GD-008 | Draft v0.1.0 |
| Game design | PLAYER_PROGRESSION | EV-GD-009 | Draft v0.1.0 |
| Game design | GAME_ECONOMY | EV-GD-010 | Draft v0.1.0 |
| Game design | MULTIPLAYER_DESIGN | EV-GD-011 | Draft v0.1.0 |
| Game design | QUEST_AND_EVENT_SYSTEM | EV-GD-012 | Draft v0.1.0 |
| Experience | UI_UX_REQUIREMENTS | EV-UX-001 | Draft v0.1.0 |
| Experience | PLAYER_JOURNEY | EV-UX-002 | Draft v0.1.0 |
| Experience | ART_DIRECTION | EV-UX-003 | Draft v0.1.0 |
| Business | MONETIZATION_STRATEGY | EV-BIZ-001 | Draft v0.1.0 |
| Business | LIVE_OPERATIONS | EV-BIZ-002 | Draft v0.1.0 |
| Management | PROJECT_STATUS | EV-MGT-001 | Current |
| Management | DECISION_LOG | EV-MGT-002 | 21 decisions (2 confirmed, 19 proposed) |
| Management | RISK_REGISTER | EV-MGT-003 | 17 risks |
| Management | OPEN_QUESTIONS | EV-MGT-004 | 24 questions (4 × P1: OQ-007, OQ-009, OQ-015, OQ-020) — Phase 2 adds OQ-025…029 |

## 5. Consistency review (Phase 1 cross-check)

### 5.1 Checks performed

- Brief requirements vs. documents: every brief item (§§2–21) is mapped to a source document (see [README](../../README.md#documentation-index)).
- MVP counts: 1 world · 5 egg types · 15 species · 3 stages · 20 cosmetics · 1 currency · 10 quests · 1 boss · 12 players — all consistent across MVP_SCOPE, GDD and the source documents.
- Numerical cross-checks: quest reward totals (3,350 Coins / 6,000 PXP / 3,600 CXP); evolution totals (49,800 Coins / 709 Essence / 25 Glimmer Stones); coin cosmetic total (18,000); XP curve totals; egg pools vs. catalog egg sources (all 15 species obtainable from at least one repeatable free source; Verdantis also deterministic).
- Main-path obstacles vs. Two-Solution Rule: P-01, P-07, P-13–P-15, P-19, P-20 each have ≥ 2 solutions, at least one of which is a Common-rarity species or a starter.
- Internal links and section anchors validated by script.

### 5.2 Findings and resolutions

| # | Finding | Resolution |
|---|---|---|
| F-1 | Glimmer Stone sources in EVOLUTION_SYSTEM omitted the 12-species collection milestone | Added |
| F-2 | Species-count pace in EGG_SYSTEM (14 in week 1) differed from PLAYER_PROGRESSION (13–15) | Aligned to 13–15 |
| F-3 | Meadow Egg spawn zones omitted Whisperwood Hollow listed in GREEN_VALLEY | Added |
| F-4 | Keyboard hotkey conflict (Tab = inventory vs. menu hub) between CORE_GAMEPLAY and UI_UX | Tab = menu hub; G = eggs |
| F-5 | Equip slot unlock levels needed to match the first-15-minutes timeline | Set to L2 / L6 in all docs |
| F-6 | Ancient Conduit gates initially had two Uncommon-only solutions | Added Air windmill (Breezle, Common) and Earth crank (Mossback) |
| F-7 | Broken section anchors (headings with requirement tags) | Fixed |

### 5.3 Known tensions (accepted, flagged for review)

- **Crystal skin (CSM-002)** requires all 12 nests, which needs Rivertail (Rare) for N-05 — acceptable because it's an optional prestige cosmetic.
- **Quests vs. nest rewards:** Q-006 and the N-08 first discovery both grant a Glimmer Egg and a Glimmer Stone. This is intentional early generosity; it can be trimmed during tuning.
- **Boss Phase 3** benefits most from Electric/Ice; Tackle guarantees everyone can contribute, but players without those elements will clear more slowly.

### 5.1 Phase 2 corrections to Phase 1 documents

| Issue | Fix |
|---|---|
| PROJECT_STATUS counted 3 P1 questions; OPEN_QUESTIONS has 4 (OQ-007, 009, 015, 020) | Count corrected; OQ-009 marked P1 consistently |
| GDD said "6 stations/NPC hubs"; GREEN_VALLEY lists 8 stations & NPCs | GDD corrected to 8 |
| GAME_ECONOMY: achievements "≈ 4,000" Coins; actual sum of PLAYER_PROGRESSION rewards is 4,150 | Corrected; one-time Coins breakdown (≈ 11,450) added |
| EGG_SYSTEM §8.1: eggs "stored individually" | Changed to counts per type (ADR-0005 / D-032) |
| Working assumptions from Prompt 02 | Recorded as D-022…D-030 (provisional) and linked from OQ-001/007/009/010/015/020 |
| Vertical slice milestone | Added to MVP_SCOPE and FEATURE_ROADMAP (D-034), full MVP kept |

Re-verified with scripts (Phase 2): egg tier weights sum to 100 for every egg and variant; species attribute sums match rarity budgets (30/36/42/48/56); every egg pool references existing species of the matching rarity; quest prerequisites exist and are acyclic; quest totals 3,350 Coins / 6,000 PXP / 3,600 CXP; evolution totals 49,800 Coins / 709 Essence / 25 Glimmer Stones; coin cosmetics 18,000; steady-state income 1,745 Coins/h; Two-Solution Rule holds for all main-path puzzles; all Markdown links and anchors resolve.

## 6. MVP complexity validation summary

See [MVP_SCOPE §6](../01-product/MVP_SCOPE.md#6-complexity-validation). Conclusion: feasible if data persistence and the ability-verb framework come first, art uses a shared rig standard, and the flex list is used if needed. Top risks: art volume (R-001), mobile performance (R-006), ability/puzzle complexity (R-010).

## 7. Next steps (after owner review)

1. Owner reviews *Proposed* decisions and *Working assumptions* D-022…D-034 in the [DECISION_LOG](DECISION_LOG.md) and the [ADRs](../06-architecture/ADR/README.md).
2. Owner confirms or changes the P1 working assumptions (OQ-007, OQ-009, OQ-015, OQ-020).
3. Owner completes the manual Studio steps in [DEVELOPMENT_SETUP](../07-engineering/DEVELOPMENT_SETUP.md) and confirms the readiness indicator shows "Ready".
4. Start **M0.5 Vertical Slice**, beginning with PlayerDataService + DataStore adapter ([VERTICAL_SLICE_PLAN](../07-engineering/VERTICAL_SLICE_PLAN.md)).

## 8. Cross-references

[DECISION_LOG](DECISION_LOG.md) · [RISK_REGISTER](RISK_REGISTER.md) · [OPEN_QUESTIONS](OPEN_QUESTIONS.md) · [FEATURE_ROADMAP](../01-product/FEATURE_ROADMAP.md)

## 9. Assumptions

- All numbers are provisional until playtesting.

## 10. Open questions

- See [OPEN_QUESTIONS](OPEN_QUESTIONS.md); P1 items now carry working assumptions that let Phase 2 proceed, pending owner confirmation.
