# ADR-0006: Single Place with StreamingEnabled for the MVP

| Field | Value |
|---|---|
| Status | Proposed — pending owner review |
| Date | 2026-12-15 |
| Deciders | Primary developer (owner) · AI coding agent (author) |

## Context

WA-6: one Place for the MVP. Green Valley has 9 zones and must run on mobile.

## Decision

One Place, `StreamingEnabled` on, zone/world IDs in all data so worlds can move to separate Places later.

## Alternatives considered

Place per zone/world now (teleport friction, more servers, harder social play).

## Consequences

Client code must tolerate streamed-out instances (tags + signals).
