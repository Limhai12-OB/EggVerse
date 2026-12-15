# EggVerse — System Architecture

| Field | Value |
|---|---|
| Document ID | EV-ARC-001 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Phase | 2 — Technical Architecture |
| Last updated | 2026-12-15 |

> Tags: **[C]** confirmed by the owner's brief · **[P]** provisional recommendation · **[WA]** working assumption from Prompt 02, recorded for owner review (not an approval). Product requirements baseline: Phase 1 documents (`docs/01`–`05`).

## 1. Purpose

Describe the overall technical architecture of EggVerse: runtime topology, layers, trust boundaries, technology choices, and how the Phase 1 design maps onto code.

## 2. Scope

All runtime code (server, client, shared), persistence, networking, content configuration, tooling. Detailed designs live in the documents listed in §10.

## 3. Working assumptions (owner review required) [WA]

| ID | Assumption | Effect on architecture | Decision log |
|---|---|---|---|
| WA-1 | One primary developer assisted by AI coding agents | Small, explicit codebase; no heavy frameworks; strong automated checks; docs as agent context | D-022 |
| WA-2 | Milestone-based timeline, no fixed date | Vertical slice first ([VERTICAL_SLICE_PLAN](../07-engineering/VERTICAL_SLICE_PLAN.md)) | D-023 |
| WA-3 | Reusable modular models + original placeholder assets | Shared rig standard; universal cosmetic system ([ASSET_PIPELINE](ASSET_PIPELINE.md)) | D-024 |
| WA-4 | English launch; externalized, localization-ready text | `Shared/Localization` string tables from day one | D-025 |
| WA-5 | Roblox-native analytics, minimal data | AnalyticsService wrapper; no personal data | D-026 |
| WA-6 | One Roblox Place for the MVP; more Places only if justified | Single-place world architecture with StreamingEnabled (ADR-0006) | D-027 |
| WA-7 | Fully free MVP; optional paid cosmetics later | No MarketplaceService code in MVP; receipt design deferred | D-028 |
| WA-8 | 12 players per server, subject to performance testing | Performance budgets sized for 12 ([PERFORMANCE_STRATEGY](PERFORMANCE_STRATEGY.md)) | D-029 |
| WA-9 | No custom external backend for the MVP | Roblox services only (DataStores, MessagingService, MemoryStore if needed) | D-030 |

## 4. Architecture principles [C — from brief] / [P — interpretation]

| Principle | How it is applied |
|---|---|
| Server-authoritative gameplay | All currency, rewards, egg outcomes, ownership and progression are computed and stored on the server. Clients send *requests*, never results |
| Client presentation ≠ server logic | `src/client` contains input/UI/VFX only; `src/server` (ServerScriptService) is never replicated |
| Configuration-driven content | Species, eggs, abilities, puzzles, quests are data in `Shared/Content`; server-only tables (rewards) in `Server/Config` |
| Strongly typed contracts | `--!strict` everywhere in `src`; shared `Types/` and `Network/Contracts` |
| Explicit lifecycle | `Lifecycle.run`: dependency-ordered `init` (sync) then `start` (spawned) |
| Minimal global mutable state | State is owned by exactly one service (module-scoped), accessed via its interface |
| Testable rules | Rules are pure modules (no engine calls) tested under Lune in CI |
| Secure networking | Contract registry + `RemoteGuard` pipeline (validation, rate limits, serialization) |
| Backward-compatible data | Versioned envelope + forward-only migrations; newer data never overwritten |
| Future worlds | World content registered by tags/attributes and data; world IDs everywhere |
| Mobile-first performance | Client-simulated followers, personal objects client-side, LOD, VFX tiers |
| No premature distribution | One place, in-process services, no microservices, no external DB |

## 5. Runtime topology

```mermaid
flowchart LR
  subgraph Client["Client (per player) — untrusted"]
    CB[Main.client] --> CC[Controllers]
    CC --> UI[UI / VFX / Followers]
    CC --> NC[Network client]
  end
  subgraph Server["Roblox game server (12 players) — trusted"]
    SB[Main.server] --> SVC[Services]
    SVC --> RG[RemoteGuard]
    SVC --> PDS[PlayerDataService]
  end
  subgraph Roblox["Roblox platform services"]
    DS[(DataStoreService)]
    MS[MessagingService]
    AN[AnalyticsService]
    TS[TextService]
  end
  NC -- "RemoteFunction requests (validated)" --> RG
  SVC -- "RemoteEvent pushes (player-scoped)" --> NC
  PDS -- "UpdateAsync + session lock" --> DS
  SVC --> AN
  SVC --> TS
  SVC -.-> MS
```

## 6. Layers and code ownership

| Layer | Location (Roblox) | Source | Replicated to clients? | Contains |
|---|---|---|---|---|
| Shared | `ReplicatedStorage.Shared` | `src/shared` | **Yes** | Types, public config, content data, contracts, validators, pure utilities, localization |
| Server | `ServerScriptService.Server` | `src/server` | **No** | Services, persistence, security, server-only config |
| Client | `StarterPlayerScripts.Client` | `src/client` | Yes (own player) | Controllers, UI, presentation |
| World & assets | `Workspace`, `Lighting`, `ReplicatedStorage.Assets`, `ServerStorage.Assets` | **Studio place file** (not Rojo) | Per Roblox rules | Terrain, maps, models, tagged interactables |

Rojo manages only the three code roots; everything else is authored in Studio and never touched by sync ([ADR-0002](ADR/ADR-0002-partially-managed-rojo-project.md)).

## 7. Trust boundaries

