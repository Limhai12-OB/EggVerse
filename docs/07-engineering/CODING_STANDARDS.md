# EggVerse — Coding Standards

| Field | Value |
|---|---|
| Document ID | EV-ENG-004 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Language & tooling

- Luau, **`--!strict`** at the top of every `src` file. `:: any` casts only at engine/dynamic boundaries, with a reason.
- Formatting: StyLua (`stylua.toml`: tabs, 120 columns, double quotes, call parentheses always). Never hand-format.
- Linting: Selene (`std = "roblox"`). Warnings are fixed, not suppressed; a suppression needs a comment.
- Type check: `luau-lsp analyze` must report zero errors.

## 2. Naming

| Item | Style | Example |
|---|---|---|
| Modules, types, services | PascalCase | `EggService`, `ProfileV1` |
| Functions, locals, fields | camelCase | `createHandshakeHandler` |
| Constants | UPPER_SNAKE | `MAX_DEPTH` |
| Content IDs | Phase 1 IDs | `CRT-001`, `EGG-MEADOW`, `ABL-004`, `P-07`, `Q-003` |
| Attributes / tags | `EggVerse…` / `EV_…` prefix | `EggVerseServerReady`, `EV_Interactable` |

## 3. Module shape

```lua
--!strict
-- One-line purpose. Longer notes in a block comment when needed.
local Dependency = require(script.Parent.Dependency)

export type Thing = { ... }

local Module = {}

function Module.doSomething(input: Input): Output
	...
end

return Module
```

- Require via `script.Parent…` paths (works in Studio and in the Lune shim).
- No side effects at require time except building constant tables (and freezing them).
- Services expose `name`, `dependencies`, `init`, `start`; no work in `init` that yields.

## 4. Rules

1. **Server authority:** clients never decide outcomes (see SECURITY_ARCHITECTURE).
2. **Check-then-apply:** validate everything before mutating state; no yields inside a mutation.
3. **No magic numbers in logic:** tuning values in Config/Content modules with a source reference to the Phase 1 doc.
4. **Text:** player-facing strings only via localization keys.
5. **Errors:** expected failures return error codes; `error()` only for programmer errors/invariants. Wrap engine calls that can fail (DataStore, TextService, HTTP) in `pcall`.
6. **Logging:** use `Logger`; structured fields; no PII/secrets; no `print` in committed code.
7. **Cleanup:** disconnect connections and destroy instances you create.
8. **Pure rules are testable:** keep engine calls out of rule modules; inject clocks/random.
9. **No Toolbox scripts, no `require(assetId)`, no `loadstring`.**

## 5. Git

- Small commits, imperative messages with a type prefix (`feat:`, `fix:`, `docs:`, `chore:`, `test:`, `refactor:`).
- CI must be green before merging/pushing to `main`.
- Never commit secrets, place files with private data, or generated artifacts (`build/`, `sourcemap.json`).

## 6. AI agent guidance

Agents read the relevant `docs/06-architecture` document before changing a system, add/adjust tests with every rule change, run `scripts/check.sh`, and record new decisions as ADRs.
