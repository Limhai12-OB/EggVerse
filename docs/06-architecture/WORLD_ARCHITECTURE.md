# EggVerse — World Architecture

| Field | Value |
|---|---|
| Document ID | EV-ARC-009 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

How the Green Valley world is structured in Roblox, how code discovers world objects, how streaming is used, and how Studio-authored world content coexists safely with Rojo-managed code.

## 2. Scope

MVP world (one Place, Green Valley, zones Z-01…Z-09 per [GREEN_VALLEY](../02-game-design/GREEN_VALLEY.md)); extension rules for future worlds.

## 3. Places (ADR-0006) [WA-6]

- **One Place** for the MVP. Future worlds may become separate Places (TeleportService) only if justified by memory/streaming limits, server size or distinct server rules.
- Everything is keyed by `worldId` (`GreenValley`) and `zoneId` (`Z-01`…) so moving a world to its own Place later is a deployment change, not a rewrite.

## 4. Workspace layout (Studio-authored)

```text
Workspace
├── World
│   └── GreenValley
│       ├── Terrain notes (terrain itself is Workspace.Terrain)
│       ├── Z01_SunriseVillage   (Model, Attribute ZoneId="Z-01")
│       ├── Z02_SproutPath       …
│       └── Z09_ThornrootGrove
├── Spawns          (SpawnLocations)
└── (runtime)       Followers / VFX containers created by code
```

Zones are `Model`s with `ModelStreamingMode = Atomic` for small interactable assemblies and `Default` for scenery.

## 5. Discovering world objects — tags & attributes [P]

| Tag (CollectionService) | Required attributes | Used by |
|---|---|---|
| `EV_Interactable` | `InteractableId` (unique string), `InteractableType` (must exist in `World.luau`), `PuzzleId?`, `ZoneId` | WorldService, AbilityService, WorldInteractionController |
| `EV_EggSpawnPoint` | `ZoneId`, `EggTypeId`, `Weight?` | EggService (positions read server-side) |
| `EV_GlimmerNest` | `NestId`, `ZoneId` | WorldService |
| `EV_Station` | `StationId` (Hatchery, StyleStudio, EvolutionGrove, …) | stations/NPC prompts |
| `EV_NPC` | `NpcId`, `QuestIds?` | QuestService |
| `EV_ZoneVolume` | `ZoneId` | zone detection (server: periodic position check; client: UI) |
| `EV_BossArena` | `ArenaId` | BossService |

At server start, WorldService scans tags, validates attributes against content (unknown type, duplicate ID, missing puzzle) and logs every problem in non-production — a mis-tagged object fails loudly instead of silently breaking a puzzle. With streaming, **clients** listen to `CollectionService:GetInstanceAddedSignal` and handle objects appearing/disappearing.

## 6. Personal vs shared state

| Kind | Examples | Authority | Representation |
|---|---|---|---|
| Personal | egg spawns (D-001 hybrid personal), puzzle states (D-008), nest loot, quest NPC dialogue | Server data per player | Client renders/changes **local** copies; server validates requests against its own per-player state |
| Shared | boss, Egg Storm goal, P-16 shared conduit, other players' followers (visual only) | Server | Server instances / attributes replicate to all |

Personal eggs: the server generates random spawn tokens from `EV_EggSpawnPoint`s per player and sends them via `PersonalWorldSync`; clients create the egg visuals locally. Other players never see or can take your eggs.

## 7. StreamingEnabled [P]

- `Workspace.StreamingEnabled = true` (**manual Studio setting**, place-file property not managed by Rojo).
- Provisional: `StreamingTargetRadius ≈ 512`, `StreamingMinRadius ≈ 128`, `StreamingIntegrityMode = PauseOutsideLoadedArea`; tune on low-end devices.
- Client code must never assume a world instance exists: use `WaitForChild` with timeouts only for guaranteed instances, otherwise tag signals. Use `Player:RequestStreamAroundAsync` before teleports within the world (server).
- Persistent models (always streamed) only for small global anchors (e.g., Hatchery marker) via `ModelStreamingMode = Persistent` — keep their count minimal.

## 8. Studio-managed vs Rojo-managed (ADR-0002)

| Managed by | Instances | Why |
|---|---|---|
| **Rojo (Git)** | `ReplicatedStorage.Shared`, `ServerScriptService.Server`, `StarterPlayer.StarterPlayerScripts.Client` | Code: diffable, reviewable, testable |
| **Studio (place file)** | `Workspace` (terrain, maps, tagged objects), `Lighting`, `SoundService`, world asset folders, place settings | Spatial editing is Studio's strength; binary and large |

**Protection against Rojo deleting world assets**: `default.project.json` maps only the three code roots. Services/nodes not listed in the project are never touched by `rojo serve`. Never add `Workspace` to the project file; never set `$ignoreUnknownInstances: false` on a service that contains Studio content. Studio-authored world content is versioned by (a) Roblox's place version history and (b) periodic `.rbxm` exports of reusable models into `assets/` (see [ASSET_PIPELINE](ASSET_PIPELINE.md)).

## 9. Server-authoritative but client-visual

Visual changes (opened gate, grown vine bridge) are performed by clients for their own personal state. Gameplay consequences (rewards, quest progress) depend only on server state. Where a personal visual also changes collision (a bridge you can walk on), the risk that an exploiter "creates" the bridge locally is accepted: it only grants movement inside the world, not rewards, and main-path rewards are gated server-side by puzzle state.

## 10. Future worlds

New world = new `World/<WorldId>` folder (or new Place), new zone/puzzle/egg content tables tagged with `worldId`, and `worlds.unlocked` in the profile. No code changes to services beyond content registration.

## 11. Open questions

- None new.
