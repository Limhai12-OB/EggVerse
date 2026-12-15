# ADR-0002: Partially managed Rojo project (code only)

| Field | Value |
|---|---|
| Status | Proposed — pending owner review |
| Date | 2026-12-15 |
| Deciders | Primary developer (owner) · AI coding agent (author) |

## Context

Rojo can manage the whole DataModel, but world building is spatial work done in Studio, and a full sync risks deleting Studio-built content.

## Decision

`default.project.json` maps only `ReplicatedStorage.Shared`, `ServerScriptService.Server`, `StarterPlayer.StarterPlayerScripts.Client`. Workspace, Lighting, assets and place settings are Studio-managed and saved in the place file (Roblox version history) with reusable models exported to `assets/`.

## Alternatives considered

Fully managed project with `.rbxmx` world files (huge diffs, merge pain); syncback-based workflows (newer, riskier).

## Consequences

Code is reviewable in Git; world changes are not diffable — mitigated by Roblox place versions and exports.
