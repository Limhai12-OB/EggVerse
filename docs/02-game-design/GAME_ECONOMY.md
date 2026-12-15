# EggVerse — Game Economy

| Field | Value |
|---|---|
| Document ID | EV-GD-010 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

> **Source of truth** for: currency and resource definitions, source/sink quantities, prices, caps, balancing model, inflation and exploit prevention.
> ⚠️ **All numerical values in this document are PROVISIONAL until validated through playtesting.**

## 1. Purpose

Define a simple, fair MVP economy that rewards active exploration, avoids excessive grinding and artificial barriers, and cannot be distorted by purchases.

## 2. Scope

Coins (primary currency) [C], non-currency resources, sources, sinks, pacing, caps, inflation/exploit controls. Evolution cost tables are owned by [EVOLUTION_SYSTEM](EVOLUTION_SYSTEM.md); cosmetic prices by [COSMETIC_SYSTEM](COSMETIC_SYSTEM.md).

## 3. Currency & resource sources

### 3.1 Inventory of currencies/resources

| Resource | Type | Cap | Tradeable | Purchasable with Robux |
|---|---|---|---|---|
| **Coins** | Primary currency [C] | 10,000,000 | No | **No** (D-003) |
| Evolution Essence | Material | 9,999 | No | No |
| Glimmer Stone | Rare material | 999 | No | No |
| Valley Berry | Consumable (50 creature XP) | 999 | No | No |

### 3.2 Coin sources

| Source | Amount | Frequency / limit |
|---|---|---|
| Quests (10) | 50–1,000 (total 3,350) | One-time |
| Zone discovery | 50 per zone (9) + 300 all zones | One-time |
| Collection milestones | 200 / 400 / 600 / 800 (total 2,000) | One-time |
| Achievements | 50–1,000 (4,150 total) | One-time |
| Puzzle first solve (P-02, P-05, P-17) | 100 | One-time |
| Puzzle repeat solve | 25 | Once per puzzle per 20 h |
| Sparkle Cache | 10–20 | 60 nodes; 10 min personal respawn |
| Egg collected | 5 | Per egg |
| Dig Spot | 25 (30% of digs) | 30 nodes; 15 min respawn |
| Duplicate conversion | 20 / 40 / 80 / 150 / 300 by rarity | Per duplicate |
| Daily Field Tasks | 100 each | 3 per day |
| Egg Storm goal reached | 100 | Per event (≈ every 35 min) |
| Ranger Trial | First: 50 / 100 / 150 (bronze/silver/gold); repeat: 50 | Repeat once per trial per 20 h |
| Colossus clear | Daily first 300; repeat 150 (first 5 repeats/day), then 40 | Per clear |
| Refreshed nest beyond daily egg cap | 25 | Per nest refresh |

### 3.3 Essence & Glimmer Stone sources

| Source | Essence | Glimmer Stone |
|---|---|---|
| Duplicate conversion | 2 / 4 / 8 / 15 / 30 by rarity | — |
| Quests | Q-004: 5 · Q-005: 3 · Q-007: 5 | Q-006: 1 · Q-009: 2 |
| Collection milestones | 6 species: 3 · 9 species: 5 | 12 species: 1 |
| Glimmer Nest first discovery | — | 1 each (12) |
| Refreshed nest beyond daily egg cap | 1 | — |
| Essence Bloom (10 nodes, 15 min) | 1 | — |
| Dig Spot (10% of digs) | 1 | — |
| Puzzles P-06, P-11, P-18 first solve | 2 | — |
| Colossus clear | Daily first 10 · repeat 5 | Daily first 2 · repeat 25% chance of 1 |

### 3.4 Valley Berry sources

Berry bushes (2 per bush, 8 min respawn), Dig Spots (60% → 2), Q-002 (5), Q-003 (10), Q-005 (10), Berry Stall purchase.

## 4. Sinks

