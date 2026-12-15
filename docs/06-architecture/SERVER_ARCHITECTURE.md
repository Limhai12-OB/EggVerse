# EggVerse — Server Architecture

| Field | Value |
|---|---|
| Document ID | EV-ARC-003 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Define the server bootstrap, service lifecycle and the 16 proposed logical services: their responsibilities, interfaces, dependencies, data ownership, events, failure handling, security and testing.

## 2. Scope

`src/server` (ServerScriptService). These are **logical boundaries**, not a commitment to implement all of them now. Implemented today: `NetworkService`, `ReadinessService` (foundation; folds into PlayerService later).

## 3. Bootstrap & lifecycle (implemented)

`Main.server.luau`:
1. Resolve environment (`Shared/Config/Environment`) and persistence plan.
2. Create the root logger; log version/environment/persistence.
3. **Content gate (all environments)** via `BootGate.checkContent`: any validator problem — or a validator/content module that throws — logs each problem, publishes `EggVerseBootError` (non-production) and **stops the boot before the lifecycle runs**. No remotes are created and the server never becomes ready.
4. Build the context `{ logger, config, environment, persistencePlan, get(name) }`.
5. `Lifecycle.run(services, context)`:
   - resolves a **stable topological order** (dependencies first, registration order as tie-breaker);
   - rejects unknown dependencies, duplicates and cycles **before** any init runs;
   - runs every `init` synchronously (no yielding; register handlers, create instances);
   - then spawns every `start` (may yield: connect events, begin loops).
6. On init failure: boot aborts, `EggVerseServerReady` stays `false`, and in non-production the error is exposed as `EggVerseBootError` for the dev indicator.
7. **Readiness** is granted by the bootstrap (`ReadinessService:markReady`) only when `BootGate.checkLifecycle` confirms every service initialized and no `start` failed synchronously. Until then the handshake answers `NotReady`. (A `start` that yields and fails later is logged by Lifecycle; services with yielding startup must report their own readiness once gameplay services exist.)

**Rules for services**
- A service is a module table `{ name, dependencies, init, start, ...public methods }`.
- Services reach other services only through `context.get(name)` for **declared** dependencies.
- Upward notifications use `Signal`s (domain events) instead of calling higher-level services → no cycles.
- Module-scoped state is owned by its service and never mutated by others.

## 4. Service catalogue

### 4.0 Dependency graph and initialization order

```mermaid
flowchart BT
  NET[1 NetworkService]
  ANA[2 AnalyticsService]
  PDS[3 PlayerDataService] --> ANA
  PS[4 PlayerService] --> PDS
  PS --> NET
  ECO[5 EconomyService] --> PDS
  INV[6 InventoryService] --> PDS
  PRG[7 ProgressionService] --> PDS
  CRE[8 CreatureService] --> INV
  CRE --> PRG
  COS[9 CosmeticService] --> CRE
  EVO[10 EvolutionService] --> CRE
  EVO --> ECO
  WLD[11 WorldService] --> PDS
  EGG[12 EggService] --> WLD
  EGG --> CRE
  EGG --> ECO
  ABL[13 AbilityService] --> CRE
  ABL --> WLD
  QST[14 QuestService] --> PRG
  QST --> ECO
  QST --> INV
  BOS[15 BossService] --> ABL
  BOS --> EGG
  EVT[16 EventService] --> EGG
```

All services that expose requests depend implicitly on **NetworkService** (registration during `init`). QuestService listens to domain events from Egg/Creature/Evolution/World/Ability/Boss services (signals), so it does not depend on them directly.

### 4.1 Common contract for every service

| Aspect | Rule |
|---|---|
| Public interface | Typed methods; mutations go through `PlayerDataService:mutate` |
| Failure handling | Request handlers return error codes; unexpected errors are caught by RemoteGuard (`InternalError`) and logged |
| Security | No method trusts client-provided amounts, outcomes, ownership or positions |
| Testing | Pure rule modules (`*Rules.luau`) unit-tested under Lune; service wiring tested in Studio multi-client sessions |

### 4.2 Services

