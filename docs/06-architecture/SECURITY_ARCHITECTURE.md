# EggVerse — Security Architecture

| Field | Value |
|---|---|
| Document ID | EV-ARC-007 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Threat model and controls protecting game state, player data and the development pipeline.

## 2. Security principles [C]

1. The client is fully controlled by a potential attacker: any LocalScript, remote call, argument or replicated value can be forged.
2. The server owns all authoritative state and randomness.
3. Nothing secret is replicated (`ReplicatedStorage` and client scripts are readable).
4. Fail closed: invalid ⇒ reject, unknown ⇒ reject, missing profile ⇒ no transaction.

## 3. Assets to protect

Player profiles (progress, creatures, currency) · economy integrity · fairness of egg odds · server stability (DoS) · player privacy · repository secrets (none today; future Open Cloud keys).

## 4. Threat model (STRIDE-style)

| # | Threat | Example | Control | Status |
|---|---|---|---|---|
| T1 | Forged request values | `RequestHatchEgg` with `count = 1e9` or NaN | Strict schemas, finite-number checks, bounds | Validators ✅ |
| T2 | Unknown/extra fields, type confusion | tables with metatables, userdata, huge strings | `Validate.struct` rejects unknown keys & metatables; string byte limits; UTF-8 check | ✅ |
| T3 | Request spam / DoS | thousands of calls per second | Token-bucket rate limits per player per contract | ✅ |
| T4 | Race / double-spend | two parallel hatch requests | Per-player in-flight lock + `requestId` replay cache + synchronous mutations | Lock ✅ / replay planned |
| T5 | Teleport / speed exploits | collecting eggs across the map | Server distance checks against server-known positions with slack; movement plausibility flags | Planned |
| T6 | Bypassing puzzles | firing "solved" | No "solved" remote: the server derives puzzle state from validated ability uses | Design ✅ |
| T7 | Predicting RNG | inferring seeds | Server-only `Random`; results sent after commit | Planned |
| T8 | Reading server logic/config | reward tables | Server-only modules in ServerScriptService; public config = already-public info | ✅ |
| T9 | Data corruption / rollback abuse | leaving during save; server hopping to duplicate | Session locks, UpdateAsync, no trading in MVP, priority saves | Transforms ✅ |
| T10 | Transactions before load | requests during loading | `requiresProfile` ⇒ `NotReady` | ✅ (guard) |
| T11 | Text abuse | offensive nicknames | TextService filtering before storage/broadcast; failure ⇒ reject | Planned |
| T12 | Remote hanging the server | `InvokeClient` abuse | Never use `InvokeClient` | Rule ✅ |
| T13 | Malicious third-party assets | Toolbox scripts with backdoors | No Toolbox scripts; models checked for scripts; `require(assetId)` forbidden | Policy ✅ |
| T14 | Secret leakage | API keys committed | `.gitignore` for keys/env; GitHub secrets only; no secrets today | ✅ |
| T15 | Prod data touched from Studio | test writes real data | Studio defaults to memory; opt-in uses `studio` scope only | ✅ |
| T16 | Information disclosure in errors | stack traces to client | Only error codes returned; details logged server-side | ✅ |

## 5. Controls by layer

**Network** — contract registry; RemoteGuard pipeline; remotes created server-side and parented after handler registration; unknown remotes never created; payload size bounded by schema.

**Game logic** — check-then-apply mutations; server-side cooldowns using `os.clock()`/`workspace:GetServerTimeNow()`; distance checks; server-owned egg spawn tokens; content validation (Two-Solution rule) at boot in non-production.

**Persistence** — see [DATA_PERSISTENCE](DATA_PERSISTENCE.md): locks, validation on load & save, never overwrite corrupt/newer data, env scopes.

**Physics/network ownership** — interactive server parts that clients could move are anchored or have network ownership set to the server (`SetNetworkOwner(nil)`); followers are client-side visuals without authority.

**Supply chain** — tools pinned in `rokit.toml` from official GitHub releases; CI uses `permissions: contents: read`; actions pinned to major versions (consider SHA pinning before adding secrets); no Wally packages yet.

## 6. Detection & response

- Rejections are logged at `debug` with contract, code and userId; repeated anomalies (e.g., > N `OutOfRange` per minute) are counted per player and reported via analytics (custom event) — **no automatic bans in MVP** (false positives on mobile lag); manual review only.
- Exploit-relevant counters: `RateLimited`, `InvalidPayload`, `OutOfRange` per contract.

## 7. Privacy & compliance

- Minimal data (see [DATA_PERSISTENCE §12](DATA_PERSISTENCE.md#12-privacy)). Analytics uses Roblox AnalyticsService only, no personal data, no external services.
- Respect Roblox Right-to-Erasure: profile keys associated with `UserId` (`userIds` in UpdateAsync); a developer procedure to delete a user's keys when a request arrives (documented in vertical slice).
- Age-appropriate: no free-text chat features beyond Roblox chat; nicknames filtered.

## 8. Security testing

| Test | Type |
|---|---|
| Validators reject NaN/inf, bad UTF-8, unknown keys, metatables, oversize | Lune ✅ |
| Rate limiter, RemoteGuard pipeline (rate, readiness, payload, busy, errors) | Lune ✅ |
| Handshake mismatch / not-ready | Lune ✅ |
| Exploit scripts in Studio (command bar firing remotes with bad data) | Manual, per feature |
| Multi-client race tests (Studio "Start" with 2+ players) | Manual, per feature |

## 9. Open questions

- None new.
