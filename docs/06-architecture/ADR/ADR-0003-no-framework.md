# ADR-0003: No large framework; in-house lifecycle

| Field | Value |
|---|---|
| Status | Proposed — pending owner review |
| Date | 2026-12-15 |
| Deciders | Primary developer (owner) · AI coding agent (author) |

## Context

Frameworks (Knit, etc.) add conventions, dependencies and magic; the team is one developer + AI agents who benefit from explicit code.

## Decision

A small `Lifecycle` module (dependency-ordered init/start, cycle detection, start-failure reporting) plus explicit context injection. Services are plain module tables.

## Alternatives considered

Knit (archived upstream), Flamework (TypeScript), custom DI containers.

## Consequences

Less boilerplate to learn; we own ~150 lines of tested code.
