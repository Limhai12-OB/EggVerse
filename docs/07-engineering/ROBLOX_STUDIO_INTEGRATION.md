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

### 4.1 Connect

1. Terminal, in the repository root: `rojo serve` → prints `Rojo server listening: Address: localhost Port: 34872`.
2. Open Roblox Studio → open your EggVerse development place (or a new **Baseplate** for a first test; do not publish it).
3. *Plugins* tab → **Rojo** → host `localhost`, port `34872` → **Connect**. Accept the sync preview.
4. Explorer now shows `ReplicatedStorage.Shared`, `ServerScriptService.Server` (Script `Main`), `StarterPlayer.StarterPlayerScripts.Client` (LocalScript `Main`). Workspace is unchanged.
5. Leave *Game Settings → Security → Enable Studio Access to API Services* **off**, and do **not** add `EggVerseStudioDataStoreOptIn`: persistence stays in memory.

### 4.2 Expected Output on Play (F5)

Exact lines produced by the code (Studio logs at `debug`; order may interleave between server and client):

```text
[EggVerse][INFO][Server] Booting environment=Studio persistence=Memory version=0.5.0-dev
[EggVerse][INFO][Server] Content validated
[EggVerse][DEBUG][Server/Lifecycle] Initialized module=NetworkService
[EggVerse][DEBUG][Server/Lifecycle] Initialized module=ReadinessService
[EggVerse][INFO][Server/PlayerDataService] Persistence ready adapter=Memory jobId=studio-<guid>
[EggVerse][DEBUG][Server/Lifecycle] Initialized module=PlayerDataService
[EggVerse][INFO][Server/WorldService] World registry built eggSpawns=5 interactables=1 problems=0 stations=Hatchery
[EggVerse][DEBUG][Server/Lifecycle] Initialized module=WorldService
[EggVerse][DEBUG][Server/Lifecycle] Initialized module=CreatureService
[EggVerse][DEBUG][Server/Lifecycle] Initialized module=EggService
[EggVerse][DEBUG][Server/Lifecycle] Initialized module=AbilityService
[EggVerse][DEBUG][Server/Lifecycle] Initialized module=CosmeticService
[EggVerse][INFO][Server/NetworkService] Remotes published count=11
[EggVerse][INFO][Server/ReadinessService] Server ready environment=Studio
[EggVerse][INFO][Server/PlayerDataService/Profiles] Profile loaded migration=UpToDate outcome=Created userId=<id>
[EggVerse][DEBUG][Client/Lifecycle] Initialized module=ConnectionController … SignController (9 client modules)
[EggVerse][INFO][Client/ConnectionController] Handshake complete attempt=1
```

(The Prompt 02 "Foundation build" warning was removed when PlayerDataService was added.) If `World registry built` reports `eggSpawns=0`, the world has not been built: run the GreenValleyBuilder (AI_AGENT_WORKFLOW §9).

Readiness indicator (bottom-left, dev environments only): grey *EggVerse 0.5.0-dev • Studio • connecting…* → green **EggVerse 0.5.0-dev • Studio • server ready ✓**. The gameplay HUD (Prompt 04 layout, [UI_ARCHITECTURE](../06-architecture/UI_ARCHITECTURE.md)) shows Coins, Eggs and the follower bottom-left, the goal and toasts top-right, and the Creatures and ability buttons bottom-right with key caps (keyboard/gamepad only). Signboards show localized text on both faces.
Explorer → ReplicatedStorage attributes: `EggVerseServerReady = true`, `EggVerseEnvironment = Studio`; folder `EggVerseRemotes` holds 11 remotes (9 request RemoteFunctions including `Handshake`, 2 RemoteEvents `PlayerState` / `PersonalWorldSync`).

Failure signatures: `[ERROR][Server] Content validation problem=…` followed by `Boot failed err="Content validation failed (…)"`, attribute `EggVerseBootError` set, no `EggVerseRemotes`, badge red *connection failed (NotReady)*. Any `[ERROR]` line means the test failed.

### 4.3 Two-player smoke test (*Test* tab → Clients and Servers → **2 Players** → Start)

| # | Check | Pass when |
|---|---|---|
| 1 | Server window Output | Lines of §4.2 (server part) appear exactly once; no `[ERROR]` |
| 2 | Each client window | Badge turns green "server ready ✓" within ~5 s; `Handshake complete attempt=1` |
| 3 | Server Explorer | `ReplicatedStorage.EggVerseRemotes.Handshake` exists once; `EggVerseServerReady = true` |
| 4 | Client isolation | Each client has only its own `PlayerGui.EggVerseDevReadiness` |
| 5 | Leave & rejoin | Close Player2's window, start again with 2 players: no errors, both ready |
| 6 | Remote spam (client command bar, Player1) | `for i=1,20 do print(game.ReplicatedStorage.EggVerseRemotes.Handshake:InvokeServer({protocolVersion=1}).ok) end` → first calls `true`, then `false` (RateLimited); server stays healthy, Player2 unaffected |
| 7 | Bad payload (client command bar, wait ~10 s after row 6 for the rate limit to refill) | `print(game.ReplicatedStorage.EggVerseRemotes.Handshake:InvokeServer({protocolVersion=0/0}).code)` → `InvalidPayload`; `…InvokeServer({protocolVersion=999}).code` → `ProtocolMismatch` |
| 8 | Data safety | Output shows `persistence=Memory`; no DataStore requests/warnings |
| 9 | Cleanup | Stop the test; Rojo still connected; no edits made to synced scripts in Studio |

Record the result (date, Studio version, pass/fail per row) in PROJECT_STATUS. **Status (2026-12-15):** single-client parts of rows 1, 6, 7, 8, 9, the §4.2 output, server-side player leave and the fail-closed boot are verified by Claude Code via the Studio MCP server on `places/EggVerse-dev.rbxl` ([PROJECT_STATUS §3.1–3.2](../05-management/PROJECT_STATUS.md#32-final-foundation-acceptance-prompt-022--2026-12-15)). Rows 2–5 and the cross-player half of row 6 need two clients and remain an owner step ([§3.2.1](../05-management/PROJECT_STATUS.md#321-remaining-manual-multiplayer-checks-owner)).

## 5. Publishing

Publishing is manual from Studio (*File → Publish to Roblox*) after `rojo` sync and green CI. Automated publishing (`rojo upload` / Open Cloud Place Publishing) is deferred; it would need an API key stored as a GitHub secret.
