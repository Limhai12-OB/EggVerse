# EggVerse — Core Gameplay

| Field | Value |
|---|---|
| Document ID | EV-GD-001 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Define the gameplay loops of EggVerse — what players do, in what order, and why it is enjoyable — and the core interaction model shared by all systems.

## 2. Scope

All gameplay loops (core, first-session, short-term, long-term, multiplayer, collection, customization, endgame) and the universal interaction verbs. Numbers referenced here are owned by other documents (linked).

## 3. Core interaction model [P]

| Verb | Input (KB/M · Touch · Gamepad) | Description |
|---|---|---|
| Move / jump | WASD+Space · thumbstick+jump button · L-stick+A | Standard Roblox character controls |
| Interact | E · contextual button · X | Pick up egg, talk, open station. Egg pickup is a 0.75 s hold, not repeated clicking |
| Use creature ability | 1/2/3 · ability hotbar buttons · LB/RB select + RT use | Triggers the selected equipped creature's active ability on a highlighted target |
| Open menus | Tab (menu hub) + hotkeys per UX-R-004 · HUD buttons · Start/Select | Inventory, index, quests, settings |

**CG-R-001 [P]:** Interactable objects that respond to an equipped creature's ability show a **context highlight** (element icon + outline) when the player is within 12 studs. Objects that need an element the player has *not* equipped show a dimmed element icon so the player learns what is needed.

**CG-R-002 [C]:** Creatures have functional abilities that directly influence exploration (see [CREATURE_SYSTEM](CREATURE_SYSTEM.md)).

**CG-R-003 [P] — No idle rewards:** No currency, XP, or eggs are granted for time spent without player input. Equipped creatures gain XP only from player-driven activities.

## 4. Core gameplay loop [C]

```mermaid
flowchart LR
  A[Explore] --> B[Discover eggs]
  B --> C[Collect eggs]
  C --> D[Hatch creatures]
  D --> E[Train creatures]
  E --> F[Evolve creatures]
  F --> G[Unlock abilities / ranks]
  G --> H[Discover new areas]
  H --> A
```

| Step | What the player does | Why it is enjoyable | Owner doc |
|---|---|---|---|
| Explore | Roam zones, read context highlights, follow curiosity | Spatial discovery; world visibly hints at secrets | [GREEN_VALLEY](GREEN_VALLEY.md) |
| Discover eggs | Spot egg glow / sound cues, find hidden nests | "I found it" moments | [EGG_SYSTEM](EGG_SYSTEM.md) |
| Collect eggs | Hold-to-collect; eggs go to egg inventory | Low friction, tactile | [EGG_SYSTEM](EGG_SYSTEM.md) |
| Hatch | Hatch at Hatchery with a celebratory reveal | Surprise + transparent odds | [EGG_SYSTEM](EGG_SYSTEM.md) |
| Train | Equip creatures; they gain XP from activities and Valley Berries | Visible growth of favorites | [CREATURE_SYSTEM](CREATURE_SYSTEM.md) |
| Evolve | Reach stage cap + materials at the Evolution Shrine | Big visual + mechanical upgrade | [EVOLUTION_SYSTEM](EVOLUTION_SYSTEM.md) |
| Unlock abilities | Ability ranks 2/3 and Adult passives | New solutions; previously impossible "Reinforced" obstacles open | [EVOLUTION_SYSTEM](EVOLUTION_SYSTEM.md) |
| Discover new areas | Use abilities to open gated zones and secrets | Metroidvania-style payoff | [GREEN_VALLEY](GREEN_VALLEY.md) |

## 5. Supporting loops

### 5.1 First-session loop (0–30 min) [P]

```mermaid
flowchart TD
  S[Spawn in Sunrise Village] --> T[Meet Elder Bram]
  T --> P[Choose 1 of 3 starter eggs]
  P --> H[Hatch starter at Hatchery]
  H --> U[Use starter ability on the Bramble Knot]
  U --> M[Enter Blossom Meadows, collect first eggs]
  M --> H2[Hatch, equip 2nd creature]
  H2 --> B[Reach the Brook]
  B --> E[First evolution to Juvenile]
```

