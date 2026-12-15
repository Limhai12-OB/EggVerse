# EggVerse — Project Structure

| Field | Value |
|---|---|
| Document ID | EV-ENG-002 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Repository layout

```text
EggVerse/
├── default.project.json      Rojo project (code roots only — ADR-0002)
├── rokit.toml                Pinned CLI tools
├── stylua.toml / selene.toml Formatter / linter config
├── .editorconfig .gitignore
├── .vscode/                  Recommended extensions + settings
├── .github/workflows/ci.yml  CI: format · lint · typecheck · test · build
├── scripts/check.sh          Single entry point for all checks
├── assets/                   Exported reusable models (.rbxm/.rbxmx) — see assets/README.md
├── docs/                     01–05 Phase 1 design · 06 architecture · 07 engineering
├── src/
│   ├── shared/   → ReplicatedStorage.Shared        (replicated: public only!)
│   │   ├── Config/        GameConfig, Environment
│   │   ├── Content/       Creatures, Abilities, Eggs, World, Quests, ContentValidator
│   │   ├── Localization/  Strings (en), Localizer
│   │   ├── Network/       Contracts, ErrorCodes, Validate
│   │   ├── Types/         Content types
│   │   └── Util/          Logger, Lifecycle, Signal, Backoff, DeepFreeze
│   ├── server/   → ServerScriptService.Server      (never replicated)
│   │   ├── Main.server.luau  bootstrap
│   │   ├── ServerContext.luau
│   │   ├── Persistence/   PersistenceAdapter, InMemoryAdapter, DataValidation, SessionLock, Migrations, ProfileSchema
│   │   ├── Security/      RateLimiter, RemoteGuard
│   │   └── Services/      NetworkService, ReadinessService
│   └── client/   → StarterPlayer.StarterPlayerScripts.Client
│       ├── Main.client.luau  bootstrap
│       ├── ClientContext.luau
│       ├── Controllers/   ConnectionController, ReadinessController
│       └── UI/            DevReadinessIndicator
└── tests/
    ├── run.luau           Lune test runner
    ├── lib/               RobloxShim (instance tree + require), TestKit (expect/describe)
    └── specs/*.spec.luau  Unit & smoke tests
```

Generated, git-ignored: `build/`, `sourcemap.json`, `.luau-lsp/`.

## 2. Rojo naming rules

| File | Becomes |
|---|---|
| `Name.luau` | ModuleScript `Name` |
| `Name.server.luau` | Script `Name` |
| `Name.client.luau` | LocalScript `Name` |
| folder | Folder |

## 3. Where new code goes

| Kind | Location |
|---|---|
| Pure rule (egg roll, cost calc) | `src/shared/Rules/` if the client needs it for display, else `src/server/Rules/` |
| Service | `src/server/Services/<Name>Service.luau` + register in `Main.server.luau` |
| Controller | `src/client/Controllers/<Name>Controller.luau` + register in `Main.client.luau` |
| Request contract | `src/shared/Network/Contracts.luau` (+ test in `Network.spec`) |
| Server-only tuning (reward tables) | `src/server/Config/` (create when first needed) |
| Player text | key in `src/shared/Localization/Strings.luau` |
| Test | `tests/specs/<Area>.spec.luau` |

## 4. Public vs server-only configuration

| Public (`Shared`) — readable by exploiters | Server-only (`Server`) |
|---|---|
| Species stats, abilities, egg odds (already shown in-game), puzzle verb rules, quest definitions, localization, protocol version | Reward amounts not shown to players before earning, anti-exploit thresholds, spawn tables, boss scaling internals, DataStore names/scopes logic, admin lists |
