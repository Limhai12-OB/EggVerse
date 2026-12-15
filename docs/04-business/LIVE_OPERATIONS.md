# EggVerse — Live Operations

| Field | Value |
|---|---|
| Document ID | EV-BIZ-002 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Plan how EggVerse is operated after launch: content cadence, events, analytics, community, safety and incident handling.

## 2. Scope

Post-launch operations principles and plans. Feature sequencing is in [FEATURE_ROADMAP](../01-product/FEATURE_ROADMAP.md).

## 3. Principles [P]

- **LO-R-001:** Events offer cosmetics and fun, never exclusive power.
- **LO-R-002:** Time-limited cosmetics return in later rotations (≥ annually).
- **LO-R-003:** Balance changes that **reduce** rewards are rare, announced, and explained; preference for adding sinks/content over nerfs.
- **LO-R-004:** No manipulative scheduling (e.g., events timed to school hours to induce truancy-like play; late-night-only events).

## 4. Content cadence (target) [P]

| Cadence | Content |
|---|---|
| Continuous | Egg Storms, Colossus, Field Tasks |
| Every 2 weeks | Small update: 1–2 cosmetics, bug fixes, QoL |
| Monthly | Mini-event (weekend Egg Storm festival, community goals) |
| Quarterly | Seasonal event (cosmetic) and/or new world/region |

## 5. Analytics & KPIs [P]

| Category | KPIs |
|---|---|
| Onboarding funnel | Q-001 → Q-003 → Q-005 completion; time to first hatch/evolution; drop-off points |
| Retention | D1, D7, D30; session length; sessions/day |
| Progression | Level distribution by day; species count distribution; evolution counts; stuck-quest detection |
| Economy | Coins/Essence/Glimmer earn & spend rates; wallet median/p95; source shares (ECO-R-001) |
| Collection fairness | Hatches to Rare/Epic (validate pity); time to 14/14 |
| Multiplayer | Boss attempts/clears; average participants; Egg Storm participation |
| Performance | Client FPS by device tier, memory, server heartbeat |
| Safety | Reports per 1k sessions; filtered name rate |

Analytics must use Roblox-approved mechanisms and must not collect personal data (OQ-015).

## 6. Event types (future) [P]

- **Egg Storm Festival** (weekend): storm frequency ×2, cosmetic shells for eggs.
- **Community Goal:** server-cluster global count (e.g., 1M eggs hatched) unlocks a cosmetic for all.
- **Seasonal events:** see [QUEST_AND_EVENT_SYSTEM §10](../02-game-design/QUEST_AND_EVENT_SYSTEM.md#10-future-seasonal-events-not-mvp-p).

## 7. Community & safety operations [P]

- Official community spaces per Roblox's allowed channels (Roblox group); patch notes in-game ("What's new" panel).
- Moderation: handle reports; collaborate with Roblox safety tooling; never request personal info.
- Bug/exploit response: severity tiers (S1 economy-breaking/dupe → hotfix ≤ 24 h; S2 progression blocker → ≤ 72 h; S3 cosmetic → next update).
- Data integrity: player data backups/versioning strategy defined in technical phase; compensation policy for data loss (restore + apology cosmetic, never Robux-equivalent compensation via paid items).

## 8. Release process (high level) [P]

Internal test → closed playtest (friends/family, incl. children with parental consent through appropriate channels) → open beta (limited servers) → launch. Each step has go/no-go criteria in [PROJECT_STATUS](../05-management/PROJECT_STATUS.md) once defined.

## 9. Cross-references

[FEATURE_ROADMAP](../01-product/FEATURE_ROADMAP.md) · [MONETIZATION_STRATEGY](MONETIZATION_STRATEGY.md) · [GAME_ECONOMY](../02-game-design/GAME_ECONOMY.md) · [RISK_REGISTER](../05-management/RISK_REGISTER.md)

## 10. Assumptions

- A-LO-1: The team can sustain a biweekly update cadence after launch (capacity unknown — OQ-007).

## 11. Open questions

- OQ-015 analytics approach; OQ-023 daily reset timezone.
