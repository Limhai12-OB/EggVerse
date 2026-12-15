# EggVerse — AI Agent Workflow

| Field | Value |
|---|---|
| Document ID | EV-ENG-008 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

How AI coding agents (Claude Code and similar) work on EggVerse across the Git repository and Roblox Studio, using Roblox's **official built-in Studio MCP server**.

## 2. MCP connection setup

| Item | Value |
|---|---|
| Server | Roblox Studio built-in MCP server (stdio), shipped with Studio |
| Executable (macOS) | `/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP` (verified present, signed arm64, Studio 0.750) |
| Connection status | ✅ Verified 2026-12-15: Claude Code ↔ Studio 0.751 connected; playtest loop (§6) run end to end ([PROJECT_STATUS §3.1](../05-management/PROJECT_STATUS.md#31-studio-runtime-verification-prompt-021--2026-12-15)) |
| Claude Code registration | `claude mcp add --scope local Roblox_Studio -- /Applications/RobloxStudio.app/Contents/MacOS/StudioMCP` (done 2026-12-15; stored privately in `~/.claude.json`, not committed — the path is OS-specific) |
| Official docs | https://create.roblox.com/docs/studio/mcp |
| Optional alternative | Official Claude Code plugin `roblox-studio` (https://github.com/Roblox/roblox-studio-agent-plugin; config + skills only). **Use one or the other**, never both — two registrations start two servers |

**Owner steps (one-time):**
1. In Studio: open *Assistant* → `…` → **Manage MCP Servers** (newer builds: Assistant *Settings → MCP Servers*) → turn on **Enable Studio as MCP server**. A green indicator shows connected clients.
2. Restart Claude Code in the repo (`claude`), then run `/mcp` — `Roblox_Studio` must show connected with tools.
3. Keep Studio open with the EggVerse development place.

Troubleshooting: "tools fetch failed / Request timed out" ⇒ the Studio toggle is off or Studio is not running; restart Studio and Claude Code; confirm the executable path.

## 3. Agent permissions & safety

- The MCP server is **local only** (stdio); it is never exposed on a network port.
- Studio warns: MCP clients can read and modify **any place you can open**, not only the open one. Agents act only on the EggVerse development place (verify place ID with `list_roblox_studios` before every write).
- Agents never: publish (`save_place` saves locally and does not publish — use only that), buy or insert paid assets, use Open Cloud scopes beyond read, touch other experiences, delete owner-created assets without approval, enable production DataStores, or request Roblox credentials.
- Claude Code permission prompts are not bypassed; destructive or outward-facing actions are confirmed with the owner.
- Tool results (scripts, console output, screenshots) are sent to the AI provider as conversation content — do not open places containing private data.

## 4. Source-of-truth boundaries

| Owner | Content | Rule |
|---|---|---|
| **Git + Rojo** | `src/` (shared, server, client), config, contracts, tests, docs | Edit files in the repo only; Rojo syncs to Studio |
| **Studio (via MCP or by hand)** | Workspace world, terrain, models, lighting, `ReplicatedStorage.Assets`, animations, place settings | Saved in the place file; never added to `default.project.json` |

**Never** edit Rojo-managed scripts with MCP `multi_edit` or in the Studio editor: Rojo overwrites them and Git diverges. MCP script tools are used **read-only** on synced code (`script_read`, `script_grep`) and freely on Studio-only throwaway scripts (e.g., `execute_luau` probes, which are not saved).

## 5. Rojo synchronization workflow

1. `rojo serve` in the repo (listens on `localhost:34872`, loopback only).
2. Studio → *Plugins → Rojo → Connect* (owner, once per Studio session; the Rojo plugin has no MCP interface).
3. Agent edits `src/` → Rojo pushes → agent verifies via `search_game_tree` / `inspect_instance` that `ReplicatedStorage.Shared`, `ServerScriptService.Server`, `StarterPlayer.StarterPlayerScripts.Client` match the repo.

## 6. Automated playtesting loop

1. `get_studio_state` → confirm Edit mode and correct `studio_id`.
2. `start_stop_play` (start) → wait for initialization.
3. `get_console_output` → compare against expected lines in [ROBLOX_STUDIO_INTEGRATION §4.2](ROBLOX_STUDIO_INTEGRATION.md#42-expected-output-on-play-f5); any `[ERROR]` fails the run.
4. `execute_luau` (datamodel `Server`/`Client`) for assertions, e.g. `ReplicatedStorage:GetAttribute("EggVerseServerReady")`, presence of `PlayerGui.EggVerseDevReadiness`.
5. `screen_capture` → visual check of the readiness indicator.
6. Fix issues **in the repo** → `scripts/check.sh` → Rojo syncs → repeat.
7. `start_stop_play` (stop). Record the results (date, Studio version, pass/fail) in PROJECT_STATUS.

Multiplayer: the MCP server has no dedicated multi-client tool; two-player tests use Studio *Test → Clients and Servers* (owner) with the checklist in ROBLOX_STUDIO_INTEGRATION §4.3, and agents read output where possible.

## 7. Runtime debugging

Use `get_console_output` and `execute_luau` probes (read-only queries first). Fix root causes in `src/`, add a Lune test when the bug is in pure logic, never patch synced scripts in Studio.

## 8. Asset generation

Studio MCP generation tools (`generate_mesh`, `generate_material`, `generate_procedural_model`, `generate_animation`, `search_asset`, `insert_asset`) may be used for **placeholder** assets in Studio. Rules: originality (no copyrighted designs), no models containing scripts, free assets only, follow [ASSET_PIPELINE](../06-architecture/ASSET_PIPELINE.md) naming and rig standards, list the generated asset in the commit/PR description. Generation requests run under the owner's Roblox account — ask before bulk generation.

## 9. Backup & recovery of Studio-managed content

- Before any agent-driven world change: `save_place` (local) and, for published dev places, rely on Roblox place version history.
- Local development place file: `places/EggVerse-dev.rbxl` (git-ignored; never committed; created 2026-12-15, saveable via MCP `save_place`) — reproducible baseline is `rojo build` + the latest saved place. Back it up outside the repo before large world changes.
- Reusable models are exported as `.rbxm` into `assets/` and committed.
- Not every Studio change is undoable via MCP — save first, change second.
- **Slice world rebuild (ADR-0011):** the Green Valley world is generated by `src/devtools/GreenValleyBuilder.luau`, which Rojo maps to `ServerStorage.EggVerseDevTools`. In **Edit** mode run
  `require(game.ServerStorage.EggVerseDevTools.GreenValleyBuilder:Clone()).build()` (command bar or MCP `execute_luau`). It returns a summary (Prompt 04 world): 375 parts, 5 egg spawns, 1 station, 1 interactable, 1 reward chest, 7 signs, ground y = 2. Then `save_place`. The build is idempotent and overwrites `Workspace.World.GreenValley` and the terrain in the play area.
- If the new `ServerStorage` mapping has not appeared in Studio (a running `rojo serve` does not always pick up a changed `default.project.json`), restart `rojo serve` and reconnect the plugin. The 2026-12-15 build instead served `src/devtools` on `127.0.0.1` with a temporary `python3 -m http.server` and ran it through `HttpService:GetAsync` + `loadstring` in `execute_luau` (Edit context). The code was still the Git copy, and the server was stopped afterwards.

- **Geometric seal test (after any change near P-01, Prompt 04):** in Edit, sample the z = −100 plane (x −89…89, y 3…59, 1-stud grid) with `workspace:GetPartBoundsInBox` (`RespectCanCollide = true`) plus `Terrain:ReadVoxels`. With the knot present there must be **0** open cells; with the knot excluded, the only open cells are the doorway (x −6…6, y 3…17). Then run physical attempts in Play (Humanoid `MoveTo` + `Jump` from the boulders, pillars and cliffs) and confirm the player never reaches z < −104.
- The 2026-12-15 Prompt 04 rebuild again used the temporary HTTP fallback, because the running `rojo serve` still had not picked up the `ServerStorage.EggVerseDevTools` mapping. **Owner:** restart `rojo serve` once so the documented `require(...)` path works.

## 10. Git workflow

Small commits with type prefixes; `scripts/check.sh` green before every commit; push to `origin/main` (owner's standing instruction); never commit secrets, place files or generated files.

## 11. Publishing restrictions

No publishing by agents. Publishing the development place to a **private** dev experience is an owner action; public publishing requires explicit owner approval and is out of scope before launch.

## 12. Known limitations

- MCP tools load only at Claude Code session start (restart after enabling).
- A Studio instance may get a new `studio_id` after a place closes — re-list before each session.
- No multi-client playtest tool; no MCP control of the Rojo plugin connection.
- Tool set varies by Studio version (README lists tools not on the docs page) — check `/mcp`.
- Studio runtime behaviour is not covered by CI; record manual/MCP results explicitly.
- `save_place` cannot do a first save of a never-saved place (returns *NeedsUserAction*); the owner saves once via *File → Save to File*. Since 2026-12-15 `places/EggVerse-dev.rbxl` exists and `save_place` writes it directly (`Saved` / `NotNeeded`).
- Several Studio windows may be open: always pick the `studio_id` whose `file` is `EggVerse-dev.rbxl`.
- Rojo live-sync probe: append a comment to a file in `src/`, check the Studio `Source`, then `git checkout` the file and re-check.
- `screen_capture` works during a playtest and shows the player viewport including ScreenGuis. In Edit mode it can return a blank viewport (3D not rendered) while the Studio window is in the background. CoreGui (ProximityPrompt UI, top bar) and BillboardGuis were not reliably visible in captures; verify those through state.
- `execute_luau` resets a client camera set to `Scriptable` back to `Custom` after the call, so for framed shots, set the camera and capture in quick succession or accept the follow camera.
- `character_navigation` can outlive its 120 s tool timeout and keep moving (and clicking) in the background; wait for it to finish before opening UI panels.
- ProximityPrompts are only shown when they are within `MaxActivationDistance` and in the camera's view; when testing prompts, walk toward the target rather than standing next to it facing away.
- Sync check recipe: hash every `LuaSourceContainer.Source` under the three Rojo roots with `execute_luau` (Edit) and compare with the same hash over `src/` — confirms Studio matches Git exactly.
- Testing a failure path: change the file in `src/`, let Rojo sync, playtest, then `git checkout` the file and re-verify the checksum; never edit the synced script in Studio.
- `scripts/check.sh` needs `~/.rokit/bin` on `PATH` (non-login shells may not have it).
- `execute_luau` in the **Server** context during Play runs in its own module environment: `require(ServerScriptService…PlayerDataService)` returns an **uninitialised** copy ("PlayerDataService not initialized"). Don't use it to grant test items; create state through real gameplay or Lune tests.
- `character_navigation` returns "Can not find a route" when the target is behind a closed personal barrier (e.g. a player teleported into the glade before solving P-01). That is expected and is itself evidence of the seal; reset the character to return to spawn.
