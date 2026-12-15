# EggVerse — Network Contracts

| Field | Value |
|---|---|
| Document ID | EV-ARC-006 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Specify every client↔server message: payload schema, validation, authorization, rate limits, prerequisites, responses, idempotency and exploit prevention.

## 2. Scope

Implemented: **`Handshake`** only (`src/shared/Network/Contracts.luau`). All other contracts below are **designed, not implemented**; each is added to the registry when its feature is built.

## 3. Transport conventions [P]

| Direction | Instance | Rule |
|---|---|---|
| Client → server request | `RemoteFunction` (`InvokeServer`) | Always returns a `Response` |
| Server → client push | `RemoteEvent` (`FireClient`) | Player-scoped; no secrets |
| Server → client RPC | — | **Never** (`InvokeClient` can hang/yield the server) |

- Remotes live in `ReplicatedStorage.EggVerseRemotes`, created **by the server at runtime** and parented only after all handlers are registered (no window where a remote exists without a guard).
- Response shape: `{ ok = true, data = … }` or `{ ok = false, code = ErrorCode }`. Error codes are enumerated in `Shared/Network/ErrorCodes.luau` and map to localized messages (`error.<Code>`). Internal details are never returned.
- Protocol version (`GameConfig.protocolVersion`) is checked in the handshake; a mismatch tells the client to rejoin.

## 4. Guard pipeline (implemented — `RemoteGuard`)

1. **Rate limit** (token bucket per player per contract) → `RateLimited`
2. **Profile readiness** (`requiresProfile`) → `NotReady`
3. **Payload validation** (strict schema; unknown keys, wrong types, NaN/inf, non-UTF-8, oversize, metatables rejected) → `InvalidPayload`
4. **Per-player serialization** for mutating contracts (one in-flight mutation per player per contract) → `Busy`
5. Handler in `pcall`; errors/malformed responses → `InternalError` (logged with userId, contract)

Handlers then perform **authorization & prerequisites** (ownership, distance, zone, cooldown, unlocks) using server state only.

## 5. Idempotency (implemented for slice requests — ReplayCache, D-040)

Mutating requests carry `requestId` (client-generated GUID). The server keeps a per-player LRU of the last 32 `requestId → response` for the session; a retried request returns the cached response instead of applying twice. Combined with step 4, a lagging double-tap cannot double-spend.

## 6. Contracts

Common fields: `requestId: GUID` (mutating requests). Rate limits are `capacity / refill per second` (provisional).

### 6.1 Handshake ✅ implemented
| Item | Value |
|---|---|
| Payload | `{ protocolVersion: integer 1–1000 }` |
| Prerequisites | none (`requiresProfile = false`) |
| Rate limit | 5 / 0.5 |
| Success | `{ ready, protocolVersion, serverVersion, environment }` |
| Errors | `ProtocolMismatch`, `NotReady`, `RateLimited`, `InvalidPayload` |

### 6.2 RequestCollectEgg ✅ implemented (slice)
| Item | Value |
|---|---|
| Payload | `{ requestId, spawnToken: string ≤ 36 }` |
| Authorization | token belongs to this player's personal spawn set and is unclaimed |
| Prerequisites | within collect radius of the token's server-known position (+ latency slack ~8 studs); egg capacity < 50 |
| Rate limit | 6 / 2 |
| Success | `{ eggTypeId, eggCount, newTotal }` |
| Errors | `NotFound` (token unknown/claimed), `OutOfRange`, `InventoryFull`, `RateLimited` |
| Exploit prevention | positions are server-side; tokens are random and single-use; collection beyond plausible movement speed is flagged |

### 6.3 RequestHatchEgg ✅ implemented (slice)
| Item | Value |
|---|---|
| Payload | `{ requestId, eggTypeId: EGG-*, count: integer 1–10 }` |
| Prerequisites | at Hatchery (zone/distance), owns ≥ count eggs, creature space for results (auto-convert considered) |
| Rate limit | 2 / 0.5 |
| Success | `{ results: { { speciesId, rarity, instanceId?, converted?, essence? } }, hatchLuck }` |
| Errors | `InsufficientFunds` (not enough eggs), `InventoryFull`, `OutOfRange`, `Busy` |
| Notes | Outcome computed server-side **inside one mutation**; client animates afterwards |

### 6.4 RequestEquipCreature / RequestUnequipCreature ✅ implemented (slice)
| Item | Value |
|---|---|
| Payload | `{ requestId, instanceId: GUID, slot: integer 1–3 }` / `{ requestId, instanceId }` |
| Authorization | creature owned by player |
| Rate limit | 6 / 2 |
| Success | `{ equipped: {instanceId} }` (also replicated via player attributes for followers) |
| Errors | `NotFound`, `Conflict` (already equipped), `OutOfRange` (slot) |

