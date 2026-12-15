# EggVerse — Vertical Slice Plan (M0.5)

| Field | Value |
|---|---|
| Document ID | EV-ENG-007 |
| Version | 0.1.0 |
| Status | Implemented (Prompt 03, 2026-12-15) — **pending owner review** |
| Last updated | 2026-12-15 |

## 1. Purpose

The smallest playable build that exercises every risky system end-to-end (D-034). The full MVP scope is unchanged ([MVP_SCOPE §6a](../01-product/MVP_SCOPE.md#6a-vertical-slice-milestone-m05-p--d-034)).

## 2. Scope

| Feature | Slice content |
|---|---|
| Area | One small area: Sprout Path end + a corner of Blossom Meadows (greybox) |
| Egg type | Meadow Egg (5 personal spawn points) |
| Starters | Sproutling, Emberpup, Puddlet (starter choice) |
| Hatching | Single hatch at a Hatchery pedestal (Meadow pool limited to the 3 starters for the slice) |
| Follower | 1 equipped creature following the player |
| Ability | Each starter's ability (Grow / Burn / Soak) |
| Puzzle | P-01 Bramble Knot (all 3 starters solve it — Two-Solution Rule) |
| Cosmetic | 1 aura cosmetic, equip/unequip |
| Inventory & currency | creature list, egg count, Coins from puzzle/collection |
| Persistence | Real DataStore adapter, session locking, autosave, BindToClose |
| HUD | Coins, egg count, ability button, dev badge |

## 3. Build order (each step ends green on `scripts/check.sh`)

1. **DataStoreAdapter** + **PlayerDataService** + **PlayerService** (load/lock/save/release; kick on failure; `NotReady` gating). Lune tests with InMemoryAdapter fault injection.
2. **StateController** + `ProfileSnapshot`/`StateDelta` push.
3. **CreatureService** + starter choice request; **CreatureFollowerController**.
4. **WorldService** tag registry + **AbilityService** + P-01 personal state; **WorldInteractionController**.
5. **EggService** collect (spawn tokens) + hatch (atomic mutation); hatch presentation.
6. **EconomyService** (Coins credit only) + minimal HUD.
7. **CosmeticService** (1 cosmetic).
8. Studio checklist + device test; fix; tag `v0.5.0`.

## 4. Out of scope

Evolution, quests (beyond a single objective text), boss, Egg Storm, essence, Hatch Luck UI, batch hatching, other zones/species, analytics dashboards, monetization.

## 5. Exit criteria

| Area | Criterion |
|---|---|
| Persistence | Leave/rejoin keeps creatures/eggs/Coins; two-server lock hand-off works; forced load failure kicks (no default profile); Studio defaults to memory |
| Security | Exploit-script checks: invalid payloads, spam, double hatch, out-of-range collection all rejected |
| Network | Handshake + snapshot on join ≤ 3 s on Wi-Fi (measured) |
| Performance | 12-player *Start* test: server heartbeat and client FPS recorded vs budgets (record, don't assume) |
| UX | A first-time player completes choose-starter → solve P-01 → collect & hatch an egg → equip → cosmetic without help |
| Quality | All CI checks green; no `error` logs during a 15-minute session |

## 6. Manual test checklist (to be executed at the end of the slice)

- [ ] Boot in Studio: Ready badge; no errors
- [ ] 2-player Start: personal eggs invisible to the other player
- [ ] Rejoin in live dev experience: data persists
- [ ] Kill server during autosave window: no duplication on rejoin
- [ ] Command bar exploit script: invalid/oversized payloads rejected
- [ ] Phone test: controls, HUD, followers, FPS noted

## 7. Implementation status (Prompt 03, 2026-12-15)

Delivered: the persistence lifecycle (ProfileManager plus in-memory and DataStore adapters), Coins, 5 personal Meadow Egg spawns, single hatch (3 starters), equip/unequip with a client-rendered follower, Grow/Burn/Soak on P-01 Bramble Knot, a reward chest that pays once, the Leaf Swirl aura, HUD and panels, guided first-session goals, and the stylised Green Valley built by `GreenValleyBuilder` (ADR-0011). Results are in [PROJECT_STATUS §3.3](../05-management/PROJECT_STATUS.md).

Deviations from §2 / §3 (recorded in DECISION_LOG §3.3):
- No starter-choice screen: the first starter comes from the first hatch (D-038).
- The area is the Prompt 03 "Green Valley" layout (plaza, Hatchery, meadow, Sprout Path, reward glade), not a greybox corner of Blossom Meadows.
- `StateDelta` is replaced by full `PlayerState` pushes (D-039).

Exit criteria (§5) status:

| Area | Status |
|---|---|
| Persistence | ✅ forced load failure kicks (Studio, D-043); ✅ Studio defaults to memory; ✅ lock hand-off / stale takeover / LostLock in Lune tests. ⏳ **Not verified:** leave/rejoin across real DataStore sessions (needs an authorised dev DataStore test) |
| Security | ✅ invalid payloads, double claim, fake tokens/creatures, out-of-range hatch, oversized count rejected (Studio + Lune) |
| Network | ⏳ join-to-snapshot time not measured |
| Performance | ⏳ 12-player test not run |
| UX | ✅ the agent completed the full loop through the real UI twice; ⏳ first-time-player test not done |
| Quality | ✅ CI-parity checks green; no EggVerse `[ERROR]` in the playtests; ⏳ 15-minute session not run |
