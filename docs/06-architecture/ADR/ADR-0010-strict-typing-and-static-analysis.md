# ADR-0010: Strict Luau typing and static analysis gates

| Field | Value |
|---|---|
| Status | Proposed — pending owner review |
| Date | 2026-12-15 |
| Deciders | Primary developer (owner) · AI coding agent (author) |

## Context

AI-assisted development benefits from fast, automatic feedback.

## Decision

All `src` files use `--!strict`. CI gates: StyLua format check, Selene lint, `luau-lsp analyze` with Roblox definitions and Rojo sourcemap, Lune tests, Rojo build.

## Alternatives considered

Non-strict typing (fewer errors caught).

## Consequences

Some `:: any` casts are needed at engine boundaries; they must be commented and minimal.