Enjoyment drivers: a meaningful choice in the first minute, a creature that *does* something within 3 minutes, a new creature every few minutes, and a visible transformation before the session ends. Detailed timing: [PLAYER_PROGRESSION §6](PLAYER_PROGRESSION.md#6-progression-timeline).

### 5.2 Short-term loop (5–15 min, repeated every session) [P]

Pick a quest or curiosity → travel to a zone → collect eggs, Sparkle Caches and berries → solve 1–3 ability puzzles → return to the village to hatch/evolve/equip → choose the next goal.
*Enjoyable because:* each lap ends with hatching (surprise) and at least one tangible upgrade.

### 5.3 Long-term loop (days–weeks) [P]

Complete the Green Valley index (15 species) → evolve favorites to Adult → unlock Adult passives and Rank 3 abilities → clear all hidden nests and Ranger Trials → farm the Colossus with friends → unlock achievement cosmetics and titles → (post-MVP) unlock World 2.
*Enjoyable because:* goals are visible and deterministic; luck accelerates but never gates.

### 5.4 Multiplayer loop [P]

Explore alongside others → server announces an Egg Storm or Colossus awakening → players converge → cooperative objective (shared server goal / boss) → equal rewards for all active participants → players inspect and admire each other's creatures. Details: [MULTIPLAYER_DESIGN](MULTIPLAYER_DESIGN.md).

### 5.5 Collection completion loop [P]

Index shows silhouettes + the egg types that can contain each species → player targets an egg type → hatches → new species registers (bonus XP, "NEW!" moment) → collection milestones grant rewards → at 14/14 non-legendary species, Verdantis is granted deterministically. Details: [EGG_SYSTEM §9](EGG_SYSTEM.md#9-guaranteed-progression--deterministic-routes-p).

### 5.6 Creature customization loop [P]

Earn cosmetics (achievements, coins, quests) → open Style Studio → preview on any creature → equip → creature is visible to the whole server → inspect/compliments → new goals for further cosmetics. Power never changes. Details: [COSMETIC_SYSTEM](COSMETIC_SYSTEM.md).

### 5.7 Endgame loop (MVP) [P]

After Q-010: repeat the Colossus for Glimmer Stones and Guardian Eggs (daily first-clear bonus) → push creatures to Adult/Level 40 → hunt achievement cosmetics (Golden, Crystal, Galaxy) → complete Ranger Trials gold times → help newer players in boss fights. Post-MVP the endgame expands into new worlds and Awakened/Celestial stages ([FEATURE_ROADMAP](../01-product/FEATURE_ROADMAP.md)).

## 6. Non-manipulative engagement principles [P]

| We do | We do not |
|---|---|
| Show clear goals and real odds | Hide odds or fake "near-miss" hatch animations |
| Let daily bonuses accumulate gently (first daily boss clear) | Streak punishments, "you'll lose your progress" messages |
| End sessions at natural stopping points (quest completion summary) | Infinite chained popups designed to prevent quitting |
| Make limited-time events cosmetic-only and returning | Permanent power exclusive to a time window |
| Let luck speed things up | Let luck be the only path |

**CG-R-004 [P]:** Any engagement feature must pass the checklist above in design review; violations are logged in the [DECISION_LOG](../05-management/DECISION_LOG.md).

## 7. Cross-references

[EGG_SYSTEM](EGG_SYSTEM.md) · [CREATURE_SYSTEM](CREATURE_SYSTEM.md) · [EVOLUTION_SYSTEM](EVOLUTION_SYSTEM.md) · [GREEN_VALLEY](GREEN_VALLEY.md) · [PLAYER_PROGRESSION](PLAYER_PROGRESSION.md) · [MULTIPLAYER_DESIGN](MULTIPLAYER_DESIGN.md) · [PLAYER_JOURNEY](../03-experience/PLAYER_JOURNEY.md)

## 8. Assumptions

- A-CG-1: Roblox's default character controller is sufficient; no custom movement physics except glide (Gliderwing) and swim (Rivertail dive).
- A-CG-2: Context highlighting can be performed client-side without notable mobile performance cost.

## 9. Open questions

- OQ-005: Should wild creature encounters/combat exist outside the boss? (MVP recommendation: no.)
