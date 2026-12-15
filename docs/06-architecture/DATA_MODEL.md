# EggVerse — Data Model

| Field | Value |
|---|---|
| Document ID | EV-ARC-004 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Define the persisted player-data schema (version 1), creature instance and egg inventory schemas, validation rules, defaults, limits and migration policy.

## 2. Scope

Persistent per-player data only. Content definitions (species, eggs, puzzles…) are code/config, not data. Source of truth in code: `src/server/Persistence/ProfileSchema.luau` (types, defaults, limits, `validate`).

## 3. Storage envelope (DataStore value)

```text
{
  schemaVersion: number,          -- version of `data`
  data: ProfileV1,                -- the player profile
  session: {                      -- nil when released
    jobId: string, placeId: number,
    lockedAt: number, heartbeatAt: number
  }?,
  meta: { createdAt, updatedAt, saveCount, lastSavedBy }
}
```

Key: `player_<UserId>` in DataStore `PlayerProfiles` with environment scope (`studio` / `dev` / `prod`) — see [DATA_PERSISTENCE](DATA_PERSISTENCE.md). `UserId` is also passed in the `userIds` argument of `UpdateAsync` so the key is associated with the user for Roblox data-deletion (Right to Erasure) handling.

## 4. Profile schema v1

| Field | Type | Default | Validation / limit | Phase 1 source |
|---|---|---|---|---|
| `userId` | integer | player.UserId | must equal the key's user | — |
| `createdAt`, `lastLoginAt` | unix seconds | now | ≥ 0 | — |
| `playTimeSeconds` | integer | 0 | ≥ 0 | stats |
| `player.level` / `.xp` | integer | 1 / 0 | 1–30 / ≥ 0 | PLAYER_PROGRESSION |
| `wallet.coins` | integer | 0 | 0 … 10,000,000 | GAME_ECONOMY |
| `materials.essence` | integer | 0 | 0 … 9,999 | GAME_ECONOMY |
| `materials.glimmerStones` | integer | 0 | 0 … 999 | GAME_ECONOMY |
| `materials.berries` | integer | 0 | 0 … 999 | GAME_ECONOMY |
| `eggs` | map `EGG-*` → count | `{}` | each count ≥ 0; total ≤ **50** | EGG_SYSTEM §8 |
| `creatures` | map instanceId → CreatureInstance | `{}` (starter granted by tutorial) | ≤ **100** entries | CREATURE_SYSTEM |
| `equipped` | ordered list of instanceIds | `{}` | ≤ **3**, unique, each must exist in `creatures` | D-011 |
| `cosmetics.owned` | set `CSM-*` | `{}` | known ids | COSMETIC_SYSTEM |
| `cosmetics.hatchEffect` | `CSM-*`? | nil | must be owned | COSMETIC_SYSTEM |
| `index` | map `CRT-*` → {firstObtainedAt, hatchedCount, highestStage} | `{}` | known species | Creature Index |
| `quests` | map `Q-*` → {status, progress, completedAt?} | `{}` | known quests | QUEST_AND_EVENT_SYSTEM |
| `achievements` | map `ACH-*` → unlockedAt | `{}` | — | PLAYER_PROGRESSION |
| `stats` | map name → counter | `{}` | monotonic, ≥ 0 | analytics/achievements |
| `titles` | {owned set, selected?} | `{Newcomer}` | selected must be owned | PLAYER_PROGRESSION |
| `worlds.unlocked` | set worldId | `{GreenValley}` | — | future worlds |
| `puzzles` | map `P-*` → {solvedAt, lastRewardAt} | `{}` | — | D-008 |
| `nests` | map nestId → {discoveredAt, lastLootedAt} | `{}` | — | GREEN_VALLEY |
| `hatchLuck` | {sinceRarePlus, sinceEpic} | 0 / 0 | ≥ 0 | D-005 |
| `daily` | {dayKey, glimmerEggsFromNests, bossFirstClearAt?} | `""`, 0 | reset when `dayKey` ≠ today (UTC) | GAME_ECONOMY |
| `settings` | see §6 | §6 | enum/range checked | UI_UX_REQUIREMENTS |

