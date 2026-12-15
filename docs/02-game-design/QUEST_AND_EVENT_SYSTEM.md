# EggVerse — Quest & Event System

| Field | Value |
|---|---|
| Document ID | EV-GD-012 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

> **Source of truth** for: quest types, the 10 MVP quests, daily Field Tasks, Ranger Trials, the Thornroot Colossus boss, Egg Storms, and future seasonal events. All numbers [P].

## 1. Purpose

Give players clear, varied goals that teach systems, pace progression, and create cooperative moments.

## 2. Scope

Tutorial, main, side quests; exploration and creature challenges; boss; server-wide events; seasonal events (future).

## 3. Quest framework [P]

| Type | Purpose | Giver | Repeatable |
|---|---|---|---|
| Tutorial | Teach core verbs | Elder Bram, Pip | No |
| Main | Drive world progression and story | Elder Bram | No |
| Side | Encourage exploration/collection | Ranger Koa, Quest Board | No |
| Daily Field Tasks | Light daily variety, no streaks | Quest Board | Daily (3) |
| Exploration challenges (Ranger Trials) | Skill/traversal mastery | Ranger Koa | Yes (rewards 1×/20 h) |
| Creature-specific challenges | Mastery of each species | Collection Index | One-time badges |
| Boss encounters | Co-op challenge | Altar of Awakening | Yes |
| Server-wide events (Egg Storms) | Shared excitement | Automatic | Yes |
| Seasonal events | Live-ops variety (future) | Event NPCs | Seasonal, returning |

**QST-R-001 [P]:** Every quest objective has a tracker entry, a world waypoint (toggleable), and a pictogram.
**QST-R-002 [P]:** Main-path objectives never require a specific species; they require an *element verb* with ≥2 valid elements (Two-Solution Rule) or any creature.
**QST-R-003 [P]:** Quests never expire and never require Robux.

## 4. MVP quests (10) [C — count]

```mermaid
flowchart LR
  Q1[Q-001 Welcome] --> Q2[Q-002 First Steps] --> Q3[Q-003 Hatch & Grow] --> Q4[Q-004 Babbling Brook]
  Q4 --> Q5[Q-005 Growing Up] --> Q7[Q-007 Ancient Conduits] --> Q9[Q-009 Trials of the Grove] --> Q10[Q-010 Heart of the Valley]
  Q4 --> Q6[Q-006 Lights in the Hollow]
  Q3 --> Q8[Q-008 Collector's Path]
```

| ID | Name | Type | Description | Objectives | Prerequisites | Completion condition | Rewards |
|---|---|---|---|---|---|---|---|
| Q-001 | Welcome to Green Valley | Tutorial | Elder Bram welcomes you and offers a starter egg. | 1) Talk to Elder Bram · 2) Choose a starter egg · 3) Hatch it | None | Starter hatched | 50 Coins · 100 PXP · 100 CXP · starter creature |
| Q-002 | First Steps | Tutorial | Your new friend can clear the way. | 1) Clear the Bramble Knot (P-01) with your starter · 2) Collect 3 Meadow Eggs on the Sprout Path · 3) Enter Blossom Meadows | Q-001 | All objectives done | 100 Coins · 150 PXP · 200 CXP · 5 Valley Berries |
| Q-003 | Hatch & Grow | Tutorial | Pip shows you how to raise a team. | 1) Hatch 3 eggs at the Hatchery · 2) Feed a creature a Valley Berry · 3) Equip 2 creatures | Q-002 | All objectives done | 150 Coins · 250 PXP · 300 CXP · 10 Valley Berries · unlocks batch hatching |
| Q-004 | The Babbling Brook | Main | Ranger Koa lowers the rope bridge to the Brook. | 1) Talk to Ranger Koa · 2) Cross to the Brook · 3) Collect 3 Brook Eggs · 4) Reach the Brook Lookout | Q-003 | Lookout reached | 200 Coins · 400 PXP · 400 CXP · 5 Essence · 1 Brook Egg |
| Q-005 | Growing Up | Main | Sage Ofelia teaches evolution. | 1) Raise any creature to level 10 · 2) Evolve it to Juvenile at the Evolution Shrine | Q-004 | A creature reaches Juvenile | 250 Coins · 500 PXP · 300 CXP · 3 Essence · 10 Valley Berries |
| Q-006 | Lights in the Hollow | Side | Strange lights flicker in Whisperwood. | 1) Talk to Ranger Koa · 2) Light the Lantern Path (P-10) — Fire, Nature-glow or Light · 3) Find the hollow-log nest (N-08) | Q-004 | N-08 discovered | 300 Coins · 600 PXP · 400 CXP · 1 Glimmer Egg · 1 Glimmer Stone |
| Q-007 | Ancient Conduits | Main | The Ruins hum with sleeping power. | 1) Open the Quarry entrance (P-07) · 2) Reach the Ancient Ruins · 3) Power Conduit Gates A, B, C (P-13–P-15) — Electric, Earth crank or Air windmill | Q-005 | All three gates powered | 400 Coins · 700 PXP · 500 CXP · 5 Essence · 1 Burrow Egg |
| Q-008 | Collector's Path | Side | Pip wants to see your collection grow. | Register 8 species in the Collection Index | Q-003 | 8 species registered | 400 Coins · 800 PXP · CSM-016 Flower Crown · 1 Meadow Egg |
| Q-009 | Trials of the Grove | Main | Thornroot Grove tests whether you are ready. | 1) Open the Thornroot Gate (P-19) · 2) Complete the 3 Guardian Trials (P-20) | Q-007 · player level 10 | Trials complete | 500 Coins · 1,000 PXP · 600 CXP · 2 Glimmer Stones |
| Q-010 | Heart of the Valley | Main | The Thornroot Colossus awakens. Calm it with friends. | Qualify in a successful Thornroot Colossus encounter (§8) | Q-009 | Qualifying clear | 1,000 Coins · 1,500 PXP · 800 CXP · title *Valley Guardian* · first-ever-clear Guardian Egg (§8.5) |

