# ADR-0007: Environment isolation for data

| Field | Value |
|---|---|
| Status | Proposed — pending owner review |
| Date | 2026-12-15 |
| Deciders | Primary developer (owner) · AI coding agent (author) |

## Context

Studio testing must never touch production data (brief requirement).

## Decision

`Environment.resolve` → Test/Studio/Development/Production. Studio uses in-memory data by default; real DataStores in Studio only with manual opt-in attribute `EggVerseStudioDataStoreOptIn` and the `studio` scope. Live non-production places use `dev`; production `prod` only for PlaceIds listed in `GameConfig.productionPlaceIds` (empty today). Recommended: a separate development experience.

## Alternatives considered

Single scope for all (dangerous); environment by game name (fragile).

## Consequences

Production requires an explicit config change to exist.