**Size budget:** encoded profile ≤ **200,000 bytes** (EggVerse budget; the DataStore per-key limit is larger — 4 MB at the time of writing — and is double-checked in `DataValidation`). A full MVP profile (100 creatures with nicknames and cosmetics) is estimated at < 40 KB.

## 5. Creature instance schema

| Field | Type | Rules |
|---|---|---|
| `id` | string GUID | server-generated (`HttpService:GenerateGUID(false)`), unique, never reused, equals map key |
| `speciesId` | `CRT-###` | must exist in content |
| `level` | integer | 1–30 |
| `xp` | integer | progress inside current level, ≥ 0 |
| `stage` | integer | 1 Baby · 2 Juvenile · 3 Adult |
| `abilityUses` | integer | valid ability uses (mastery), ≥ 0 |
| `nickname` | string? | ≤ 60 bytes UTF-8 (≈ 20 chars); **stored already filtered** for broadcast (`TextService:FilterStringAsync` → `GetNonChatStringForBroadcastAsync`) |
| `cosmetics` | {skin?, aura?, trail?, head?, back?} | each must be owned and slot-compatible |
| `favorite` | boolean | favorited creatures cannot be converted |
| `obtainedAt` | unix seconds | — |
| `source` | string | `Starter`, `Hatch:EGG-…`, `CollectionReward`, `Event:…` |

Derived values (attributes power/agility/spirit, ability cooldown/range) are **computed** from species + level + stage, never stored.

## 6. Settings schema

| Field | Type | Default | Allowed |
|---|---|---|---|
| `textScale` | number | 1.0 | 1.0 / 1.25 / 1.5 |
| `reducedMotion` | boolean | false | — |
| `colorblindMode` | enum | Off | Off, Protanopia, Deuteranopia, Tritanopia |
| `otherCreatures` | enum | All | All, OneEach, None |
| `autoConvertMaxRarity` | enum | Off | Off, Common, Uncommon, Rare (never Epic+) |
| `musicVolume`, `effectsVolume` | number | 0.6 / 0.8 | 0–1 |
| `interactHoldSeconds` | number | 0.75 | 0.25–2.0 |

## 7. Egg inventory schema (ADR-0005)

`eggs: { [EGG-ID]: count }`. Eggs have no per-egg properties in the MVP, so counts are sufficient, smaller, and free of ID bookkeeping. If per-egg properties appear (e.g., seasonal shells), a migration converts counts to instance records.

## 8. Session-only (non-persistent) state

Personal egg spawn tokens, ability cooldowns, timed puzzle effects (ice platforms, vine bridges), boss encounter state, Egg Storm state, rate-limit buckets, replay caches. Losing them on server shutdown is acceptable by design.

## 9. Validation

- `ProfileSchema.validate(profile)` checks types, ranges, caps and cross-field invariants (equipped ⊆ creatures, unique equipped, egg total ≤ 50, creature count ≤ 100, nickname length).
- `DataValidation.check(value)` enforces JSON-safe data: string keys or dense arrays only, finite numbers, valid UTF-8, no functions/userdata/metatables/cycles, depth ≤ 16, encoded size ≤ budget.
- Validation runs **after load** (reject corrupt → kick, never overwrite) and **before every save** (refuse to write invalid data; log and keep last good copy).

## 10. Migrations

- `schemaVersion` integer; forward-only steps `registry[n]: (data_n) -> data_(n+1)` in `Persistence/Migrations.luau`.
- Outcomes: `UpToDate`, `Migrated`, `TooNew` (data written by a newer server — **player is kicked, data untouched**, so an old server can never downgrade/destroy new data), `MissingStep`, `StepFailed` (player kicked, data untouched).
- Every step is pure, tested with fixture profiles from the previous version, and never deletes data it does not understand (unknown fields are preserved).
- Rollout rule: deploy code that can *read* version n+1 before any server *writes* n+1 (migrations live in all servers after a single "Shut down all servers" update).

## 11. Cross-references

[DATA_PERSISTENCE](DATA_PERSISTENCE.md) · [ADR-0004](ADR/ADR-0004-native-datastore-adapter.md) · [ADR-0005](ADR/ADR-0005-egg-inventory-as-counts.md)

## 12. Open questions

- None new.
