# EggVerse — Roblox Studio Integration

| Field | Value |
|---|---|
| Document ID | EV-ENG-003 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

What lives in Studio vs Git, and the **manual** Studio steps that cannot be automated from this repository.

## 2. Ownership split (ADR-0002)

| Rojo / Git | Studio place file |
|---|---|
| `ReplicatedStorage.Shared`, `ServerScriptService.Server`, `StarterPlayer.StarterPlayerScripts.Client` | Workspace (terrain, maps, tagged objects), Lighting, SoundService, `ReplicatedStorage.Assets`, `ServerStorage` content, place/game settings |

Never edit synced scripts inside Studio while `rojo serve` is connected — changes are overwritten by files. Edit in VS Code.

## 3. One-time manual steps (owner)

| # | Step | Where | Required for |
|---|---|---|---|
| 1 | Install Rojo plugin (`rojo plugin install`) — **done on this machine** | Terminal | Live sync |
| 2 | Create the development place and *Save to Roblox* (prefer a **separate development experience**, OQ-025) | Studio | Everything |
| 3 | `Workspace.StreamingEnabled = true`; set provisional streaming radii (WORLD_ARCHITECTURE §7) | Studio Properties | World work |
| 4 | Game Settings → Security → *Enable Studio Access to API Services*: **leave OFF** until persistence testing | Studio | Real DataStores in Studio |
| 5 | Only for persistence testing: add boolean attribute `EggVerseStudioDataStoreOptIn = true` on **ServerStorage** (uses `studio` scope, never `prod`) | Studio | Studio DataStore tests |
| 6 | Game Settings → Basic Info: max players **12** | Studio | WA-8 |
| 7 | Avatar settings / R15 per design | Studio | Followers/cosmetics |
| 8 | When production exists: add its PlaceId to `GameConfig.productionPlaceIds` via a reviewed commit | Git | Production scope |

## 4. Verifying the foundation in Studio

1. `rojo serve` → Studio *Rojo → Connect*.
2. Play (F5). Expected Output (Studio, debug level):
   - `[EggVerse][INFO][Server] Booting environment=Studio persistence=Memory …`
   - `[EggVerse][WARN][Server] Foundation build: player data is not loaded or saved yet (PlayerDataService pending)` (expected warning)
   - `[EggVerse][INFO][Client/ConnectionController] Handshake complete attempt=1`
3. Bottom-left badge: green *EggVerse 0.2.0 • Studio • server ready ✓* (hidden automatically in Production).
4. *Test → Start* with 2 players: both show server ready.

> These Studio checks have **not** been run by the agent (no Studio automation); they are for the owner.

## 5. Publishing

Publishing is manual from Studio (*File → Publish to Roblox*) after `rojo` sync and green CI. Automated publishing (`rojo upload` / Open Cloud Place Publishing) is deferred; it would need an API key stored as a GitHub secret.