### 6.5 RequestEvolveCreature
| Item | Value |
|---|---|
| Payload | `{ requestId, instanceId }` |
| Prerequisites | owned; level/ability-use thresholds; costs (coins, essence, glimmer stones); at Evolution Grove |
| Rate limit | 2 / 0.5 |
| Success | `{ instanceId, stage, wallet, materials }` |
| Errors | `PrerequisiteNotMet`, `InsufficientFunds`, `NotFound`, `OutOfRange` |

### 6.6 RequestEquipCosmetic ✅ implemented (slice)
| Item | Value |
|---|---|
| Payload | `{ requestId, instanceId?, cosmeticId: CSM-*?, slot: enum }` (nil cosmeticId = unequip) |
| Authorization | cosmetic owned; slot compatible; creature owned |
| Rate limit | 6 / 2 |
| Errors | `NotFound`, `Unauthorized` (not owned), `InvalidPayload` (slot) |

### 6.7 RequestUseAbility ✅ implemented (slice)
| Item | Value |
|---|---|
| Payload | `{ requestId, instanceId, targetId: string ≤ 64 }` |
| Authorization | creature owned **and equipped**; ability verb accepted by target's interactable type at creature's rank |
| Prerequisites | cooldown elapsed (server clock), target within range + slack, target state allows the verb (personal puzzle state) |
| Rate limit | 5 / 2 |
| Success | `{ targetId, newState, cooldownEndsAt }` |
| Errors | `OnCooldown`, `OutOfRange`, `PrerequisiteNotMet` (wrong verb/rank), `NotFound` |

### 6.8 RequestClaimQuestReward
| Item | Value |
|---|---|
| Payload | `{ requestId, questId: Q-### }` |
| Prerequisites | quest completed (server-tracked objectives), not yet claimed |
| Rate limit | 3 / 1 |
| Success | `{ questId, rewards }` |
| Errors | `PrerequisiteNotMet`, `AlreadyClaimed`, `NotFound` |

### 6.9 RequestWorldInteraction ✅ implemented (slice)
| Item | Value |
|---|---|
| Payload | `{ requestId, targetId: string ≤ 64, action: enum("Talk","Loot","Read","Use") }` |
| Authorization | target registered (tagged) and action allowed for it |
| Prerequisites | in range; nest cooldowns/daily caps; zone unlocked |
| Rate limit | 5 / 2 |
| Errors | `NotFound`, `OutOfRange`, `OnCooldown`, `PrerequisiteNotMet` |

### 6.10 Additional requests (planned)
`RequestUpdateSettings`, `RequestSetNickname` (TextService filtering; 1 / 0.1 rate), `RequestConvertCreature`, `RequestFavoriteCreature`, `RequestSelectTitle`, `RequestSummonBoss`.

### 6.11 Implementation notes (Prompt 03)

| Contract | Slice payload (all mutating requests also carry `requestId` = client GUID) | Rate (capacity / refill per s) |
|---|---|---|
| RequestSnapshot | none (non-mutating) | 5 / 1 |
| RequestCollectEgg | `spawnToken` (opaque, per player, ≤ 36 chars) | 6 / 2 |
| RequestHatchEgg | `eggTypeId` (EGG-*), `count` = 1 | 2 / 0.5 |
| RequestEquipCreature · RequestUnequipCreature | `instanceId` | 6 / 2 |
| RequestUseAbility | `instanceId`, `targetId` (InteractableId) | 5 / 2 |
| RequestWorldInteraction | `targetId` (ChestId), `action` = "Loot" | 5 / 2 |
| RequestEquipCosmetic | `instanceId`, `slot` = "Aura", `cosmeticId?` (nil removes) | 6 / 2 |

The server re-derives everything else: ownership, distance (radius + 8 studs of slack), capacity, cooldowns and rewards. Replayed `requestId`s are answered from a per-player LRU cache (D-040). Server → client events implemented: `PlayerState` (full projection, debounced) and `PersonalWorldSync` (that player's egg spawns only).

## 7. Server → client events (planned)

| Event | Payload | Notes |
|---|---|---|
| `ProfileSnapshot` | player-visible projection of profile | once after load; never server-only fields |
| `StateDelta` | `{ path, value }[]` | after mutations |
| `PersonalWorldSync` | egg spawn tokens (+ position, type), puzzle states | only the receiving player's data |
| `Notification` | `{ key, params, priority }` | localized on client |
| `EventState` | Egg Storm / boss state | broadcast |

## 8. Exploit prevention summary

Never trust client values for: amounts, outcomes, positions (beyond plausibility), ownership, cooldown completion, timestamps. All randomness is server-side. Remotes have no "give" semantics; each request expresses intent and the server decides. See [SECURITY_ARCHITECTURE](SECURITY_ARCHITECTURE.md).

## 9. Cross-references

[SERVER_ARCHITECTURE](SERVER_ARCHITECTURE.md) · [ABILITY_FRAMEWORK](ABILITY_FRAMEWORK.md) · `src/shared/Network/*` · `src/server/Security/*`
