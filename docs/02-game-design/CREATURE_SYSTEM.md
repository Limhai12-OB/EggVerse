# EggVerse — Creature System

| Field | Value |
|---|---|
| Document ID | EV-GD-003 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

> **Source of truth** for: creature data model, elements and their exploration verbs, attributes and stat formulas, creature levels and XP curve, equip slots, inventory rules. Per-species data lives in [CREATURE_CATALOG](CREATURE_CATALOG.md); evolution rules in [EVOLUTION_SYSTEM](EVOLUTION_SYSTEM.md).

## 1. Purpose

Define a scalable creature model in which every creature is both a collectible and a functional exploration tool.

## 2. Scope

Species vs. instances, naming, rarity, elements, attributes, XP/levels, abilities (active/passive), equipping, inventory, ownership, collection index.

## 3. Species vs. instance [P]

| Concept | Definition | Example key fields |
|---|---|---|
| **Species** (static data) | Design-time definition shared by all copies | `speciesId`, name, element, rarity, base attributes, active ability, passive ability, stage visuals, egg sources |
| **Creature instance** (player data) | A specific creature owned by a player | `instanceId` (unique), `speciesId`, `nickname`, `level`, `xp`, `stage`, `abilityUses`, `equippedCosmetics`, `isFavorite`, `obtainedAt`, `obtainedSource` |

- **CRS-R-001 [P]:** Species IDs use the format `CRT-###` and are never reused or renumbered. Instance IDs are globally unique and never reused.
- **CRS-R-002 [P]:** Species data is data-driven (a catalog table), so new species require no code changes beyond new ability behaviors.

## 4. Names [P]

- Each species has an original name (catalog). Players may give each instance a **nickname** (3–20 characters).
- **CRS-R-003 [C-platform]:** Nicknames must be passed through Roblox text filtering before storage/display; others see the filtered version appropriate to their account. Renaming is free and unlimited.

## 5. Rarity

