# EggVerse — Data Persistence

| Field | Value |
|---|---|
| Document ID | EV-ARC-005 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Define how player profiles are loaded, locked, saved, migrated and recovered using Roblox DataStoreService, without data loss or duplication.

## 2. Scope

`PlayerDataService` and `src/server/Persistence/*`. **Implemented now:** adapter interface, in-memory adapter, data validation, session-lock transforms, migrations runner, schema v1. **Not yet implemented:** DataStore adapter, PlayerDataService orchestration (vertical slice).

## 3. Decision: native adapter vs profile library (ADR-0004)

| Option | Pros | Cons |
|---|---|---|
| **ProfileStore** (community library, successor of ProfileService) | Battle-tested session locking, auto-save, MessagingService lock release | External dependency (Wally or vendored); its own data envelope; we must still write validation/migrations; less control over logging/telemetry |
| **Native adapter (chosen) [P]** | Full control; small (~400 lines); same `Adapter` interface as the in-memory adapter so logic is unit-tested in CI; no dependency | We own the correctness → requires careful tests and review |

Decision: **native adapter**, with **ProfileStore as the documented fallback** if the vertical slice reveals reliability problems. The session-lock rules are pure transforms (`SessionLock.acquire/save`) so their correctness is tested independently of Roblox.

## 4. Adapter interface (implemented)

```lua
type Adapter = {
  name: string,
  read: (self, key) -> (boolean, any?, string?),
  update: (self, key, transform: (current: any?) -> any?, userIds: {number}?) -> (boolean, UpdateResult?, string?)
}
-- transform returning nil = cancel write (UpdateAsync semantics)
```

Implementations: `InMemoryAdapter` (tests, Studio default; supports fault injection `failNext`) and `DataStoreAdapter` (planned; wraps `GetDataStore(name, scope):UpdateAsync` with budget checks and retries).

### 4.1 Implementation status (Prompt 03)

- `ProfileManager`: session-locked load (bounded retries with backoff; Created/Acquired/Reacquired/TookOverStale; refuses Corrupt/TooNew/LockedElsewhere/Invalid/MigrationFailed and **never creates a default profile on failure**), atomic `mutate` (deep-copy draft → rule → schema validation → swap), dirty tracking, serialized saves, LostLock detection (session discarded and player kicked), release on leave, `saveAll` on `BindToClose`, autosave every 90 s staggered, heartbeat.
- `DataStoreAdapter`: one `UpdateAsync` per call (never `SetAsync`); the transform result is validated before writing; `userIds` are attached; background writes are deferred when the request budget is low.
- Keys: `player_<UserId>`.
- Verified by Lune tests (`ProfileManager.spec`, `Persistence.spec`) and in Studio with the in-memory adapter, including forced load failure → kick (D-043).
- **Not verified:** real DataStore I/O. No authorised dev DataStore test has been run, and production DataStore access stays disabled in Studio (ADR-0007). In Studio, data lives only as long as the playtest server.

## 5. Environment isolation (ADR-0007) [P]

| Environment | Detection | Persistence | Scope |
|---|---|---|---|
| Test (Lune/CI) | `isTest` | InMemory | — |
| Studio | `RunService:IsStudio()` | **InMemory by default** | `studio` only if ServerStorage attribute `EggVerseStudioDataStoreOptIn = true` (manual) **and** Studio "Enable Studio Access to API Services" is on |
| Development | live server, PlaceId ∉ `productionPlaceIds` | DataStore | `dev` |
| Production | PlaceId ∈ `productionPlaceIds` | DataStore | `prod` |

Studio **never** uses the `prod` scope. Strongest isolation: run development in a **separate experience** (different universe ⇒ physically separate DataStores). `productionPlaceIds` is empty until production exists, so nothing can resolve to Production by accident.

## 6. Load sequence (per player)

```mermaid
sequenceDiagram
  participant P as PlayerAdded
  participant S as PlayerDataService
  participant D as DataStore
  P->>S: player joined
  S->>D: UpdateAsync(key, SessionLock.acquire)
  alt Created / Acquired / Reacquired / TookOverStale
    D-->>S: envelope (we hold lock)
    S->>S: Migrations.run → validate → keep in memory
    S-->>P: ProfileLoaded → PlayerService pushes snapshot
  else LockedElsewhere
    S->>S: wait (backoff + jitter) and retry ≤ 5 attempts (~30 s)
    S-->>P: still locked → kick "Your data is still saving from another server. Please rejoin in a minute."
  else Corrupt / TooNew / StepFailed / request failures
    S-->>P: kick with error id; data untouched; alert log
  end
```

