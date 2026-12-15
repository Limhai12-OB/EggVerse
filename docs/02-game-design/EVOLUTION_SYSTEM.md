# EggVerse — Evolution System

| Field | Value |
|---|---|
| Document ID | EV-GD-005 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

> **Source of truth** for: evolution stages, evolution requirements and costs, evolution materials, evolution presentation.

## 1. Purpose

Make evolution a meaningful, visible and mechanically significant milestone in each creature's life.

## 2. Scope

Five long-term stages [C]; MVP implements Baby, Juvenile and Adult [C]. Attribute formulas and level caps are owned by [CREATURE_SYSTEM §7](CREATURE_SYSTEM.md#7-attributes-p).

## 3. Stages

| # | Stage | MVP | Level cap [P] | Stage multiplier [P] | Ability rank | Unlocks |
|---|---|---|---|---|---|---|
| 1 | Baby | ✅ | 10 | 1.00 | R1 | Active ability |
| 2 | Juvenile | ✅ | 25 | 1.20 | R2 | Upgraded ability; Reinforced obstacles; new model |
| 3 | Adult | ✅ | 40 | 1.45 | R3 | Max-rank ability; **passive ability**; new model |
| 4 | Awakened | Future | 55 | 1.75 | R4 | Second passive or alternate ability form |
| 5 | Celestial | Future | 70 | 2.10 | R5 | Signature world-scale ability; unique aura |

```mermaid
flowchart LR
  B[Baby L1-10] -- L10 + Essence + Coins --> J[Juvenile L10-25]
  J -- L25 + Essence + Glimmer Stone + Coins + Mastery 25 --> A[Adult L25-40]
  A -. future .-> W[Awakened]
  W -. future .-> C[Celestial]
```

## 4. Evolution requirements [P]

### 4.1 Baby → Juvenile

| Rarity | Level | Coins | Evolution Essence |
|---|---|---|---|
| Common | 10 | 300 | 5 |
| Uncommon | 10 | 450 | 8 |
| Rare | 10 | 700 | 12 |
| Epic | 10 | 1,000 | 18 |
| Legendary | 10 | 1,500 | 25 |

### 4.2 Juvenile → Adult

| Rarity | Level | Coins | Evolution Essence | Glimmer Stones | Mastery condition |
|---|---|---|---|---|---|
| Common | 25 | 1,500 | 20 | 1 | 25 valid ability uses |
| Uncommon | 25 | 2,200 | 30 | 1 | 25 valid ability uses |
| Rare | 25 | 3,200 | 45 | 2 | 25 valid ability uses |
| Epic | 25 | 4,500 | 60 | 3 | 25 valid ability uses |
| Legendary | 25 | 6,000 | 80 | 4 | 25 valid ability uses |

**Totals to take all 15 MVP species to Adult:** 49,800 Coins · 709 Essence · 25 Glimmer Stones (checked against income in [GAME_ECONOMY §6](GAME_ECONOMY.md#6-economy-balance-model)).

### 4.3 Conditions

- **EVO-R-001 [P]:** Evolution occurs only at the **Evolution Shrine** (Sunrise Village) and only by explicit player confirmation — never automatically.
- **EVO-R-002 [P]:** The Evolution UI shows every requirement with a checkmark and a "Where do I get this?" link to sources.
- **EVO-R-003 [P]:** Evolution cannot fail and cannot be purchased or skipped with Robux.
- **EVO-R-004 [P]:** Evolution preserves nickname, cosmetics (auto-refit to the new model), level and XP.
- **EVO-R-005 [P]:** Mastery counts only **valid** ability uses (on an interactable or boss objective), with the per-target 60 s cooldown defined in [CREATURE_SYSTEM §8.1](CREATURE_SYSTEM.md#81-creature-xp-sources).

## 5. Evolution materials [P]

Materials are **non-currency**, account-bound, non-tradeable resources.

| Material | Purpose | Sources |
|---|---|---|
| **Evolution Essence** | Both evolutions | Duplicate conversion; quests; Colossus; Essence Blooms (Whisperwood); Dig Spots; puzzle first solves; refreshed nests beyond the daily egg cap |
| **Glimmer Stone** | Adult evolution | First discovery of each Glimmer Nest (12 total); Q-006 (1), Q-009 (2); 12-species collection milestone (1); Colossus daily first clear (2) and 25% chance on repeat clears |

Exact quantities per source: [GAME_ECONOMY §3](GAME_ECONOMY.md#3-currency--resource-sources).

## 6. Attribute and ability improvements

Evolution applies the stage multiplier immediately. Example (Frostling, base S 16):

| Moment | Spirit | Frost Step effect |
|---|---|---|
| Baby L10 | round(16 × 1.45 × 1.0) = 23 | 8×8 platform, 20 s × 1.23 = 24.6 s |
| Juvenile L10 (just evolved) | round(16 × 1.45 × 1.2) = 28 | **24-stud bridge**, 25.6 s |
| Juvenile L25 | round(16 × 2.2 × 1.2) = 42 | bridge, 28.4 s |
| Adult L25 (just evolved) | round(16 × 2.2 × 1.45) = 51 | bridge, **45 s base** → 68 s; can freeze waterfalls; passive *Cool Footing* (+50%) |

**EVO-R-006 [P]:** Every evolution must deliver (a) a stat increase of ≥ 20% via stage multiplier, (b) a new ability rank with a **qualitative** new capability, and (c) a new model. Juvenile→Adult additionally unlocks the passive.

## 7. Visual transformation & animation [P]

| Beat | Duration | Content |
|---|---|---|
| Gather | 1.5 s | Creature steps onto the shrine; element-colored motes swirl |
| Cocoon of light | 1.5 s | Silhouette glows in element color |
| Transform | 1.5 s | Silhouette morphs to the new stage silhouette |
| Reveal | 1.0 s | Burst; new model poses; "Juvenile!"/"Adult!" banner |
| Summary | until dismissed | Before/after stats, new ability rank description, unlocked passive |

- Skippable after the first evolution of each stage is viewed. Reduced-motion: cross-fade + summary.
- Server-wide notification (opt-out in settings) for a player's **first** Adult evolution — celebratory, not boastful (no rarity bragging).
- Stage silhouettes must differ clearly in size and shape (Baby ≈ 60%, Juvenile ≈ 80%, Adult = 100% reference height).

## 8. Balancing [P]

| Goal | Target |
|---|---|
| First Juvenile | Within the first 30 minutes (supports Q-005) |
| First Adult | Within days 2–4 for a regular player (~5–7 h cumulative) |
| All 15 at Adult | ~25–35 h cumulative (long-term goal, not required for anything) |

Tuning levers in priority order: berry drop rates → Essence per duplicate → coin costs → XP curve. Level caps change only with a decision log entry.

## 9. Cross-references

[CREATURE_SYSTEM](CREATURE_SYSTEM.md) · [CREATURE_CATALOG](CREATURE_CATALOG.md) · [GAME_ECONOMY](GAME_ECONOMY.md) · [UI_UX_REQUIREMENTS §4.6](../03-experience/UI_UX_REQUIREMENTS.md#4-screen-requirements) · [ART_DIRECTION](../03-experience/ART_DIRECTION.md)

## 10. Assumptions

- A-EVO-1: Each stage has a distinct model (45 models for MVP). Fallback if art capacity is short: Juvenile uses a scaled Baby rig with added parts (see R-001).

## 11. Open questions

- OQ-012: Distinct models for all 45 stages vs. modular reuse?
- OQ-019: Should Awakened stage (future) use a branching choice (two forms)?
