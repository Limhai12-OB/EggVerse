# ADR-0009: Testing: Lune unit tests in CI + in-engine tests later

| Field | Value |
|---|---|
| Status | Proposed — pending owner review |
| Date | 2026-12-15 |
| Deciders | Primary developer (owner) · AI coding agent (author) |

## Context

Most logic can be tested without the engine; CI cannot run Roblox Studio.

## Decision

Pure modules (rules, validators, persistence transforms, content) are tested under **Lune** using a small Roblox shim that builds the instance tree from `default.project.json` and loads the real `src` files. Engine-dependent behaviour is tested manually in Studio; Open Cloud Luau Execution is evaluated later (needs an API key secret).

## Alternatives considered

TestEZ/Jest-Lua in Studio only (not in CI); run-in-roblox (requires Studio, not on Linux CI).

## Consequences

Shim fidelity risk (tracked in RISK_REGISTER); keeps engine calls out of rule modules.
