# EggVerse — Risk Register

| Field | Value |
|---|---|
| Document ID | EV-MGT-003 |
| Version | 0.2.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Track product, design, technical, business and safety risks with mitigations and owners.

## 2. Scope

Risks identified in Phase 1. Likelihood/Impact: L / M / H. Owners are roles until a team is assigned.

## 3. Risks

| ID | Risk | Category | L | I | Mitigation | Owner | Status |
|---|---|---|---|---|---|---|---|
| R-001 | Art volume (45 creature models + 20 cosmetics + 9 zones) exceeds capacity | Production | H | H | Shared rig standard; material-zone skins; flex list (modular Juveniles); vertical slice first | Art lead | Open |
| R-002 | Economy imbalance (too grindy or too fast) | Design | M | H | Provisional tables, telemetry, tuning levers in priority order, ECO rules | Economy designer | Open |
| R-003 | RNG frustration in collection | Design | M | M | Visible pity, New Species Bias, Verdantis deterministic route | Game designer | Open |
| R-004 | Roblox policy changes affect monetization/features | Business/Compliance | M | H | Policy re-check gate before monetized features; cosmetics-only design is low-risk | Product owner | Open |
| R-005 | Child safety issues (names, chat, harassment) | Safety | M | H | Roblox text filtering, report/block, no custom chat, no personal info, moderation process | Product owner | Open |
| R-006 | Mobile performance with 12 players × 3 followers + VFX | Technical | H | H | LOD, visibility settings, VFX tiers, early load test in vertical slice | Tech lead | Open |
| R-007 | Exploits/duplication break economy | Technical | M | H | Server authority, atomic grants, session locking, anomaly flags | Tech lead | Open |
| R-008 | Player data loss/corruption | Technical | L | H | Versioned saves, backups, migrations, compensation policy | Tech lead | Open |
| R-009 | Content consumed faster than produced (post-launch churn) | Business | H | M | Repeatable loops (boss, storms, trials), achievements, roadmap cadence | Producer | Open |
| R-010 | Ability-puzzle system complexity (glide, dive, per-player state) | Technical/Design | M | H | Verb component architecture; flex list item 2; early prototype | Tech lead | Open |
| R-011 | Lower revenue due to ethical monetization | Business | M | M | Strong cosmetic catalog, private servers, retention-led strategy | Product owner | Accepted |
| R-012 | Discoverability in a crowded genre | Business | H | M | Distinct hook (abilities open the world), strong thumbnail/icon, co-op moments for sharing | Marketing | Open |
| R-013 | Griefing in shared spaces | Design | L | M | Personal state, no collision, no PvP, report tools | Game designer | Mitigated by design |
| R-014 | Accessibility gaps on console/mobile | UX | M | M | Launch-blocking accessibility checklist; device testing matrix | UX lead | Open |
| R-015 | Creature/name similarity to existing IP | Legal | M | H | Originality review checklist; name searches | Art lead / Legal | Open |
| R-016 | Two-Solution Rule constrains level design or is violated late | Design | M | M | Puzzle-solver matrix maintained during greybox; automated check implemented (`ContentValidator`, CI) | Level designer | Mitigating |
| R-017 | Boss too hard solo / too easy at 12 players | Design | M | M | Scaling formula tuning; telemetry by party size | Game designer | Open |
| R-018 | Custom DataStore session locking has a defect (data loss/duplication) | Technical | M | H | Pure tested lock transforms; fault-injection tests on InMemoryAdapter; dev-experience multi-server tests; ProfileStore fallback (ADR-0004) | Developer | Open |
| R-019 | Lune Roblox shim diverges from real engine behaviour (false test confidence) | Technical | M | M | Keep engine calls out of rule modules; Studio smoke checks each milestone; evaluate Open Cloud Luau Execution (OQ-026) | Developer | Open |
| R-020 | Rojo sync accidentally overwrites/deletes Studio-built world content | Technical | L | H | Project maps code roots only (ADR-0002); never map Workspace; place version history; `.rbxm` exports | Developer | Open |
| R-021 | Single developer + AI agents: review bandwidth and knowledge concentration | Production | M | M | CI gates, ADRs, small PRs, docs as agent context | Owner | Open |
| R-022 | Studio test accidentally writes to production data | Technical | L | H | In-memory default in Studio; `studio` scope opt-in; production PlaceIds explicit (ADR-0007) | Developer | Open |

## 4. Cross-references

[MVP_SCOPE §6](../01-product/MVP_SCOPE.md#6-complexity-validation) · [DECISION_LOG](DECISION_LOG.md) · [OPEN_QUESTIONS](OPEN_QUESTIONS.md)

## 5. Assumptions

- Likelihood/impact ratings are qualitative estimates pending team and schedule information.

## 6. Open questions

- Assign named owners once the team is defined (OQ-007).