PXP = player XP; CXP = creature XP to each equipped creature. **Totals:** 3,350 Coins · 6,000 PXP · 3,600 CXP.

## 5. Daily Field Tasks [P]

- Unlock at player level 4. Three tasks per day from a pool, e.g., "Collect 10 eggs", "Solve 2 puzzles", "Use abilities 15 times", "Hatch 5 eggs", "Gather 6 berries", "Join an Egg Storm".
- 100 Coins + 100 PXP each. Reset daily (UTC, provisional). **No streaks, no streak loss**, no "come back or lose" messaging. Uncompleted tasks are simply replaced.
- One free reroll per day.

## 6. Exploration challenges — Ranger Trials [P]

| ID | Trial | Zone | Requirement | Medals (time) |
|---|---|---|---|---|
| T-1 | Meadow Dash | Meadows | Any | Gold 45 s · Silver 60 s · Bronze 90 s |
| T-2 | Brook Crossing | Brook | Ice or Air glide | Gold 50 s · Silver 70 s · Bronze 100 s |
| T-3 | Cliff Glide | Windy Cliffs | Any (Air helps) | Gold 60 s · Silver 80 s · Bronze 120 s |

Unlock at player level 10. Rewards in [GAME_ECONOMY §3.2](GAME_ECONOMY.md#32-coin-sources). Gold on all three → CSM-019.

## 7. Creature-specific challenges [P]

Per species, tracked in the Collection Index:
- **Mastery badges:** 25 / 100 / 500 valid ability uses → bronze / silver / gold badge (cosmetic badge on the creature card). 25 uses is also the Adult mastery condition.
- **Signature feats** (one per species, cosmetic badge), e.g., Frostling "Make an ice path across Mirror Lake", Gliderwing "Glide from the Sky Beacon to the village".

## 8. Cooperative boss — Thornroot Colossus

### 8.1 Concept
An ancient tree-giant, tangled by a corrupting thorn blight, rampages in Thornroot Grove. Players don't "kill" it — they **cleanse** it; on defeat it calms, bows, and returns to sleep (age-appropriate tone).

### 8.2 Summoning & availability [P]
- Summoned at the Altar of Awakening by any player who completed Q-009 (players who haven't may still join and qualify for rewards, but not Q-010 credit until Q-009 is done).
- 30 s gathering countdown, announced server-wide.
- Server cooldown: 3 min after an encounter ends. Encounter time limit: 8 min (on failure: no penalty, the Colossus returns to sleep).

### 8.3 Scaling [P]
`HP = 15,000 × (1 + 0.7 × (players − 1))` (players counted at end of the gathering countdown, updated if players join during Phase 1). Target clear time: 3–5 min at typical Juvenile power.

### 8.4 Phases [P]

| Phase | HP range | Mechanic | Elements that help | Universal option |
|---|---|---|---|---|
| 1 — Bark Armor | 100–66% | Colossus takes 25% damage until all 4 Root Pillars are cleansed | Fire (burn), Nature (untangle), Earth (heave boulders into pillars) | Tackle the pillars (slow) |
| 2 — Spore Storm | 66–33% | Spore clouds hide the weak point and slow players | Air (Gust) and Water (Splash) clear clouds; Light (Truthlight) reveals the weak point (+50% damage while revealed) | Tackle |
| 3 — Heartwood Exposed | 33–0% | The core opens every 20 s for 6 s; hits on the open core deal ×2 | Electric and Ice abilities **hold the core open** +3 s | Tackle |

Boss attacks (all telegraphed with ground markers ≥ 1.5 s in advance, color + pattern for accessibility):
- **Root Slam** — circular AoE, knockback.
- **Thorn Wave** — expanding ring to jump over.
- **Seed Barrage** — scattered small circles.

Being hit pushes the player back and may "daze" them (2 s). Three hits within 10 s → knocked out → respawn at the safe ring after 5 s. **No loss of items, XP or rewards.**

### 8.5 Rewards [P]

| Condition | Rewards |
|---|---|
| First-ever qualifying clear | Q-010 rewards + **Guardian Egg (first-clear table: Epic 90% / Legendary 10%)** + the daily-first rewards below except its egg (one Guardian Egg total) |
| Daily first qualifying clear (per player per 20 h) | Guardian Egg (daily table) · 300 Coins · 10 Essence · 2 Glimmer Stones · 600 PXP · 300 CXP |
| Repeat clears | 150 Coins (first 5/day, then 40) · 5 Essence · 25% chance 1 Glimmer Stone · 300 PXP · 150 CXP |

Guardian Egg tables: [EGG_SYSTEM §5.1](EGG_SYSTEM.md#51-tier-probabilities).

```mermaid
sequenceDiagram
  participant P as Players
  participant A as Altar
  participant B as Colossus
  P->>A: Summon (Q-009 complete)
  A-->>P: 30 s server-wide countdown
  A->>B: Spawn, HP scaled to player count
  loop Phase 1
    P->>B: Cleanse 4 Root Pillars
  end
  loop Phase 2
    P->>B: Clear spores, reveal weak point
  end
  loop Phase 3
    P->>B: Hold core open, deal ×2 damage
  end
  B-->>P: Calms & sleeps; qualifying players get equal rewards
```

## 9. Server-wide Egg Storms [P]

- Every **35 min ± 5 min** per server; announced **60 s** ahead with the target zone (Meadows, Brook, Quarry or Cliffs).
- Duration **3 min**. During the storm: personal egg spawn rate ×4 in the zone, eggs fall from the sky with a visual effect, no inventory cap blocking (overflow eggs held in a temporary "Storm Basket" for 10 min).
- **Shared goal:** the server collectively collects `20 + 5 × players present in the zone` storm eggs (max 80; e.g., 60 with 8 players).
- Goal reward for qualifying participants (≥ 3 storm eggs): 1 Burrow Egg + 100 Coins + 150 PXP.
- Not tied to real-world time; a player who misses one will see another soon (no FOMO).

## 10. Future seasonal events (not MVP) [P]

- Seasonal re-themes of Green Valley (e.g., Harvest Festival, Winter Lights, Spring Bloom).
- Seasonal **cosmetic** skins and decorations earned via event quests; **return each year** so nothing is lost forever.
- Seasonal egg *shells* are cosmetic variants of existing egg types — no seasonal-exclusive species with power advantages.
- Event currencies, if used, expire into Coins at a fixed rate (never wasted) and are never purchasable.

## 11. Cross-references

[GREEN_VALLEY](GREEN_VALLEY.md) · [EGG_SYSTEM](EGG_SYSTEM.md) · [PLAYER_PROGRESSION](PLAYER_PROGRESSION.md) · [GAME_ECONOMY](GAME_ECONOMY.md) · [MULTIPLAYER_DESIGN](MULTIPLAYER_DESIGN.md) · [LIVE_OPERATIONS](../04-business/LIVE_OPERATIONS.md)

## 12. Assumptions

- A-QST-1: Boss HP and timing assume a typical party of Juvenile creatures at levels 12–20 (Power ≈ 18–30).
- A-QST-2: Egg Storm frequency doesn't overload the hatch/inventory loop (Storm Basket mitigates).

## 13. Open questions

- OQ-011: On-demand summon (current) vs. scheduled boss spawns.
- OQ-023: Daily reset time zone (UTC vs. server-local).