| # | Service | Responsibility | Public interface (proposed) | Data ownership | Events emitted |
|---|---|---|---|---|---|
| 1 | **NetworkService** ✅ | Create remotes for implemented contracts; wrap handlers with RemoteGuard; per-player push helpers | `handle(contract, handler)`, `push(player, event, payload)`, `broadcast(event, payload)` | Remote instances, guards | — |
| 2 | **AnalyticsService** | Thin wrapper over Roblox AnalyticsService (funnels, economy events) + structured logs | `funnelStep`, `economyFlow`, `custom` | none (fire-and-forget) | — |
| 3 | **PlayerDataService** | Load/lock/save/release profiles; migrations; dirty tracking; atomic mutations | `getProfile(player)` (read-only view), `isReady(player)`, `mutate(player, reason, fn)`, `onLoaded`, `onReleasing` | **Player profiles (sole writer)** | `ProfileLoaded`, `ProfileReleasing` |
| 4 | **PlayerService** | Join/leave orchestration; readiness per player; initial snapshot push; kick on data failure | `whenReady(player)`, `getState(player)` | Session state (non-persistent) | `PlayerReady`, `PlayerLeaving` |
| 5 | **EconomyService** | Coins & materials primitives with caps and non-negative guarantees; economy telemetry | `canAfford`, `credit(draft, …)`, `debit(draft, …)` (used inside `mutate`) | wallet, materials (via profile) | `CurrencyChanged` |
| 6 | **InventoryService** | Egg counts, creature capacity checks | `addEggs`, `removeEggs`, `hasCreatureSpace` | eggs (via profile) | `EggsChanged` |
| 7 | **ProgressionService** | Player XP/levels, unlocks, achievements, titles, stats counters | `grantXp`, `incrementStat`, `unlockAchievement` | player level/xp, stats, achievements, titles | `LevelUp`, `AchievementUnlocked` |
| 8 | **CreatureService** | Creature instances, equip/unequip, creature XP, nickname (TextService filter), favorites, convert | `create`, `equip`, `unequip`, `grantXp`, `setNickname`, `convert` | creatures, equipped, index | `CreatureObtained`, `EquippedChanged` |
| 9 | **CosmeticService** | Cosmetic ownership/unlocks, per-creature equip | `unlock`, `equip`, `owns` | cosmetics.owned, creature cosmetics | `CosmeticUnlocked` |
| 10 | **EvolutionService** | Evolution requirements and execution | `canEvolve`, `evolve` | creature stage (via CreatureService) | `CreatureEvolved` |
| 11 | **WorldService** | Registry of tagged world objects; zones; personal puzzle state; distance/zone validation helpers; personal spawn tokens | `getInteractable(id)`, `isNear(player, id, slack)`, `getPuzzleState`, `setPuzzleSolved` | puzzles, nests (via profile); session-only timed effects | `PuzzleSolved`, `ZoneEntered` |
| 12 | **EggService** | Personal egg spawns, collection, hatching rolls, Hatch Luck, duplicates | `collect`, `hatch` | spawn tokens (session), hatchLuck (profile) | `EggCollected`, `EggHatched` |
| 13 | **AbilityService** | Validate and apply ability verbs to interactables; cooldowns | `useAbility(player, creatureId, targetId)` | cooldowns (session) | `AbilityApplied` |
| 14 | **QuestService** | Quest state machine; objective tracking via domain events; reward claims | `getQuests`, `claimReward` | quests (profile) | `QuestCompleted` |
| 15 | **BossService** | Colossus encounter state, scaling, phases, participation, rewards | `summon`, `contribute` | encounter (session); daily first-clear (profile) | `BossDefeated` |
| 16 | **EventService** | Egg Storm scheduling, shared server goal | `currentEvent` | event state (session) | `EventStarted`, `EventEnded` |

### 4.3 Per-service details

