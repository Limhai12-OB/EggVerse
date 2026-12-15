# ADR-0001: Toolchain: Rojo + Rokit-pinned CLI tools

| Field | Value |
|---|---|
| Status | Proposed — pending owner review |
| Date | 2026-12-15 |
| Deciders | Primary developer (owner) · AI coding agent (author) |

## Context

The project needs reproducible local and CI tooling on Apple Silicon and Linux without paid tools.

## Decision

Use **Rokit 1.2.0** to pin `rojo 7.7.1`, `StyLua 2.6.0`, `selene 0.33.0`, `lune 0.11.2`, `luau-lsp 1.70.1` in `rokit.toml` (versions verified from GitHub releases on 2026-12-15; newest releases only days old were skipped). VS Code with the Luau LSP extension. No Wally until a dependency is justified.

## Alternatives considered

Aftman/Foreman (older, less maintained); manual binary downloads (not reproducible).

## Consequences

One `rokit install` reproduces the toolchain; CI uses the same manifest. Rokit itself is installed outside the repo (documented).
