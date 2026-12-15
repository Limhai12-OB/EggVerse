# ADR-0005: Egg inventory stored as counts per type

| Field | Value |
|---|---|
| Status | Proposed — pending owner review |
| Date | 2026-12-15 |
| Deciders | Primary developer (owner) · AI coding agent (author) |

## Context

EGG_SYSTEM §8.1 (Phase 1) proposed storing eggs individually for future per-egg properties.

## Decision

Store `eggs: { [EggTypeId]: count }`. Introduce per-egg records via a schema migration only when eggs gain per-egg properties.

## Alternatives considered

Individual egg records with GUIDs (larger profiles, ID bookkeeping, no MVP benefit).

## Consequences

Simpler validation and atomic hatch; EGG_SYSTEM updated accordingly.
