# EggVerse — Open Questions

| Field | Value |
|---|---|
| Document ID | EV-MGT-004 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Consolidate unresolved design and product decisions that require owner input, with a recommendation for each.

## 2. Scope

All open questions referenced across the documentation. Priority: **P1** = needed before technical architecture · **P2** = needed before vertical slice · **P3** = before MVP content lock.

## 3. Questions

| ID | Question | Recommendation | Priority | Raised in |
|---|---|---|---|---|
| OQ-001 | Launch with paid cosmetics, or fully free MVP and add the shop in v1.1? | Free MVP; shop in v1.1 after economy/sentiment validation | P2 | MONETIZATION, COSMETIC |
| OQ-002 | Which Roblox maturity/content label is targeted, and does boss tone fit it? | Target the broadest label; complete questionnaire early | P2 | VISION, AUDIENCE |
| OQ-003 | Include a party system (shared quest progress) in MVP? | No — post-MVP v1.3 | P3 | MULTIPLAYER |
| OQ-004 | Any chat restrictions beyond Roblox defaults (e.g., disable chat in boss)? | Roblox defaults + quick reactions; no custom chat | P3 | MULTIPLAYER |
| OQ-005 | Wild creature encounters/battles outside the boss? | No in MVP; revisit for World 2 | P2 | CORE_GAMEPLAY |
| OQ-006 | Undo window for converted creatures? | Yes: 10-second undo toast | P3 | EGG_SYSTEM |
| OQ-007 | Team size, roles, art production approach, and timeline | Needed to schedule; drives flex-list use | **P1** | MVP_SCOPE, ART, LIVE_OPS |
| OQ-008 | Daily login rewards? | None beyond Field Tasks & daily boss first-clear | P3 | PROGRESSION |
| OQ-009 | Launch languages | English at MVP; text externalized for later localization | P1 (for text pipeline) | AUDIENCE, UI |
| OQ-010 | Is 12 players viable for boss performance on low-end mobile? | Validate in vertical slice load test; fallback 10 | P2 | MULTIPLAYER |
| OQ-011 | Boss: on-demand summon vs. scheduled spawns | On-demand with 3-min server cooldown | P3 | QUESTS, MULTIPLAYER |
| OQ-012 | Distinct models for all 45 stages vs. modular reuse | Distinct Baby & Adult; Juvenile modular if needed | P2 | EVOLUTION, ART |
| OQ-013 | Do accessories fit all species via standard attachments? | Yes with per-species offset tuning; hide on clashes | P3 | COSMETIC |
| OQ-014 | Should creature nicknames be visible to other players at all? | Yes, filtered per viewer, with report option; setting to hide others' nicknames | P2 | CREATURE_SYSTEM |
| OQ-015 | Analytics approach and data policy | Roblox-native analytics; no personal data | P1 | LIVE_OPS |
| OQ-016 | Elemental damage chart in future combat? | No in MVP; consider for World 2 boss variety | P3 | CREATURE_SYSTEM |
| OQ-017 | Portable "Field Nest" hatching | Post-MVP QoL | P3 | EGG_SYSTEM |
| OQ-018 | Should Verdantis R3 bridges be usable by others? | No in MVP (consistent with personal state) | P3 | CATALOG |
| OQ-019 | Branching forms at the Awakened stage | Decide during World 2 design | P3 | EVOLUTION |
| OQ-020 | Worlds as separate places vs. one streamed place | Decide in technical architecture | **P1** | WORLD_DESIGN |
| OQ-021 | Should Whisperwood Hollow be accessible before Q-006? | Yes (quest only guides) | P3 | GREEN_VALLEY |
| OQ-022 | Should Coins ever be purchasable? | Never | P2 | ECONOMY |
| OQ-023 | Daily reset time zone | UTC, displayed as local countdown-free "resets daily" text | P2 | QUESTS |
| OQ-024 | Voiced NPCs or text + sound barks? | Text + barks in MVP | P3 | UI, ART |

## 4. Cross-references

[DECISION_LOG](DECISION_LOG.md) · [RISK_REGISTER](RISK_REGISTER.md) · [PROJECT_STATUS](PROJECT_STATUS.md)

## 5. Assumptions

- Recommendations are the designer's proposals; owner decisions will be recorded in the Decision Log.
