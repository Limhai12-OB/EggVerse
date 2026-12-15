# EggVerse — Testing Strategy

| Field | Value |
|---|---|
| Document ID | EV-ENG-005 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Define which tests run where, how, and what they can and cannot prove (ADR-0009).

## 2. Test layers

| Layer | Runs in | Engine needed? | What | Status |
|---|---|---|---|---|
| Static | CI + local | No | StyLua, Selene, luau-lsp strict analysis, Rojo build | ✅ |
| Unit (pure logic) | CI + local (Lune) | No | validators, rate limiter, guard pipeline, lifecycle, logger, persistence transforms, migrations, schema, content validation | ✅ 98 tests |
| Smoke (module load) | CI + local (Lune) | No (shim) | every Shared/Server ModuleScript loads without error | ✅ |
| Service integration | CI (Lune) with InMemoryAdapter + fakes | No | PlayerDataService load/save/lock/failure injection; EggService hatch atomicity | Planned (vertical slice) |
| In-engine | Studio (manual) / Open Cloud Luau Execution (OQ-026) | Yes | remotes, replication, DataStore, streaming, UI | Manual checklists |
| Multiplayer | Studio *Start* with N players | Yes | races, personal state isolation, followers | Manual |
| Performance | Studio + real devices | Yes | PERFORMANCE_STRATEGY budgets | Planned |
| Playtest | Live dev experience | Yes | fun, clarity, accessibility | Planned |

## 3. Lune harness

- `tests/run.luau` discovers `tests/specs/*.spec.luau`, runs each in a **fresh** shim, prints per-file counts, exits non-zero on any failure or if no specs are found.
- `tests/lib/RobloxShim.luau` builds a fake DataModel from `default.project.json` (Rojo naming rules), exposes `FindFirstChild`/`WaitForChild`/`GetChildren`/`GetAttribute`/`IsA`, and loads the **real `src` files** with an instance-based `require` (cycle detection, caching). Only `task`, `script`, `game`, `require` are injected; engine services used by tested modules must be passed in (dependency injection).
- `tests/lib/TestKit.luau`: `describe/it`, `expect(x).toBe/toEqual/toBeNil/toBeTruthy/toBeFalsy/toBeCloseTo/toContain/toThrow`.
- Filter: `lune run tests/run.luau Persistence`.

**Limitations (R-019):** the shim does not emulate replication, physics, DataStores, RemoteFunctions, task scheduling semantics, or Roblox type behaviour (`typeof` of Roblox types). Passing Lune tests prove pure logic only.

## 4. Writing tests

- Every rule change ships with a test. Bugs get a regression test first.
- Inject `clock`, `random`, `spawn`, adapters — never sleep in tests.
- Name tests by behaviour: `it("rejects stale lock owned by another server")`.

## 5. Manual in-engine checklists

Each milestone adds a checklist to its plan (e.g., VERTICAL_SLICE_PLAN §6) covering: boot/readiness, join/leave, data save/load across servers, rate limit behaviour with an exploit script in the command bar, mobile UI, 12-player load.

## 6. Results policy

Only report results that were actually executed, with their command output. Manual steps not performed are marked "not run".