| Sink | Price | Notes |
|---|---|---|
| Evolution — Baby → Juvenile | 300 – 1,500 by rarity | [EVOLUTION_SYSTEM §4](EVOLUTION_SYSTEM.md#4-evolution-requirements-p) |
| Evolution — Juvenile → Adult | 1,500 – 6,000 by rarity | Total for all 15 species to Adult: 49,800 |
| Coins cosmetics (7 items) | 800 – 5,000 | Total 18,000 ([COSMETIC_SYSTEM §5](COSMETIC_SYSTEM.md#5-mvp-cosmetic-catalog-20-c--count--p--items--costs)) |
| Valley Berries (Berry Stall) | 20 Coins each | Converts Coins into creature XP; unlimited |
| *Upgrade costs* | — | MVP has no separate creature "upgrade" purchases beyond evolution and berries (avoids pay-to-progress shapes later) |

**Hatching, renaming, equipping, re-equipping cosmetics and travel are free** (D-012).

## 5. Pacing targets [P]

| Window | Coins earned (target) | Primary spend |
|---|---|---|
| First 30 min | ~900–1,200 (quest-heavy) | First Juvenile (300) |
| First hour | ~2,000–2,600 | 2–3 Juveniles, berries |
| Day 1 (~3 h) | ~7,000–8,500 | Juveniles for most species; first cosmetic |
| Week 1 (~11 h) | ~22,000–27,000 | First Adults (1,500–3,200 each), several cosmetics |
| Steady state | **1,700–2,300 Coins/hour** active play | Remaining Adults, cosmetics, berries |

### 5.1 Steady-state income estimate (mid-game, per hour of active play)

| Source | Assumption | Coins/h |
|---|---|---|
| Sparkle Caches | ~30 caches × 15 | 450 |
| Egg pickups | 30 eggs × 5 | 150 |
| Duplicate conversion | ~14 duplicates × ~27 avg | 380 |
| Dig Spots | 12 digs × 30% × 25 | 90 |
| Puzzle repeats | 6 × 25 | 150 |
| Colossus repeats | 1.5 clears × 150 | 225 |
| Egg Storm goals | 1.5 × 100 | 150 |
| Ranger Trials (repeat) | — | 50 |
| Field Tasks (300/day amortized over ~3 h) | — | 100 |
| **Total** | | **≈ 1,745** (+300 for the daily first boss clear) |

## 6. Economy balance model

```mermaid
flowchart LR
  subgraph Sources
    Q[Quests & milestones<br/>one-time]
    E[Exploration<br/>caches, digs, eggs]
    D[Duplicates]
    B[Boss & events]
  end
  subgraph Wallet
    C((Coins))
    ES((Essence))
    GS((Glimmer))
  end
  subgraph Sinks
    EV[Evolution]
    CO[Cosmetics]
    BE[Berries → XP]
  end
  Q --> C
  E --> C
  D --> C
  D --> ES
  B --> C
  B --> ES
  B --> GS
  E --> GS
  C --> EV
  ES --> EV
  GS --> EV
  C --> CO
  C --> BE
```

| Resource | Total finite demand (MVP) | Approx. hours to meet at target rates | Check |
|---|---|---|---|
| Coins | 49,800 (evolutions) + 18,000 (cosmetics) = 67,800 | ~11,450 one-time (quests 3,350 · zones 750 · milestones 2,000 · achievements 4,150 · puzzles 300 · trials 900) + ~32 h at 1,745/h → ~30–35 h | ✅ meaningful through long-term loop |
| Essence | 709 (all to Adult) | ~55–65/h → ~11–13 h | ✅ not the bottleneck |
| Glimmer Stones | 25 | 16 one-time + 2/day (+ repeats) → ~5 days of daily clears | ✅ gentle daily gate for Adults only |

## 7. Economy balancing rules [P]

- **ECO-R-001:** No single source may exceed **35%** of steady-state coin income (prevents degenerate single-activity farming).
- **ECO-R-002:** No wait timers on core actions; respawn timers exist only on world nodes, and many nodes exist in parallel so exploration is always rewarding.
- **ECO-R-003:** No requirement may demand more than **~2 hours** of play beyond the natural loop at the point it is first encountered (anti-grind wall check during playtests).
- **ECO-R-004:** Repeatable rewards decay softly (boss repeat coins after 5 clears/day) instead of hard-stopping.
- **ECO-R-005:** Any change to egg rates, duplicate values or XP curves requires re-running §6.

## 8. Inflation prevention [P]

- No trading/marketplace in MVP → no player-to-player inflation vector [C].
- Large, durable sinks (evolutions to Adult, cosmetics) sized to ≈ 30+ hours of income.
- Berries provide an open-ended sink that converts Coins to XP at a fixed rate (not a power ceiling bypass: level caps still require evolution).
- Hard caps on wallets (§3.1). Telemetry tracks median and p95 wallet balances; if p50 exceeds 20,000 Coins at day 7, add sinks (new cosmetics) rather than reducing sources.
- Future worlds introduce new sinks before new large sources.

## 9. Exploit prevention [P]

| Threat | Control |
|---|---|
| Client-side reward spoofing | All grants are **server-authoritative**; client only requests actions |
| Teleport/speed collection | Server validates distance (≤ 8 studs) and plausible travel time between pickups |
| Spawn manipulation | Personal spawn tokens issued by the server; one token per spawn point per respawn window |
| Ability XP spam | XP only on valid targets; 60 s per-target cooldown |
| AFK farming | No idle rewards; event participation requires recent input (≤ 60 s) |
| Boss leeching | Participation threshold ([MULTIPLAYER_DESIGN §7](MULTIPLAYER_DESIGN.md#7-fair-reward-distribution-p)) |
| Duplication (dupe glitches) | Atomic, idempotent grant transactions; session locking on save data (technical phase) |
| Alt-account feeding | Impossible in MVP (no trading/gifting) |
| Anomalies | Flag players earning > 3× expected hourly rates for review; never auto-punish |

## 10. Cross-references

[EVOLUTION_SYSTEM](EVOLUTION_SYSTEM.md) · [COSMETIC_SYSTEM](COSMETIC_SYSTEM.md) · [EGG_SYSTEM](EGG_SYSTEM.md) · [PLAYER_PROGRESSION](PLAYER_PROGRESSION.md) · [QUEST_AND_EVENT_SYSTEM](QUEST_AND_EVENT_SYSTEM.md) · [MONETIZATION_STRATEGY](../04-business/MONETIZATION_STRATEGY.md)

## 11. Assumptions

- A-ECO-1: Activity frequencies in §5.1 are designer estimates; replace with playtest telemetry.
- A-ECO-2: Roblox DataStore/session locking can support atomic grants (technical phase).

## 12. Open questions

- OQ-022: Should Coins ever be purchasable? Recommendation: **never** (D-003); listed only for owner confirmation.
