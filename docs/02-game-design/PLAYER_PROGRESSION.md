# EggVerse — Player Progression

| Field | Value |
|---|---|
| Document ID | EV-GD-009 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

> **Source of truth** for: player levels & XP, level unlocks, achievements, collection milestones, titles, exploration milestones, world unlock requirements, and the progression timeline. All numbers [P].

## 1. Purpose

Ensure players always understand their next goal and make meaningful progress without spending Robux [C].

## 2. Scope

Player-level progression and meta-goals. Creature progression is in [CREATURE_SYSTEM](CREATURE_SYSTEM.md) and [EVOLUTION_SYSTEM](EVOLUTION_SYSTEM.md); quests in [QUEST_AND_EVENT_SYSTEM](QUEST_AND_EVENT_SYSTEM.md).

## 3. Player levels

- MVP level cap: **30**. Formula: XP to next level = `round_to_10(100 × L^1.35)`. Total XP to level 30: **121,030**.

| Level | XP to next | Cumulative to reach next | Level | XP to next | Cumulative to reach next |
|---|---|---|---|---|---|
| 1 | 100 | 100 | 16 | 4,220 | 30,880 |
| 2 | 250 | 350 | 17 | 4,580 | 35,460 |
| 3 | 440 | 790 | 18 | 4,950 | 40,410 |
| 4 | 650 | 1,440 | 19 | 5,320 | 45,730 |
| 5 | 880 | 2,320 | 20 | 5,710 | 51,440 |
| 6 | 1,120 | 3,440 | 21 | 6,100 | 57,540 |
| 7 | 1,380 | 4,820 | 22 | 6,490 | 64,030 |
| 8 | 1,660 | 6,480 | 23 | 6,890 | 70,920 |
| 9 | 1,940 | 8,420 | 24 | 7,300 | 78,220 |
| 10 | 2,240 | 10,660 | 25 | 7,710 | 85,930 |
| 11 | 2,550 | 13,210 | 26 | 8,130 | 94,060 |
| 12 | 2,860 | 16,070 | 27 | 8,560 | 102,620 |
| 13 | 3,190 | 19,260 | 28 | 8,990 | 111,610 |
| 14 | 3,530 | 22,790 | 29 | 9,420 | 121,030 |
| 15 | 3,870 | 26,660 | 30 | — (cap) | — |

### 3.1 Player XP sources