Tiers, colors and shapes are shared with eggs ([EGG_SYSTEM §3](EGG_SYSTEM.md#3-core-rules)). Rarity affects **base attribute budget** and acquisition difficulty — not whether a creature is useful. Every rarity has exploration utility.

| Rarity | Attribute budget (P+A+S) [P] |
|---|---|
| Common | 30 |
| Uncommon | 36 |
| Rare | 42 |
| Epic | 48 |
| Legendary | 56 |
| Mythical (future) | 64 |
| Secret (future) | 64 (unique mechanics) |

## 6. Elements [C — list] / [P — verbs]

Each element has a set of **world verbs** — interactions it can perform on environment objects. Level designers place obstacles using these verbs.

| Element | World verbs (exploration utility) | MVP species | Primary world |
|---|---|---|---|
| Fire | Burn Brambles, light Lanterns, melt Hardened Clay & Amber Seals | Emberpup, Cindermole | Volcano Kingdom |
| Water | Revive Wilted Blooms, extinguish flames, fill Basins, dive underwater | Puddlet, Rivertail | Green Valley / all |
| Ice | Freeze water into platforms/bridges, freeze waterfalls | Frostling | Frozen Realm |
| Earth | Heave boulders, dig Dig Spots, tunnel Soft Earth, turn Cranks | Pebblit, Mossback | Green Valley |
| Nature | Grow vine ladders on Sprout Soil, untangle Brambles, glow spores, grow bridges | Sproutling, Glowcap, Verdantis | Green Valley |
| Electric | Power Ancient Conduits, break Storm Crystals | Zappip, Voltstag | Sky Kingdom / ruins |
| Air | Gust (fog, leaf piles, windmills, light crates), updraft & glide | Breezle, Gliderwing | Sky Kingdom |
| Light | Reveal Spirit Platforms & glyph doors, illuminate darkness | Lumiwisp | Cosmic Universe |
| Shadow | *(future)* Phase through Shadow Veils, see in shadow realms | — | Post-MVP |
| Cosmic | *(future)* Activate warp gates, low-gravity jumps | — | Cosmic Universe |

Element verbs are the *menu* available to an element; each species implements a subset (listed in the catalog).

**CRS-R-004 [P] — Two-Solution Rule:** Any obstacle on the **main quest path** must be solvable by at least two elements (or one element plus a non-creature alternative). Single-element obstacles are allowed only for optional content (secrets, nests, cosmetics). See D-006.

**CRS-R-005 [P]:** MVP has **no elemental damage type chart**. Elements matter through world verbs and boss objectives (OQ-016).

## 7. Attributes [P]

| Attribute | Effect |
|---|---|
| **Power (P)** | Boss damage. Tackle damage = P; ability hit on a boss weak point/objective = 3 × P |
| **Agility (A)** | Ability cooldown: `Cooldown = BaseCooldown × 100 / (100 + A)` |
| **Spirit (S)** | Ability duration and radius: `Duration = BaseDuration × (1 + S / 100)`; radius scales identically where applicable |

**Stat formula:**
`Stat(level, stage) = round(BaseStat × (1 + 0.05 × (level − 1)) × StageMultiplier)`

| Stage | Stage multiplier | Level cap |
|---|---|---|
| Baby | 1.00 | 10 |
| Juvenile | 1.20 | 25 |
| Adult | 1.45 | 40 |
| Awakened (future) | 1.75 | 55 |
| Celestial (future) | 2.10 | 70 |

Example — Emberpup (base P 12): Baby L1 = 12 · Juvenile L25 = round(12 × 2.2 × 1.2) = 32 · Adult L40 = round(12 × 2.95 × 1.45) = 51.

## 8. Experience and levels [P]

- Level does **not** reset on evolution. A creature at its stage cap stores no further XP (overflow is lost; UI warns "Ready to evolve!" so it is never silently wasted beyond 1 level).
- **XP to next level** = `round_to_10(20 × L^1.5)`

| Range | XP required (cumulative for range) |
|---|---|
| L1 → L10 (Baby cap) | 2,210 |
| L10 → L25 (Juvenile cap) | 21,540 |
| L25 → L40 (Adult cap) | 54,670 |

Selected per-level values: L1→2: 20 · L5→6: 220 · L9→10: 540 · L15→16: 1,160 · L24→25: 2,350 · L30→31: 3,290 · L39→40: 4,870.

### 8.1 Creature XP sources

| Source | XP | Recipients |
|---|---|---|
| Ability used on a valid target | 30 to user, 10 to other equipped | Equipped |
| Egg collected | 10 | All equipped |
| Puzzle solved (first time / repeat) | 75 / 20 | All equipped |
| Quest completion | Per quest ([QUEST_AND_EVENT_SYSTEM](QUEST_AND_EVENT_SYSTEM.md)) | All equipped |
| Colossus clear (daily first / repeat) | 300 / 150 | All equipped |
| Valley Berry (fed) | 50 per berry | Fed creature |
| Duplicate conversion (Bond XP) | [EGG_SYSTEM §10](EGG_SYSTEM.md#10-duplicate-handling-p) | Best-level copy of species |

Target pace: ~90–120 XP/min per equipped creature during active play, excluding berries. Ability uses only grant XP on **valid targets** with a per-target cooldown (60 s) to prevent spam farming.

## 9. Abilities

### 9.1 Active abilities [P]

- Each species has **one active ability** with three ranks. Rank = stage (Baby R1, Juvenile R2, Adult R3).
- Active abilities target **world objects** (and boss objectives). Abilities have no effect on other players.
- Fields: name, element verb(s), base cooldown, base duration (if any), range, rank 2/3 improvements.
- **Reinforced obstacles** (e.g., Thick Brambles, Giant Boulders) require Rank 2+; they appear only in optional content in MVP — progression gating by stage, never by Robux.

### 9.2 Passive abilities [P]

- Each species has **one passive**, unlocked at **Adult**, active while equipped.
- Identical passives do not stack. Passives are mostly utility; economic passives are capped (≤ +10% on a single resource type).

### 9.3 Universal action — Tackle (boss only) [P]

Inside a boss arena each equipped creature can Tackle the boss: 1.5 s cooldown, damage = Power. Guarantees every creature can contribute.

## 10. Equipped creatures [P]

- **3 equip slots** (D-011): slot 1 at start, slot 2 at player level 2, slot 3 at player level 6 ([PLAYER_PROGRESSION](PLAYER_PROGRESSION.md)).
- Equipped creatures follow the player (visible to others), gain XP, and populate the ability hotbar (one button per creature).
- Switching equipped creatures is free and allowed anywhere except during an active boss phase (allowed between phases and at the arena edge).

## 11. Creature inventory & ownership [P]

| Rule | Value |
|---|---|
| Capacity | 100 creatures (MVP) |
| Ownership | Bound to the player account; **non-tradeable** in MVP (trading is a future feature) |
| Favorite/lock | Locked creatures cannot be converted or have cosmetics removed accidentally |
| Convert (release) | Uses duplicate table; confirmation dialog; last copy of a species shows an extra warning (index entry is kept) |
| Sort/filter | By rarity, element, level, stage, species, recently obtained, favorites |

## 12. Collection index [P]

Defined in [EGG_SYSTEM §11](EGG_SYSTEM.md#11-collection-tracking-p). Additionally the index records per species: highest stage reached, total hatched, and ability-use mastery (25 / 100 / 500 uses → bronze/silver/gold badge, cosmetic only).

## 13. Data relationships

```mermaid
erDiagram
  PLAYER ||--o{ CREATURE_INSTANCE : owns
  SPECIES ||--o{ CREATURE_INSTANCE : "is template of"
  SPECIES }o--|| ELEMENT : has
  SPECIES ||--|| ACTIVE_ABILITY : has
  SPECIES ||--|| PASSIVE_ABILITY : has
  CREATURE_INSTANCE ||--o{ EQUIPPED_COSMETIC : wears
  PLAYER ||--o{ INDEX_ENTRY : registers
  SPECIES ||--o{ INDEX_ENTRY : "recorded in"
```

## 14. Cross-references

[CREATURE_CATALOG](CREATURE_CATALOG.md) · [EVOLUTION_SYSTEM](EVOLUTION_SYSTEM.md) · [EGG_SYSTEM](EGG_SYSTEM.md) · [GREEN_VALLEY](GREEN_VALLEY.md) · [COSMETIC_SYSTEM](COSMETIC_SYSTEM.md) · [QUEST_AND_EVENT_SYSTEM §8](QUEST_AND_EVENT_SYSTEM.md#8-cooperative-boss--thornroot-colossus)

## 15. Assumptions

- A-CRS-1: 12 players × 3 followers (36 creatures) can render on mobile with LOD and visibility settings ([MULTIPLAYER_DESIGN §4](MULTIPLAYER_DESIGN.md#4-player--creature-visibility-p)).
- A-CRS-2: Ability behaviors can be implemented as a small set of reusable "verb" components shared across species.

## 16. Open questions

- OQ-005 (wild encounters), OQ-016 (elemental damage chart post-MVP).
