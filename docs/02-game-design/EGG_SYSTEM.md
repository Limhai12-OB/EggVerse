# EggVerse — Egg System

| Field | Value |
|---|---|
| Document ID | EV-GD-002 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

> **Source of truth** for: egg types, egg pools, rarity probabilities, Hatch Luck (pity), duplicate conversion, hatching flow.

## 1. Purpose

Specify how eggs are discovered, collected, stored and hatched, how creature outcomes are determined, and how fairness is guaranteed.

## 2. Scope

Egg discovery, spawning, hidden/quest/boss eggs, inventory, hatching requirements and animation, outcomes, duplicates, collection tracking, rarity model. Creature definitions: [CREATURE_CATALOG](CREATURE_CATALOG.md). Spawn locations: [GREEN_VALLEY](GREEN_VALLEY.md).

## 3. Core rules

- **EGG-R-001 [C]:** Eggs are earned through play only. **No egg — randomized or otherwise — can be bought with Robux.**
- **EGG-R-002 [C]:** Seven long-term rarity tiers exist: Common, Uncommon, Rare, Epic, Legendary, Mythical, Secret.
- **EGG-R-003 [P]:** The MVP uses five tiers: **Common, Uncommon, Rare, Epic, Legendary.** Mythical and Secret are reserved for future worlds (D-004).
- **EGG-R-004 [P]:** Odds for every egg type are visible on the egg's inspect panel and in the Hatchery before hatching (even though eggs are free) — transparency builds trust.
- **EGG-R-005 [P]:** All outcomes are rolled **on the server at hatch time** (not at pickup), so outcomes cannot be predicted or manipulated client-side.

## 4. Egg types (MVP: 5) [C — count] / [P — definitions]

| Egg ID | Name | Source | Visual | Species pool (by rarity) |
|---|---|---|---|---|
| EGG-MEADOW | Meadow Egg | World spawns: Blossom Meadows, Sprout Path, Windy Cliffs, Whisperwood Hollow (lower rate); quest rewards | Cream shell, green leaf speckles | C: Sproutling, Breezle · U: Glowcap, Mossback · R: Gliderwing · E: Lumiwisp |
| EGG-BROOK | Brook Egg | World spawns: Babbling Brook, Mirror Lake shore; quest rewards | Pale blue, wave bands | C: Puddlet, Breezle · U: Frostling, Zappip · R: Rivertail · E: Voltstag |
| EGG-BURROW | Burrow Egg | World spawns: Pebble Quarry, Ancient Ruins; quest & Egg Storm rewards | Sandy brown, cracked-stone pattern | C: Pebblit, Emberpup · U: Mossback, Zappip · R: Cindermole · E: Voltstag |
| EGG-GLIMMER | Glimmer Egg | Hidden Glimmer Nests (12); Q-006 | Iridescent, softly glowing | U: all 4 · R: all 3 · E: both · L: Verdantis |
| EGG-GUARDIAN | Guardian Egg | Thornroot Colossus (daily first clear; first-ever clear) | Bark-and-gold, heartbeat pulse | R: all 3 · E: both · L: Verdantis |

The **starter egg** in Q-001 is a Meadow/Brook/Burrow egg shell with a **fixed outcome** chosen by the player (Sproutling, Puddlet or Emberpup); it is not a sixth egg type.

## 5. Rarity probability model (free eggs) [P — provisional until playtest]

Step 1 rolls the rarity tier; step 2 picks a species within that tier from the egg's pool (§5.2).

### 5.1 Tier probabilities

| Egg | Common | Uncommon | Rare | Epic | Legendary |
|---|---|---|---|---|---|
| Meadow | 60% | 30% | 9% | 1% | 0% |
| Brook | 60% | 30% | 9% | 1% | 0% |
| Burrow | 55% | 32% | 11% | 2% | 0% |
| Glimmer | — | 45% | 40% | 13% | 2% |
| Guardian (daily) | — | — | 60% | 32% | 8% |
| Guardian (first-ever clear) | — | — | — | 90% | 10% |

### 5.2 Species selection within a tier — "New Species Bias"

Within the rolled tier, each eligible species has weight **1**, and species **not yet registered** in the player's index have weight **2** (provisional). This shortens collection completion without changing tier odds (displayed odds stay accurate per tier; per-species display shows "boosted — not yet discovered").

### 5.3 Expected hatches (Meadow Egg, before pity) [P]

