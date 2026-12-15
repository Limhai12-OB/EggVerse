# EggVerse — Player Journey

| Field | Value |
|---|---|
| Document ID | EV-UX-002 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Describe the player's experience over time — emotions, touchpoints, and friction risks — to guide UX, tutorial and content decisions.

## 2. Scope

Experiential journey from first launch to week one and beyond. Quantitative targets (levels, species counts) are owned by [PLAYER_PROGRESSION §6](../02-game-design/PLAYER_PROGRESSION.md#6-progression-timeline) and are not repeated here.

## 3. Journey map

```mermaid
journey
  title First week in EggVerse
  section First minutes
    Arrive in Sunrise Village: 4: Player
    Choose a starter egg: 5: Player
    Hatch starter: 5: Player
    Clear the Bramble Knot: 5: Player
  section First session
    Collect & hatch eggs: 5: Player
    Meet Ranger Koa / Brook: 4: Player
    First evolution: 5: Player
  section First day
    Ruins conduits: 4: Player
    First Colossus clear with others: 5: Player
  section First week
    Hunt nests & species: 4: Player
    First Adult evolution: 5: Player
    Earn achievement cosmetics: 4: Player
```

## 4. Stages

| Stage | Player goal | Desired feeling | Key touchpoints | Friction risks | Mitigation |
|---|---|---|---|---|---|
| **Arrival (0–1 min)** | Understand where they are | Wonder, welcome | Vista of the valley; Elder Bram; three glowing starter eggs | Text walls; slow loading | ≤ 2 lines of dialogue; pictogram prompts; minimal loading screen |
| **First creature (1–5 min)** | Get a creature, see it act | Ownership, delight | Starter choice; full hatch animation; P-01 Bramble Knot | Indecision on starter | Short ability preview loops; "You can collect the others later!" |
| **Learning the loop (5–15 min)** | Collect, hatch, equip | Momentum | Sprout Path eggs; Hatchery; Pip's guidance; first duplicate | Confusion about duplicates | Simple keep/convert dialog with a recommendation |
| **First horizon (15–30 min)** | Expand the world | Curiosity, achievement | Rope bridge to the Brook; dimmed element icons on obstacles; first evolution | Not knowing what to do next | Quest tracker + waypoint; Field Tasks unlocking |
| **Exploration (30–60 min)** | Find secrets | Discovery | Quarry, Hollow, first Glimmer Nest chime | Getting stuck on single-element optional content | Clear "needs Ice or Air" icons; optional content labeled |
| **Together (day 1)** | Beat the Colossus | Belonging, triumph | Server-wide countdown; co-op phases; equal rewards | Intimidation, unclear mechanics | Telegraphs, no penalty for failure, "Helping Hand" incentive for veterans |
| **Mastery (week 1)** | Complete collection, Adults | Pride, self-expression | Index silhouettes; Hatch Luck meter; Adult evolutions; cosmetics | Grind fatigue; RNG frustration | Pity, New Species Bias, Verdantis milestone, multiple income sources |
| **Long-term (week 2+)** | Personal goals, community | Belonging | Achievements, titles, Ranger gold, helping newcomers | Content exhaustion before World 2 | Live-ops cadence ([LIVE_OPERATIONS](../04-business/LIVE_OPERATIONS.md)) |

## 5. Returning-player experience [P]

- On return, a single "Welcome back" panel summarizes: Field Tasks available, boss daily bonus available, any new cosmetics unlocked. **No guilt messaging** (no "you missed X days").
- Quest tracker resumes the last active quest with a waypoint.

## 6. Session end experience [P]

- After major milestones (quest complete, evolution, boss clear) show a brief session-summary card (coins earned, new species, next suggested goal) — a natural stopping point, not a retention trap.

## 7. Cross-references

[PLAYER_PROGRESSION](../02-game-design/PLAYER_PROGRESSION.md) · [CORE_GAMEPLAY](../02-game-design/CORE_GAMEPLAY.md) · [UI_UX_REQUIREMENTS](UI_UX_REQUIREMENTS.md) · [GREEN_VALLEY §6](../02-game-design/GREEN_VALLEY.md#6-tutorial-area--sprout-path-p)

## 8. Assumptions

- A-PJ-1: Most players experience their first boss with others present; solo fallback is supported by scaling.

## 9. Open questions

- None beyond those listed in linked documents.