| Source | Player XP |
|---|---|
| Egg collected | 15 |
| Egg hatched | 25 (+100 if new species) |
| Valid ability use | 10 (per-target 60 s cooldown) |
| Puzzle solved (first / repeat) | 75 / 10 |
| Glimmer Nest first discovery | 200 |
| Quest completion | 100–1,500 ([QUEST_AND_EVENT_SYSTEM §4](QUEST_AND_EVENT_SYSTEM.md#4-mvp-quests-10-c--count)); total 6,000 |
| Daily Field Task | 100 each (3/day) |
| Egg Storm server goal reached (participant) | 150 |
| Colossus clear (daily first / repeat) | 600 / 300 |
| Achievement | 50–500 |

Target pace: ~6,000 player XP/hour in the first hours (quests front-loaded), settling at ~4,500–5,500/hour → level 30 in ~22–26 hours.

## 4. Level unlocks

| Level | Unlock |
|---|---|
| 2 | Equip slot 2 |
| 4 | Daily Field Tasks on the Quest Board |
| 5 | CSM-017 Explorer Scarf |
| 6 | Equip slot 3 |
| 10 | Ranger Trials; eligible for Q-009 (Thornroot Grove) |
| 15 | CSM-010 Autumn |
| 20 | (Future) World 2 requirement component |
| 25 | Title: *Seasoned Explorer* |
| 30 | Title: *Valley Legend* (MVP cap) |

## 5. Collection milestones

| Species registered | Reward |
|---|---|
| 3 | 200 Coins |
| 6 | 400 Coins + 3 Essence |
| 9 | 600 Coins + 5 Essence |
| 12 | 800 Coins + 1 Glimmer Stone |
| 14 (all non-legendary) | **Verdantis egg (fixed outcome)** |
| 15 | CSM-001 Golden + title *Master Collector* |

## 6. Progression timeline

Cumulative active play time; values are design targets to validate in playtests.

| Moment | What the player has done | State (targets) |
|---|---|---|
| **First 60 seconds** | Spawned, greeted by Elder Bram, chose a starter egg, watched it start hatching | 1 creature; understands "eggs → creatures" |
| **First 5 minutes** | Hatched starter, used its ability on the Bramble Knot, collected 3 eggs, entered Blossom Meadows; Q-001 done, Q-002 done | Level 2; slot 2 unlocked; 2–3 creatures |
| **First 15 minutes** | Q-003 done (hatched several, fed berries, equipped 2); met Ranger Koa; crossed into the Brook | Level 3–4; 4–5 species; first duplicate decision |
| **First 30 minutes** | Q-004 done; first creature evolved to Juvenile (Q-005); first puzzle rewards | Level 5–6; slot 3; 6–7 species; Explorer Scarf |
| **First hour** | Entered the Quarry; started Q-007; maybe Q-006 in the Hollow; first Glimmer Nest | Level 7–8; 8–9 species; Q-008 likely done (Flower Crown) |
| **First day (~3 h)** | Q-007 and Q-009 done; first Colossus clear (Q-010) with others; first Guardian Egg | Level 12–13; 10–11 species; 1st Epic likely; Ranger Trials unlocked |
| **First week (~10–12 h)** | Daily first boss clears; most nests found; Adult evolutions | Level 20–22; 13–15 species (Verdantis possible); 2–4 Adults; 4–7 cosmetics |

## 7. World unlock requirements

| World | Requirement |
|---|---|
| Green Valley | Start |
| Volcano Kingdom (future) | Q-010 complete · player level 20 · 10 species registered |
| Later worlds | See [WORLD_DESIGN §4](WORLD_DESIGN.md#4-worlds-overview) |

No world can be unlocked with Robux.

## 8. Achievements (MVP)

| ID | Name | Condition | Reward |
|---|---|---|---|
| ACH-01 | First Crack | Hatch 1 egg | 50 Coins |
| ACH-02 | Egg Enthusiast I/II/III | Collect 50 / 250 / 1,000 eggs | 100 / 300 / 800 Coins; II grants title *Egg Seeker* |
| ACH-03 | Hatcher I/II/III | Hatch 25 / 100 / 250 eggs | 100 Coins / CSM-013 Firefly Glow / title *Hatch Master* |
| ACH-04 | Nest Finder | Discover 1 Glimmer Nest | 100 Coins |
| ACH-05 | Valley Explorer | Discover all 12 Glimmer Nests | CSM-002 Crystal + title *Valley Explorer* |
| ACH-06 | Puzzle Solver I/II | Solve 10 / 20 distinct puzzles | 200 / 500 Coins |
| ACH-07 | Circuit Master | Solve P-13–P-16 | CSM-005 Cyber |
| ACH-08 | Growing Up | Evolve 1 creature to Juvenile | 100 Coins |
| ACH-09 | All Grown Up | Evolve 1 creature to Adult | 300 Coins |
| ACH-10 | Evolutionist I/II | Evolve 3 / 5 creatures to Adult | CSM-011 Leaf Swirl / title *Evolutionist* |
| ACH-11 | Colossus Toppler I/II/III | Clear the Colossus 1 / 10 / 25 times | 200 Coins / CSM-003 Galaxy / 1,000 Coins |
| ACH-12 | Storm Chaser I/II | Reach 1 / 10 Egg Storm goals | 100 Coins / CSM-012 Spark Halo |
| ACH-13 | Ranger's Pride | Gold on all 3 Ranger Trials | CSM-019 Butterfly Wings |
| ACH-14 | Elementalist | Own creatures of all 8 MVP elements | Title *Elementalist* |
| ACH-15 | Ice Architect | Create 100 ice platforms | CSM-006 Frost |
| ACH-16 | Deep Diver | Discover the Mirror Lake Grotto | CSM-015 Bubble Trail |
| ACH-17 | Helping Hand | Participate in 5 boss clears where ≥1 participant was on their first clear | 300 Coins + title *Helping Hand* (social, rewards helping newcomers) |

## 9. Titles

Displayed under the player name (one selected). MVP titles: Newcomer (default), Egg Seeker, Hatch Master, Valley Explorer, Valley Guardian (Q-010), Elementalist, Evolutionist, Master Collector, Helping Hand, Seasoned Explorer (L25), Valley Legend (L30).

## 10. Exploration milestones

Zone discovery (first entry to each of 9 zones): 50 Coins + 100 player XP each, plus a map reveal. Discovering all 9 zones: 300 Coins. Lore tablets (6, hidden in zones) fill a "Valley Journal" (narrative reward only).

## 11. Cross-references

[QUEST_AND_EVENT_SYSTEM](QUEST_AND_EVENT_SYSTEM.md) · [GAME_ECONOMY](GAME_ECONOMY.md) · [COSMETIC_SYSTEM](COSMETIC_SYSTEM.md) · [PLAYER_JOURNEY](../03-experience/PLAYER_JOURNEY.md) · [EGG_SYSTEM](EGG_SYSTEM.md)

## 12. Assumptions

- A-PP-1: Typical session length 20–35 min; "first day" ≈ 3 h cumulative across 1–4 sessions.
- A-PP-2: Players play with others often enough for boss clears; solo clears remain possible (scaling).

## 13. Open questions

- OQ-008: Daily login reward — recommendation: none in MVP beyond Field Tasks and the daily first boss clear.