| Outcome | Expected hatches |
|---|---|
| Any Uncommon+ | ~2.5 |
| Any Rare+ | ~10 (pity caps at 10) |
| Any Epic | ~100 (pity caps at 50) |

## 6. Hatch Luck (pity) [P]

Hatch Luck is a **visible meter** in the Hatchery, counting standard eggs (Meadow/Brook/Burrow) only.

| Guarantee | Rule |
|---|---|
| Rare+ guarantee | If 9 consecutive standard hatches produced no Rare+, the 10th is Rare+ (rolled on Rare/Epic ratio of that egg) |
| Epic guarantee | If 49 consecutive standard hatches produced no Epic+, the 50th is Epic |

Counters reset only when the guaranteed tier (or better) is obtained. Counters persist across sessions. Glimmer and Guardian eggs do not advance or reset the counters.

## 7. Discovery & spawning [P]

### 7.1 Ownership model — Hybrid (see D-001, [MULTIPLAYER_DESIGN §5](MULTIPLAYER_DESIGN.md#5-egg-ownership-model))

- **Standard world eggs** are **personal instances**: each player sees and collects their own eggs at shared spawn points. No stealing, no camping.
- **Egg Storm eggs** are personal instances spawned during a shared server event, contributing to a shared server goal.
- **Glimmer Nest** eggs are personal (per player per nest).
- **Boss eggs** are granted individually to each qualifying participant.

### 7.2 Standard spawn rules

| Parameter | Value [P] |
|---|---|
| Spawn points per zone | 12–20 (authored) |
| Max active personal eggs per zone | 4 |
| Respawn delay per spawn point (per player) | 90 s after collection |
| Minimum distance between active eggs | 30 studs |
| Target collection rate (active exploring) | 25–35 standard eggs/hour |
| Egg pickup | 0.75 s hold within 8 studs; server-verified distance |

Spawn locations favor paths, landmarks and *slightly* off-path spots (behind rocks, under trees) to reward looking around.

### 7.3 Hidden eggs — Glimmer Nests