**PlayerDataService (3)** — the most critical service.
- *Init order:* before any service that reads profiles.
- *Failure handling:* load failure ⇒ player is kicked with a friendly message (**never** given default data); save failure ⇒ retried with backoff; lost lock ⇒ session discarded and player kicked to prevent divergent writes.
- *Security:* only writer of profiles; `mutate` is synchronous (no yields) so mutations are atomic within the server; invariants re-checked before each save.
- *Testing:* session-lock transforms, migrations, schema validation (Lune, implemented); load/save orchestration against `InMemoryAdapter` (Lune, when implemented); DataStore behaviour in the dev experience (manual).

**`mutate(player, reason, fn)` contract**
1. Requires a loaded profile (`NotReady` otherwise).
2. `fn(draft)` runs synchronously against the live profile table; it must **check every precondition before changing anything** (check-then-apply) and return a result or an error code.
3. If `fn` errors, the mutation is reported as `InternalError`; because changes only happen after all checks, partial writes cannot occur in correct code. Multi-step transactions that cannot be ordered this way operate on a deep copy and swap it in on success.
4. On success: mark dirty, emit domain events, record analytics (`reason`).

**EggService (12)** — see [NETWORK_CONTRACTS](NETWORK_CONTRACTS.md) `RequestCollectEgg` / `RequestHatchEgg` and §5 below.

**AbilityService (13)** — see [ABILITY_FRAMEWORK](ABILITY_FRAMEWORK.md).

**BossService (15)** — encounter state is session-only; damage contributions computed server-side from validated ability/tackle requests; participation threshold per QUEST_AND_EVENT_SYSTEM §8; rewards granted per player via `mutate` with the daily-first-clear flag preventing duplicates.

**EventService (16)** — uses server time; storm schedule is per server (no cross-server coordination needed). Shared counter is in memory; only individual rewards persist.

## 5. Egg & hatching flow

```mermaid
sequenceDiagram
  participant C as Client
  participant G as RemoteGuard
  participant E as EggService
  participant P as PlayerDataService
  C->>G: RequestHatchEgg {eggTypeId, count, requestId}
  G->>G: rate limit · schema · Busy check
  G->>E: handler(player, payload)
  E->>E: replay cache hit? → return cached response
  E->>E: validate: at Hatchery, owns eggs, creature space
  E->>P: mutate(player, "hatch", fn)
  P->>P: fn: decrement eggs → roll tiers (pity) → pick species (new bias) → create creatures / convert → index, stats, hatchLuck
  P-->>E: results
  E-->>C: {ok, data = results}
  C->>C: play hatch animation for known results
```

- RNG: one server-side `Random.new()` per server; outcomes never sent before the request completes and never influenced by client data.
- Egg consumption and creature creation happen in **one synchronous mutation**: there is no state in which an egg is consumed without a creature (or conversion) being recorded.
- A "priority save" (debounced ~10 s) follows high-value mutations (hatch Epic+, evolution, boss rewards) to shrink the rollback window on a server crash. A crash can only *lose* recent progress, never duplicate it (no trading in MVP; session locks prevent parallel writers).

## 6. Error handling & logging

- Expected failures → error codes (see `Shared/Network/ErrorCodes`).
- Unexpected errors → logged with `userId`, contract and error; client gets `InternalError`.
- Log levels: `debug` in Studio, `info`+ live. Never log full profiles, tokens or chat text.

## 7. Testing strategy (summary)

See [TESTING_STRATEGY](../07-engineering/TESTING_STRATEGY.md). Pure rules (rolls, pity, costs, validation) are separated from services so they run in CI.

## 8. Cross-references

[SYSTEM_ARCHITECTURE](SYSTEM_ARCHITECTURE.md) · [DATA_PERSISTENCE](DATA_PERSISTENCE.md) · [NETWORK_CONTRACTS](NETWORK_CONTRACTS.md) · [SECURITY_ARCHITECTURE](SECURITY_ARCHITECTURE.md) · [ADR-0003](ADR/ADR-0003-no-framework.md)

## 9. Assumptions

- A-SRV-1: Luau runs server scripts single-threaded per DataModel; code that does not yield between check and write is atomic with respect to other requests. Parallel Luau (Actors) is not used for gameplay state.

## 10. Open questions

- None new; see [OPEN_QUESTIONS](../05-management/OPEN_QUESTIONS.md).
