# ADR-0008: Networking model: guarded RemoteFunctions + RemoteEvent pushes

| Field | Value |
|---|---|
| Status | Proposed — pending owner review |
| Date | 2026-12-15 |
| Deciders | Primary developer (owner) · AI coding agent (author) |

## Context

Requests need responses and errors; exploiters can call any remote.

## Decision

Client requests use RemoteFunctions created at runtime from a typed contract registry and wrapped by `RemoteGuard` (rate limit → readiness → validation → serialization → pcall). Server pushes use RemoteEvents. `InvokeClient` is never used.

## Alternatives considered

RemoteEvents with manual reply events (more plumbing); networking libraries (dependency).

## Consequences

Uniform security pipeline; RemoteFunction yields are acceptable for request/response UX.