- 12 Glimmer Nests are hidden across Green Valley, each requiring a creature ability or traversal to reach ([GREEN_VALLEY §7](GREEN_VALLEY.md#7-hidden-areas--glimmer-nests-p)).
- **First discovery** of each nest: 1 Glimmer Egg + 1 Glimmer Stone + 200 player XP (one-time).
- **Repeat visits:** a nest refreshes 20 h after the player last looted it; each player can obtain **at most 3 Glimmer Eggs per day** from refreshed nests (further refreshed nests grant 25 Coins + 1 Essence instead).
- Nests emit a soft chime within 25 studs (with a visual "sound ring" for accessibility).

### 7.4 Quest and boss eggs

Quest reward eggs are specified in [QUEST_AND_EVENT_SYSTEM](QUEST_AND_EVENT_SYSTEM.md). Boss eggs follow §5.1 Guardian rows.

## 8. Inventory & hatching

### 8.1 Egg inventory [P]

- Capacity: **50 eggs** (MVP). Eggs are stored as a **count per egg type** (ADR-0005); per-egg instances will be introduced only if eggs gain per-egg properties (e.g., seasonal shells), via a schema migration.
- When full: world eggs display a "Bag full" indicator and remain in the world (not lost). The HUD shows a prompt guiding to the Hatchery.
- Eggs cannot be deleted accidentally: no "discard" in MVP.

### 8.2 Hatching requirements [P]

| Requirement | Value |
|---|---|
| Location | Hatchery (Sunrise Village). A portable "Field Nest" is a post-MVP idea (OQ-017). |
| Cost | **None** — hatching is free (D-012) |
| Timers | **None** — no incubation waiting (D-012) |
| Batch hatch | Up to 5 eggs at once (unlocked after Q-003) |
| Creature inventory | Must have ≥1 free slot per egg, or enable *Auto-convert duplicates* |

### 8.3 Hatching animation [P]

| Beat | Duration | Content |
|---|---|---|
| Wobble | 1.0 s | Egg rocks on the pedestal, ambient sparkle |
| Crack | 1.5 s | Cracks glow in a **neutral** color (no rarity hint) |
| Burst & reveal | 1.5 s | Shell bursts; light color, sound sting and confetti scale with the **actual** rarity |
| Card | until dismissed | Creature card: name, rarity (color + shape icon), element, ability, "NEW!" stamp if new |

- **EGG-R-006 [P]:** No fake-outs: animations must never imply a higher rarity than the actual result.
- **EGG-R-007 [P]:** After a player has seen the full animation for a given rarity once, "Skip" appears after 0.5 s. Batch hatches show a short (2 s) combined reveal followed by a grid of cards.
- Reduced-motion setting: cross-fade reveal, no screen shake, no flashing.
- A custom hatch animation cosmetic (CSM-020) replaces only the burst VFX, never the timing or information.

## 9. Guaranteed progression & deterministic routes [P]

Every MVP species is obtainable without relying on luck alone:

| Species tier | Deterministic route |
|---|---|
| Starter (1 of 3 commons) | Chosen in Q-001 |
| Common / Uncommon | Pools + New Species Bias; Rare+ pity also implies frequent Commons/Uncommons |
| Rare | Hatch Luck Rare+ guarantee every ≤10 standard hatches; Glimmer/Guardian eggs |
| Epic | Hatch Luck Epic guarantee every ≤50 standard hatches; first-ever Colossus clear guarantees Epic+ |
| Legendary (Verdantis) | **Collection milestone:** registering all 14 non-legendary Green Valley species grants a Verdantis egg (fixed outcome) |

## 10. Duplicate handling [P]

When a hatched species is already owned the player chooses (or a saved preference applies):

1. **Keep** — stored as a separate instance (useful to evolve a second copy or try different cosmetics).
2. **Convert** — released into resources:

| Rarity | Evolution Essence | Coins | Bond XP to best-level owned copy |
|---|---|---|---|
| Common | 2 | 20 | 150 |
| Uncommon | 4 | 40 | 300 |
| Rare | 8 | 80 | 600 |
| Epic | 15 | 150 | 1,200 |
| Legendary | 30 | 300 | 2,500 |

- Settings: *Auto-convert duplicates of rarity ≤ [Common / Uncommon / Rare / Off]* (default Off; recommend prompt after 3rd duplicate).
- Favorited/locked creatures can never be converted.
- Converting from the creature inventory (not only at hatch) uses the same table.

## 11. Collection tracking [P]

- Collection Index shows each species: silhouette (undiscovered) or art (discovered), rarity, element, **which egg types can contain it**, stages seen, and first-hatch date.
- Registration triggers: hatch or deterministic grant. Index state is permanent even if all copies are converted.
- Milestones (rewards in [PLAYER_PROGRESSION §5](PLAYER_PROGRESSION.md#5-collection-milestones)): 3, 6, 9, 12, 14 (Verdantis), 15 species.

## 12. Egg lifecycle

```mermaid
stateDiagram-v2
  [*] --> Spawned: server spawn token (per player)
  Spawned --> Collected: hold-interact, server validates distance
  Collected --> InInventory
  InInventory --> Hatching: player at Hatchery
  Hatching --> Rolled: server rolls tier, applies pity, picks species
  Rolled --> NewSpecies: not in index
  Rolled --> Duplicate: already owned
  NewSpecies --> CreatureInventory
  Duplicate --> CreatureInventory: Keep
  Duplicate --> Resources: Convert
```

## 13. Balancing considerations [P]

- Collection pace target: a typical player registers ~6–7 species in the first 30 min, ~10–11 by end of day 1, 13–15 within the first week ([PLAYER_PROGRESSION](PLAYER_PROGRESSION.md)).
- If playtests show Epic acquisition below 1 per ~4 hours of play, reduce the Epic pity from 50 to 40 before adjusting base odds.
- Duplicate conversion is a primary Essence source; changes to egg rates must be re-checked against Essence needs in [EVOLUTION_SYSTEM](EVOLUTION_SYSTEM.md).

## 14. Cross-references

[CREATURE_CATALOG](CREATURE_CATALOG.md) · [GAME_ECONOMY](GAME_ECONOMY.md) · [GREEN_VALLEY](GREEN_VALLEY.md) · [MULTIPLAYER_DESIGN](MULTIPLAYER_DESIGN.md) · [QUEST_AND_EVENT_SYSTEM](QUEST_AND_EVENT_SYSTEM.md) · [UI_UX_REQUIREMENTS](../03-experience/UI_UX_REQUIREMENTS.md)

## 15. Assumptions

- A-EGG-1: Server-side rolling with a secure RNG is feasible (technical phase to confirm).
- A-EGG-2: Players accept a fixed hatch location in MVP.

## 16. Open questions

- OQ-017: Portable "Field Nest" hatching post-MVP?
- OQ-006: Should conversion be reversible for a short time (undo window)?
