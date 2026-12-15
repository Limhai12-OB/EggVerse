# ADR-0004: Native DataStore adapter with session locking

| Field | Value |
|---|---|
| Status | Proposed — pending owner review |
| Date | 2026-12-15 |
| Deciders | Primary developer (owner) · AI coding agent (author) |

## Context

Player data must never be lost or duplicated; profile libraries exist but bring their own envelope and dependency.

## Decision

Implement a native adapter behind the `PersistenceAdapter` interface with pure, unit-tested session-lock transforms (`SessionLock`), migrations and validation. **ProfileStore** is the documented fallback if vertical-slice testing reveals reliability issues.

## Alternatives considered

ProfileStore/ProfileService (proven, external); plain SetAsync (unsafe).

## Consequences

More code to own; identical interface lets tests run on `InMemoryAdapter` in CI.