1. **Client → server:** every request crosses `RemoteGuard` (rate limit → readiness → schema validation → per-player serialization → handler in `pcall`). See [SECURITY_ARCHITECTURE](SECURITY_ARCHITECTURE.md).
2. **Server → DataStore:** only `PlayerDataService` writes, only while holding the session lock ([DATA_PERSISTENCE](DATA_PERSISTENCE.md)).
3. **Shared config:** anything in `Shared` is readable by exploiters. It contains only publicly-disclosable data (e.g., egg odds are already shown to players).

## 8. Technology choices

| Concern | Choice | Version (pinned) | Rationale |
|---|---|---|---|
| Toolchain manager | Rokit | 1.2.0 (installed separately) | Maintained by the Rojo org; replaces Aftman/Foreman ([ADR-0001](ADR/ADR-0001-toolchain.md)) |
| File sync / build | Rojo | 7.7.1 | Standard Roblox file-system workflow |
| Formatter | StyLua | 2.6.0 | Luau-aware formatter |
| Linter | Selene | 0.33.0 | Roblox std lints |
| Type checker | luau-lsp (`analyze`) | 1.70.1 | Strict type checking against Roblox definitions + Rojo sourcemap |
| Test runtime | Lune | 0.11.2 | Standalone Luau runtime for CI unit tests ([ADR-0009](ADR/ADR-0009-testing-approach.md)) |
| Package manager | Wally | not used | No dependency currently justifies it |
| Frameworks | none | — | In-house ~150-line lifecycle ([ADR-0003](ADR/ADR-0003-no-framework.md)) |

## 9. Phase 1 decision review

All Phase 1 decisions (D-001…D-021) remain compatible with this architecture and are kept as working defaults. Technical notes and recommended changes:

| Decision | Status after review | Technical note / recommended change |
|---|---|---|
| D-001 Hybrid egg ownership | Keep | Implemented as server-held per-player spawn tokens rendered client-side ([WORLD_ARCHITECTURE §6](WORLD_ARCHITECTURE.md#6-personal-vs-shared-state)) |
| D-005 Visible pity | Keep | Counters persisted in `hatchLuck`; applied server-side at roll time |
| D-008 Per-player puzzle state | Keep | Persisted `puzzles` map + session-only timed effects; client-side visuals |
| D-011 3 equip slots | Keep | Followers are client-simulated visuals → 36 followers cost no server physics |
| D-012 Free, instant hatching | Keep | Hatch is a single atomic server mutation |
| D-017 Duplicates keep/convert | Keep | Conversion happens inside the same mutation as the hatch when auto-convert applies |
| EGG_SYSTEM §8.1 "eggs stored individually" | **Changed** | Eggs stored as counts per type (smaller profile, no ID bookkeeping) — [ADR-0005](ADR/ADR-0005-egg-inventory-as-counts.md); EGG_SYSTEM updated |
| OQ-020 places vs streaming | Resolved as WA-6 | Single place + StreamingEnabled ([ADR-0006](ADR/ADR-0006-single-place-streaming.md)) |
| OQ-001 paid cosmetics at launch | Resolved as WA-7 | Free MVP |

## 10. Architecture document map

| Document | Topic |
|---|---|
| [CLIENT_ARCHITECTURE](CLIENT_ARCHITECTURE.md) | Controllers, UI, presentation, localization, accessibility |
| [SERVER_ARCHITECTURE](SERVER_ARCHITECTURE.md) | Lifecycle, 16 logical services, dependencies |
| [DATA_MODEL](DATA_MODEL.md) | Versioned schemas, limits, migrations |
| [DATA_PERSISTENCE](DATA_PERSISTENCE.md) | DataStore adapter, session locking, saves, recovery |
| [NETWORK_CONTRACTS](NETWORK_CONTRACTS.md) | Request/event contracts |
| [SECURITY_ARCHITECTURE](SECURITY_ARCHITECTURE.md) | Threat model and controls |
| [ABILITY_FRAMEWORK](ABILITY_FRAMEWORK.md) | Verbs, interactables, Two-Solution validation |
| [WORLD_ARCHITECTURE](WORLD_ARCHITECTURE.md) | Place layout, tags, streaming, Studio/Rojo ownership |
| [ASSET_PIPELINE](ASSET_PIPELINE.md) | Models, rigs, animations, licensing |
| [PERFORMANCE_STRATEGY](PERFORMANCE_STRATEGY.md) | Budgets, optimization, profiling |
| [ADR/](ADR/README.md) | Architecture decision records |

## 11. Implementation status (honest)

| Component | Status |
|---|---|
| Server/client bootstrap, lifecycle, logging, environment, readiness handshake | **Implemented** (foundation) |
| Network contract registry, validators, RemoteGuard, rate limiter | **Implemented** (only `Handshake` contract live) |
| In-memory persistence adapter, session-lock transforms, migrations runner, profile schema v1 | **Implemented** (pure modules, tested) |
| Content data + validator (species, eggs, abilities, puzzles, quests) | **Implemented** (data + validation only) |
| DataStore adapter, PlayerDataService, all gameplay services | **Designed, not implemented** |
| Gameplay (eggs, hatching, creatures, abilities, quests, boss, economy) | **Not implemented** |

## 12. Assumptions

- A-ARC-1: Roblox platform APIs referenced (DataStoreService UpdateAsync, MessagingService, StreamingEnabled, CollectionService, TextService, AnalyticsService) remain available with current semantics; re-verify against the Creator Hub documentation when each service is implemented.

## 13. Open questions

- OQ-025: Create a separate **development experience** (own universe) for live testing? Recommended (ADR-0007).
- OQ-026: Adopt Open Cloud Luau Execution for in-engine CI tests (requires an API key secret)?