Rules [C]: **no default profile replaces a failed load**; **no gameplay request is accepted before the profile is loaded** (`RemoteGuard` returns `NotReady`); if the player leaves during load, the lock is released immediately after acquisition.

## 7. Session locking

- Lock = `session { jobId, placeId, lockedAt, heartbeatAt }` written inside the same `UpdateAsync` as the data.
- Every save is an `UpdateAsync` that first verifies we still own the lock (`SessionLock.save`): if another `jobId` owns it ⇒ `LostLock` ⇒ write cancelled, in-memory session discarded, player kicked.
- Heartbeat refreshed with each autosave; lock considered **stale after 900 s** without heartbeat (provisional; ~10× autosave interval) and may then be taken over (`TookOverStale`, logged).
- Release on leave/shutdown: final save with `session = nil` (`Released`).
- Optional improvement (later): MessagingService "release request" to the holding server for faster hand-off.

## 8. Saving

| Trigger | Behaviour |
|---|---|
| Autosave | Every ~90 s per dirty profile, staggered across players (provisional) |
| Priority save | Debounced ~10 s after high-value mutations (Epic+ hatch, evolution, boss reward) |
| Leave | Final save + release |
| `game:BindToClose` | Save + release all profiles in parallel; wait up to ~25 s (Roblox allows ~30 s) |
| Dirty tracking | `mutate` marks dirty; clean profiles skip autosave (heartbeat-only save every ~5 min to keep the lock fresh) |

Saves are serialized per key (never two concurrent `UpdateAsync` for one player).

## 9. Retries, backoff, budgets

- Retry transient failures with `Backoff.delay` (exponential, full jitter; base 1 s, max 16 s, ≤ 5 attempts for loads; saves retry until the next autosave).
- Check `DataStoreService:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.UpdateAsync)` before non-urgent writes; defer autosaves when budget is low; never defer leave/shutdown saves.
- Approximate budget at 12 players: 12 loads + autosaves every 90 s (≈ 8/min) — far below Roblox's per-server write budget (60 + 10 × players per minute at the time of writing; re-verify in the Creator Hub).

## 10. Failure handling

| Failure | Handling |
|---|---|
| Load request errors | Retry with backoff → kick with message; never default |
| Save request errors | Keep dirty; retry next cycle; log `warn`; after N failures log `error` + analytics |
| Lost lock | Discard session, kick (prevents divergent duplicates) |
| Corrupt stored data | Kick, alert, **never overwrite**; recovery via DataStore versioning (`ListVersionsAsync`/`GetVersionAsync`) by a developer tool (planned) |
| Invalid in-memory profile before save | Refuse to save, log `error` with failing rule; keep last good stored copy |
| Data from newer schema | Kick; never write (prevents downgrade) |
| Server crash | Last save stands (≤ ~90 s, ≤ ~10 s after priority events) — loss possible, duplication not |

## 11. Recovery

DataStore keeps prior versions of each key (retention per Roblox policy). A future admin-only tool (Studio command bar script in the dev experience) will list versions for a user and restore one after validation. No runtime code ever auto-restores.

## 12. Privacy

Profiles store gameplay data only. No real names, emails, chat logs, IPs or device identifiers. Nicknames are filtered text. The key is associated with the user's `UserId` (`userIds` argument) to support Roblox data-deletion requests.

## 13. Testing

| Test | Where |
|---|---|
| Session-lock transform matrix (Created/Acquired/Reacquired/Stale/LockedElsewhere/Corrupt/LostLock/Released) | Lune ✅ |
| Migrations outcomes | Lune ✅ |
| Schema defaults + invariants | Lune ✅ |
| Data validation (NaN, cycles, metatables, size) | Lune ✅ |
| PlayerDataService orchestration with InMemoryAdapter fault injection | Lune (vertical slice) |
| Real DataStore behaviour, BindToClose, multi-server lock hand-off | Dev experience, manual (vertical slice) |

## 14. Open questions

- OQ-028: Final autosave interval and stale-lock timeout after vertical-slice measurements.
