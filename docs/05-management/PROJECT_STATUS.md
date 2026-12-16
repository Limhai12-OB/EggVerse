# EggVerse — Project Status

| Field | Value |
|---|---|
| Document ID | EV-MGT-001 |
| Version | 0.5.4 |
| Status | Current |
| Last updated | 2026-12-16 |

## 1. Purpose

Record where the project stands, what was delivered, what was checked for consistency, and what happens next.

## 2. Scope

Project-level status across phases.

## 3. Current phase

| Item | Status |
|---|---|
| **Phase** | M0.8 — Professional 3D asset production: hero creature benchmark (Prompt 07.1) |
| **State** | ⏸ Prompt 07.1 at the **final production visual review gate** (§3.9): Sproutling revision 0.2.0 (concept A, 3,368 tris, one 512² painted atlas, unchanged 10-bone rig, 5 clips) built, validated and rendered. Nothing uploaded; runtime still uses revision 0.1.0. Waiting for owner approval; Prompt 07.2 not started |
| Phase 1 | ✅ Complete (design docs); corrections applied in Phase 2 (see §5.1) |
| Gameplay code | ✅ Vertical slice: Coins, personal egg spawns, single hatch (3 starters), equip + follower, Grow/Burn/Soak on P-01, reward once, Leaf Swirl aura, HUD and guided goals. **Not implemented:** evolution, quests, essence, batch hatching, other zones, monetization |
| Technical infrastructure | ✅ Rojo project, pinned toolchain (Rokit), bootstrap & lifecycle, logging, environment, typed contracts, readiness handshake, persistence primitives (in-memory), content data + validator, Lune tests, CI workflow |
| Final assets | None. Slice art is procedural code + the GreenValleyBuilder world (ADR-0011). Prompt 06 added **pipeline prototypes only** (calibration block, test Meadow Egg, simplified Sproutling), not final art and not imported |
| Foundation verification (Prompt 02.1) | ✅ Complete 2026-12-15 — §3.1 |
| Foundation acceptance (Prompt 02.2) | ✅ **Accepted for single-player / agent-verifiable scope 2026-12-15** — local place file `places/EggVerse-dev.rbxl`, MCP connection, live Rojo sync, MCP saving, playtests all pass (§3.2). ⏳ **Open: two-client multiplayer checks** (§3.2.1, owner) |
| Vertical slice (Prompt 03) | ✅ Implemented 2026-12-15 — §3.3; exit-criteria status in [VERTICAL_SLICE_PLAN §7](../07-engineering/VERTICAL_SLICE_PLAN.md#7-implementation-status-prompt-03-2026-12-15) |
| Refinement and QA (Prompt 04) | ✅ 2026-12-15 — §3.4 (bypass sealed, hatch/HUD/sign/egg fixes, 200 tests). ⏳ Multiplayer: owner checklist §3.4.6 |
| Art direction and design system (Prompt 05) | ✅ 2026-12-15 — §3.5 (brand, tokens, components, 26 screens/sheets, concept art, production docs, prototype A–E). ⚠ Figma not created (blocker in FIGMA_HANDOFF §1) |
| Blender pipeline (Prompt 06) | ✅ 2026-12-15 — §3.6 (Blender 5.3.0, `evtool.py`, validator, 3 prototype assets, AssetResolver, CI step). ⏳ 3D Importer calibration + uploads: owner ([ROBLOX_ASSET_IMPORT §4](../08-art-production/ROBLOX_ASSET_IMPORT.md#4-calibration-procedure-owner)) |
| Roblox import acceptance (Prompts 06.1–06.2) | ✅ Static, skinned and animation imports accepted ([ROBLOX_ASSET_IMPORT §5.3–§5.5](../08-art-production/ROBLOX_ASSET_IMPORT.md)). Optional GLB import not run |
| Hero creature production (Prompt 07.1) | ⏸ Concept A approved (D-082); production model ready for review ([SPROUTLING_PRODUCTION_REVIEW](../08-art-production/SPROUTLING_PRODUCTION_REVIEW.md)); import checklist ready ([SPROUTLING_PRODUCTION_IMPORT_CHECKLIST](../08-art-production/SPROUTLING_PRODUCTION_IMPORT_CHECKLIST.md)) |
| Next milestone | Owner approval of the production Sproutling → owner import (mesh, texture, 3 clips) → agent verification, runtime integration and acceptance. **Prompt 07.2 not started** |

### 3.1 Studio runtime verification (Prompt 02.1) — 2026-12-15

Run by Claude Code through the official Roblox Studio MCP server (`Roblox_Studio`), Studio **0.751.0.7511587**, macOS, `rojo serve` 7.7.1. Place: local unpublished place "EggVerse" (PlaceId 0), Workspace = Baseplate + SpawnLocation only. Procedure: [AI_AGENT_WORKFLOW §6](../07-engineering/AI_AGENT_WORKFLOW.md#6-automated-playtesting-loop).

| # | Check | Method | Result |
|---|---|---|---|
| V-1 | MCP connection | `list_roblox_studios` (reports mode + DataModels) | ✅ 1 instance, Edit mode |
| V-2 | Rojo sync matches Git | djb2 checksum of every `Source` in Studio vs. the files in `src/` | ✅ 37/37 scripts identical (class, length, hash) |
| V-3 | No stray scripts / data safety | Scan of Workspace, ReplicatedStorage, ServerScriptService, ServerStorage, StarterPlayer, StarterGui, ReplicatedFirst, Lighting; `EggVerseStudioDataStoreOptIn` | ✅ only Rojo-managed scripts; opt-in unset; `persistence=Memory` |
| V-4 | Boot output (§4.2) | `start_stop_play` + `get_console_output` | ✅ all 10 expected lines, in order, exactly once; no EggVerse `[ERROR]` |
| V-5 | Server state | `execute_luau` (Server) | ✅ `EggVerseServerReady=true`, `EggVerseEnvironment=Studio`, no `EggVerseBootError`, `EggVerseRemotes` = 1 RemoteFunction `Handshake` |
| V-6 | Client state + indicator | `execute_luau` (Client), `screen_capture` | ✅ one `EggVerseDevReadiness`; green badge "EggVerse 0.2.0 • Studio • server ready ✓" bottom-left |
| V-7 | Remote spam (§4.3 row 6) | 20 × `InvokeServer` | ✅ 5 × ok, then 15 × `RateLimited` (capacity 5, refill 0.5/s); ok again after refill; server stays ready |
| V-8 | Bad payloads (§4.3 row 7) | NaN, 999, string, extra key, nil | ✅ `InvalidPayload`, `ProtocolMismatch`, `InvalidPayload` ×3; rejections logged at DEBUG with reason |
| V-9 | Fail-closed boot | Temporary repo edit (Meadow Egg weights 101) → Rojo sync → play → revert | ✅ `[ERROR] Content validation problem=…`, `Boot failed …`, `EggVerseBootError` set, no remotes, red badge "connection failed (NotReady)"; reverted and re-verified green |
| V-10 | Repository checks after testing | `scripts/check.sh` | ✅ format, lint, strict typecheck, 107/107 tests, Rojo build |

Non-EggVerse output seen in every run (not failures): Studio's Assistant plugin notice "plugin version changed … restart Roblox Studio" (Studio auto-updated; restart Studio at the next convenient time), and `ContentId: rbxassetid://203785492 failed due to: Asset type does not match requested type` ×3 after character spawn — the ID is not referenced by any instance in the place, so it comes from loading the test avatar.

Not covered by MCP (owner): §4.3 rows 2–5 (two clients, client isolation, leave & rejoin) need *Test → Clients and Servers*. The place has never been saved (`save_place` needs a first manual *File → Save to File* as `places/EggVerse-dev.rbxl`); no world changes were made, so nothing was lost.

### 3.2 Final foundation acceptance (Prompt 02.2) — 2026-12-15

Studio **0.751.0.7511587**, instance `EggVerse-dev.rbxl` (local file, PlaceId 0, never published), `rojo serve` 7.7.1. Same method as §3.1.

| # | Check | Result |
|---|---|---|
| A-1 | Local place file | ✅ `places/EggVerse-dev.rbxl` exists (valid binary `<roblox!` header, ~119 KB); `*.rbxl` and `*.rbxl.lock` are git-ignored; nothing under `places/` is tracked |
| A-2 | MCP connection | ✅ `list_roblox_studios` shows the instance with `file: EggVerse-dev.rbxl`, Edit mode |
| A-3 | Place contents | ✅ 37/37 synced scripts byte-identical to `src/`; no other scripts; Workspace = Camera, Baseplate, Terrain, SpawnLocation; `EggVerseStudioDataStoreOptIn` unset |
| A-4 | Rojo live sync into this place | ✅ probe comment appended to `src/shared/Util/DeepFreeze.luau` appeared in Studio within ~3 s; `git checkout` revert synced back to the original checksum |
| A-5 | Saving through MCP | ✅ `save_place` → `Saved` to `/…/places/EggVerse-dev.rbxl` (file mtime updated); a second call → `NotNeeded` (no unsaved changes) |
| A-6 | Boot output (§4.2) | ✅ all expected lines in order, once; no EggVerse `[ERROR]`; Assistant-plugin notice from §3.1 gone after the Studio restart |
| A-7 | Server / client state | ✅ `EggVerseServerReady=true`, `Environment=Studio`, one `EggVerseRemotes` folder with only `Handshake`; one `EggVerseDevReadiness`; green badge (screenshot) |
| A-8 | Rate limit + validation | ✅ 5 ok → 15 `RateLimited`; NaN, ±inf, string, extra key → `InvalidPayload`; 999 → `ProtocolMismatch`; ok again after refill |
| A-9 | Player leave (server side) | ✅ `Player:Kick()` from the server: `PlayerRemoving` fires (rate-limit bucket `forget` path), 0 players left, server stays ready, remotes intact, no errors |
| A-10 | Edit-mode isolation | ✅ after stopping, the edit DataModel has no `EggVerseRemotes` and no readiness attributes — runtime state is never saved into the place |
| A-11 | Fail-closed boot | ✅ verified in §3.1 (V-9); code unchanged since |
| A-12 | Repository checks | ✅ `scripts/check.sh`: format, lint, strict typecheck, 107/107 tests, Rojo build |

#### 3.2.1 Remaining manual multiplayer checks (owner)

The Studio MCP server has no multi-client playtest tool, so these rows of [ROBLOX_STUDIO_INTEGRATION §4.3](../07-engineering/ROBLOX_STUDIO_INTEGRATION.md#43-two-player-smoke-test-test-tab--clients-and-servers--2-players--start) are **unresolved** and need *Test → Clients and Servers → 2 Players*:

| Row | Check | Why it needs two clients |
|---|---|---|
| 2 | Both clients' badges turn green; `Handshake complete attempt=1` in each | Per-client output windows |
| 3 | Exactly one `EggVerseRemotes.Handshake` with two players connected | Server with >1 player |
| 4 | Each client sees only its own `EggVerseDevReadiness` | Cross-client isolation |
| 5 | Close Player2, restart with 2 players: no errors, both ready | Real client disconnect + rejoin (A-9 covers only the server-side leave) |
| 6 (second half) | Player1 spamming does not rate-limit Player2 | Per-player buckets across two clients (covered by Lune tests, not yet observed at runtime) |

Housekeeping: a second Studio window still has the pre-rename place (`Place1.rbxl`, stale `places/Place1.rbxl.lock`). Close it without saving so that nothing writes a second copy; agents act only on `EggVerse-dev.rbxl`.

### 3.3 First playable vertical slice (Prompt 03) — 2026-12-15

Studio **0.751.0.7511587**, instance `EggVerse-dev.rbxl` (local, PlaceId 0, never published), `rojo serve` 7.7.1, persistence = **Memory** (no DataStore access).

#### 3.3.1 Automated checks

`scripts/check.sh` (CI parity): StyLua ✅ · Selene 0 errors / 0 warnings ✅ · luau-lsp strict typecheck ✅ · **176/176 Lune tests in 9 spec files** ✅ · Rojo build ✅. New specs: `Gameplay.spec` (22), `ProfileManager.spec` (20 — ProfileManager and DataStoreAdapter with a fake store), plus ReplayCache and replay tests in `Network.spec`.

#### 3.3.2 Studio playtests (Studio MCP, real keyboard/mouse input, single client)

| # | Check | Result |
|---|---|---|
| P-1 | Boot | ✅ expected lines (ROBLOX_STUDIO_INTEGRATION §4.2); `World registry built eggSpawns=5 interactables=1 problems=0`; 11 remotes; profile `Created` |
| P-2 | Collect egg (walk + hold E on the ProximityPrompt) | ✅ +1 egg, +5 Coins, egg removed only for this player, goal advanced |
| P-3 | Hatch at Hatchery (E → panel → click Hatch) | ✅ run 1: Sproutling; run 2: Emberpup "New species!"; odds shown 33/33/33 → 20/40/40 after a discovery, matching the server's math |
| P-4 | Equip (C → Creatures panel → Equip) | ✅ follower appears behind the player; ability button switches (Vine Call / Ember Snap); toast |
| P-5 | Ability on P-01 (Q) | ✅ Grow (run 1) and Burn (run 2) both cleared the Bramble Knot (Two-Solution Rule in-engine); personal dissolve; the player walked through the gap (barrier collision off for that player only); cooldown overlay |
| P-6 | Reward chest (E) | ✅ +100 Coins (5 → 105) and Leaf Swirl unlocked; lid opens; prompt disabled |
| P-7 | Aura (Creatures panel → Aura) | ✅ "Leaf Swirl equipped"; leaves orbit the follower and appear in the portrait; final goal "Great job!" |
| P-8 | Forged requests from the client (`execute_luau` → Remote) | ✅ chest again → `AlreadyClaimed`; ability with a fake creature → `NotFound`; hatch with no egg and far away → `OutOfRange`; `count=50` → `InvalidPayload`; fake spawn token → `NotFound` |
| P-9 | Forced load failure (`EggVerseDevFailNextLoads=10`) | ✅ 5 bounded attempts → `RequestFailed` → kicked with the localized message; requests during loading → `NotReady`; **no default profile created**. Test attribute removed afterwards |
| P-11 | Player leave (server `Kick`) | ✅ `Profile released` logged; lock freed |
| P-10 | World rebuild idempotency | ✅ 4 rebuilds, same summary each time (332 parts; tags 5/1/1/1/5); no duplicate tags |

Bugs found and fixed during playtesting: the Hatchery prompt was missing under StreamingEnabled (model streamed before its parts → Atomic streaming + retry on `DescendantAdded`); eggs and nests were half-buried (terrain surface is y = 2 after voxel rounding → the builder measures ground with a raycast); tall terrain grass hid eggs and followers (decoration off, D-044; followers 1.35×); the Hatchery prompt was hard to trigger beside the wide pedestal (max distance 16; the server allows 22); toasts were hidden behind panels; the goal label was out of order; the HUD stats overlapped the Roblox chat (moved to bottom-left); the ability button had two corner radii; the follower pill wasn't tinted by element.

Screenshots were captured through MCP `screen_capture` during the playtests (spawn/HUD, egg collect, hatch reveal, creatures panel, Bramble Knot before/after, chest reward, aura on the follower, meadow). They are not stored in the repository.

Non-EggVerse log line (unchanged since §3.1): `ContentId: rbxassetid://203785492 … Asset type does not match` ×3 at character spawn. Not referenced by the place; it comes from the test avatar.

#### 3.3.3 Not verified (honest gaps)

- **Real DataStore persistence** (leave → rejoin across server sessions, two-server lock hand-off at runtime): not run. No authorised dev DataStore test exists, and Studio stays on memory (ADR-0007). Covered only by Lune tests with an in-memory adapter and a fake store.
- Goal marker billboard and ProximityPrompt UI: confirmed through state (exist, enabled, positioned, projected on-screen) but **not visible in MCP captures**. Owner: confirm visually.
- Reduced motion, gamepad and touch input paths: implemented (`GuiService.ReducedMotionEnabled`, Input Action System bindings, UIButton bindings) but **not exercised** (MCP only sends keyboard/mouse). Phone/device test not done.
- Performance (12-player test), 15-minute session, join-to-snapshot timing: not measured.

#### 3.3.4 Owner manual multiplayer checklist (*Test → Clients and Servers → 2 Players*)

| # | Check | Expected |
|---|---|---|
| M-1 | Both clients load | Both badges green; HUD shows 0 Coins / 0/50 for each; one `Profile loaded … Created` per player |
| M-2 | Personal eggs | Player1 collecting an egg does **not** remove it for Player2; each sees 5 eggs of their own |
| M-3 | Personal puzzle | Player1 clearing the Bramble Knot leaves it **blocked** for Player2 (Player2 cannot walk through) |
| M-4 | Followers replicate | Each player sees the other's equipped creature following them, and its aura |
| M-5 | Reward once per player | Both players can claim the chest once each; a second claim gives the "already claimed" toast |
| M-6 | Rate limits per player | Spamming from Player1 never produces `RateLimited` for Player2 |
| M-7 | Leave / rejoin (same server) | Close Player2's window: `Profile released`/no errors on the server; Player1 is unaffected. (Data survives only within the same Studio server: memory adapter.) |
| M-8 | Stop the test | `Shutdown saves complete`, no `[ERROR]` |

Housekeeping: the old `Place1.rbxl` window was not touched by the agent.

### 3.4 Refinement, QA and multiplayer acceptance (Prompt 04) — 2026-12-15

Same Studio instance, place `places/EggVerse-dev.rbxl` (local, never published), persistence = **Memory**. The world was rebuilt from the Git-tracked GreenValleyBuilder (backup of the previous place kept outside the repo).

#### 3.4.1 Defects (owner observations + found in QA): root cause → fix

| # | Defect | Root cause | Fix | Regression evidence |
|---|---|---|---|---|
| D1 | Players could climb past the Bramble Knot | Barrier only 12 studs; terrain mounds beside it reached y ≈ 12; invisible walls started at x = ±8, leaving an edge gap | Sheer 22-stud cliffs, KnotArch doorway, full-height barrier, walls flush with the pillars + cap wall (D-045) | Seal test 0 holes (knot present) / only the doorway (knot excluded); 6 physical jump/climb attempts all blocked; teleport-loot → `PrerequisiteNotMet` |
| D2 | Signboards blank | No code rendered `EV_Sign`/`SignKey` at all | `SignController` renders localized text on front and back (D-049) | Screenshots: Welcome, Egg Meadow, Hatchery, Bramble Knot, Sprout Path, Reward Glade readable |
| D3 | Tutorial overlapped Roblox chat | Goal card top-left | Guide column top-right; HUD split into layers (D-046) | Screenshots P4_Spawn_After ff. |
| D4 | Key labels poorly placed | Plain text inside/below buttons | `keyCap` badges on the button corner; device-specific (`PreferredInput`), hidden on touch | Screenshots |
| D5 | Eggs = plain white spheres; decor confusable | Single ball model, glowing decor | Two-tone egg with zig-zag band and sprout, ground ring, bob + wobble; Neon decor → Glass (D-050) | Screenshots P4_Egg_Approach, hatch panel |
| D6 | Excessive brightness | Brightness, glare, Neon, bloom | Lighting tuned (D-050) | Screenshots |
| D7 | Repetitive trees, hatchery without identity | One tree recipe; small display egg | Oak/pine/birch + bush clusters; Hatchery statue, roof crown, pennants, name board | Screenshots |
| D8 | Objective marker without context | Bare diamond | Marker label "Hatchery · 3 m" etc.; goal text names the equipped ability ("use Splash Jet") | State check (billboards not visible in captures) |
| D9 | Hatch reveal spoiled by odds update | Odds/count re-rendered from the new state during the animation | Counts/odds frozen while pending/animating | Runtime: odds 33.3% during, 20/40/40 after reveal |
| D10 | Revealed creature shown from the back | Model rotated 180° in the stage | Faces the stage camera with a gentle sway | Screenshot P4_Hatch_Reveal_After |
| D11 | Empty hatch stage, duplicate Close button | Idle phase had no content | Idle shows the egg to be hatched; secondary button only after reveal | Screenshot P4_Hatch_Panel_Idle_After |
| D12 | Chest gave no feedback before solving | Prompt always "Open" | Prompt "Locked" + toast; no request sent | Runtime: ActionText "Locked", toast shown |
| D13 | Bag-full / errors silent | No client feedback | "Bag full" prompt text + toast; error toasts (red) via ToastQueue | `Client.spec` ToastQueue tests |
| D14 | Follower didn't turn | Position-only follow | Faces travel direction / owner's facing, smooth turn, snap on teleport | Visual in playtest |
| D15 | Ability highlight red ("danger") | Default Highlight fill | Gold fill | Code change only; P4_Knot_Before shows the old red fill, not re-captured after the fix |

#### 3.4.2 Automated checks

`scripts/check.sh`: StyLua ✅ · Selene 0/0 ✅ · luau-lsp strict ✅ · **200 Lune tests in 11 spec files** ✅ (baseline 176/9) · Rojo build ✅. New: `Integrity.spec` (10 — reward without solve, 10 repeated claims → 1, per-player isolation, foreign-creature ownership, double hatch with 1 egg, RNG failure mid-hatch leaves the egg, interleaved hatches, solved-unclaimed survives rejoin, unsolved stays unsolved, failed save keeps the profile dirty), `Client.spec` (13 — objectives and recovery, guidance per starter, HUD view model, hatch odds, toast stacking, asset manifest, localization key coverage).

#### 3.4.3 Studio runtime (Studio MCP, single client)

Real input = MCP keyboard/mouse/`character_navigation`; programmatic = `execute_luau`.

| # | Check | Kind | Result |
|---|---|---|---|
| R-1 | Boot: 9 client modules incl. SignController, no `[ERROR]` | log | ✅ |
| R-2 | Full first session from spawn: egg (E) → Hatchery (E, click Hatch) → reveal Puddlet → Equip from the reveal → Q on knot → chest (E) → C → Aura | real input | ✅ **130 s** spawn to "Great job!" (navigation tool walking speed; no forced waits) |
| R-3 | Physical bypass attempts (6 routes, MoveTo + Jump) | programmatic movement | ✅ all blocked (min z −97.5) |
| R-4 | Locked chest UX before solving (teleported into the glade) | real E + server call | ✅ "Locked", toast; server `PrerequisiteNotMet`, coins 0 |
| R-5 | Forged requests: loot out of range, fake creature for ability/equip, hatch with 0 eggs/far, fake egg token, same `requestId` twice | programmatic | ✅ `OutOfRange` · `NotFound` · `NotFound` · `OutOfRange` · `NotFound` · identical cached reply |
| R-6 | 20 rapid ability requests | programmatic | ✅ 6 `NotFound`, 14 `RateLimited`; server healthy |
| R-7 | Character reset after equip + reward | programmatic reset | ✅ follower back within 5 studs, HUD intact, goal unchanged |
| R-8 | Egg personal respawn | observed | ✅ reappeared after ≈ 90 s (config 90 s) with pop-in and ring |
| R-9 | Hatch panel after fixes (D9–D11) | real input | ✅ |
| R-10 | Audio API players ready (7 slots) | state | ✅ `IsReady = true` (not audible in captures) |

Abilities at runtime: **Splash Jet (Puddlet)** this session; Grow and Burn were verified in-engine in §3.3 (P-5). All three are covered by `Gameplay.spec` "every starter can solve the Bramble Knot".

Performance snapshot (single client, Studio, not representative): server Heartbeat avg 16.7 ms / worst 17.6 ms over 3 s; network ≈ 0.5 KB/s each way; client `HeartbeatTime` 0.42 ms, `PhysicsStepTime` 0.45 ms, `RenderCPUFrameTime` 4.7 ms. Client FPS measured 15 with Studio in the background (editor throttling); not a game measurement. **No 12-player test was run.** Code review: one Heartbeat for markers, follower and egg idle loops are per-model and cheap; cooldown RenderStepped only while cooling; panels re-render only when open; no per-frame remote traffic.

Screenshots (MCP `screen_capture`, not stored in the repo): P4_Baseline_Spawn (before: player on the rocks, old HUD), P4_Spawn_After, P4_Egg_Approach, P4_Egg_Collected, P4_Hatch_Panel_Idle, P4_Hatch_Animating, P4_Hatch_Reveal, P4_Equip_From_Reveal, P4_Knot_Before, P4_Knot_Cleared, P4_Chest_Reward, P4_Creatures_Aura, P4_Chest_Locked, P4_Hatch_Panel_Idle_After, P4_Hatch_Reveal_After.

#### 3.4.4 Persistence

Unchanged design (ADR-0007): **in-memory only** in Studio. Verified in Lune (fake store): load failure → kick (never a default profile), failed save stays dirty and retries, session lock, release on leave, migration, atomic `mutate` (draft discarded on error, including mid-hatch RNG failure). In Studio: profile `Created` per playtest, released on stop. **Real DataStore** (cross-server rejoin, lock hand-off, shutdown under load) is **not verified**: it needs an owner-authorised dev experience.

#### 3.4.5 Not verified (honest gaps)

- Live multiplayer (no multi-client MCP tool): §3.4.6.
- Gamepad, touch and reduced-motion paths: implemented, not exercised.
- Goal-marker billboard, ProximityPrompt UI, audio playback: verified through state only.
- Real DataStore; 12-player performance; a phone-sized screen.

#### 3.4.6 Owner multiplayer checklist (Studio → *Test* tab → *Clients and Servers* → **2 Players** → *Start*)

Run §3.3.4 M-1…M-8, then:

| # | Check | Expected |
|---|---|---|
| M-9 | Player1 clears the knot; Player2 tries to walk/jump through the doorway | Player2 is blocked; Player2's chest prompt says "Locked" |
| M-10 | Both hatch at the Hatchery at the same time | Each gets their own reveal; no shared panel state |
| M-11 | Player1's follower and aura seen by Player2; Player1 resets | Follower reappears for both windows |
| M-12 | Player2 closes the window during a hatch animation, rejoins | No errors; egg count and creatures consistent |
| M-13 | Signs and markers | Both clients see readable signs; each sees their own goal marker |

Record date, Studio version and pass/fail per row here. Until then multiplayer acceptance is **open**.

### 3.5 Art direction, brand and design system (Prompt 05) — 2026-12-15

**Delivered** (all Proposed; decisions D-051 … D-061):

| Area | Where |
|---|---|
| Brand: 3 logo concepts, selected Hatch Orbit, primary / secondary / icon / wordmark / mono, usage sheet | `design/brand/`, [BRAND_GUIDELINES](../03-experience/BRAND_GUIDELINES.md) |
| Tokens (DTCG), colour with measured contrast, typography, iconography and shapes | `design/tokens/`, `design/foundations/`, [UI_DESIGN_SYSTEM](../03-experience/UI_DESIGN_SYSTEM.md) |
| Components with 7 states, plus controller focus and touch | `design/components/` |
| Screens: HUD (new, established, puzzle, exploration, phone), creatures, eggs and hatching (storyboard, reduced motion), Style Studio, evolution, index, world map, tutorial and feedback, responsive, before/after | `design/screens/`, [UI_SCREEN_SPECIFICATIONS](../03-experience/UI_SCREEN_SPECIFICATIONS.md) |
| Click-through prototype, flows A–E | `design/prototype/index.html` |
| Concept art: Sproutling, Emberpup, Puddlet; eggs; Green Valley top-down + 2 views + kit; motion timing | `design/creatures/`, `eggs/`, `environment/`, `motion/` |
| Production docs | `docs/08-art-production/` (creature, egg, environment, animation and VFX guides; asset catalog; Blender plan) |
| Handoff and Roblox primitive mapping (no React Lua) | [FIGMA_HANDOFF](../03-experience/FIGMA_HANDOFF.md) |

**Checks:**
- `scripts/check.sh` passes: 211 tests, 0 failed. This includes the new `DesignTokens.spec`, which runs 11 tests on token validity, contrast, rarity shapes and Theme parity.
- No file in `src/` changed.
- The Studio world was not modified; only screen captures were taken during the owner's playtest.

**Not done / limitations:**
- **No Figma file.** The claude.ai Figma connector disconnected during the session. Owner setup steps are in FIGMA_HANDOFF §2.
- No 3D models, rigs, animations or uploads (out of scope).
- The redesign is not implemented in Roblox: the live UI still uses the dark-slate `Theme.luau`.
- The baseline Studio captures were not stored as files; the before/after sheet uses a labelled schematic.

**Outstanding engineering requirements (still open from Prompts 02–04):**
- live two-client multiplayer (§3.4.6);
- real DataStore;
- testing on a real mobile device;
- controller testing;
- 12-player performance.

### 3.6 Blender setup and automated 3D asset pipeline (Prompt 06) — 2026-12-15

**Delivered** (decisions D-062 … D-071, all Proposed):

| Area | Where |
|---|---|
| Blender 5.3.0 (arm64, bundled Python 3.13.13) found at the standard location; nothing installed; configurable discovery (`BLENDER_BIN` → PATH → Spotlight → standard paths) | [BLENDER_SETUP](../08-art-production/BLENDER_SETUP.md) |
| CLI `assets/blender/scripts/evtool.py`: doctor, list, build/render (staging → validate → promote), validate, clean, rebuild, test; exit codes 0/1/2/3/4; approved assets protected | [BLENDER_AGENT_WORKFLOW](../08-art-production/BLENDER_AGENT_WORKFLOW.md) |
| bpy library (scene, watertight geometry, palette-atlas material, rig, stats, render, export, round-trip re-import) and generators | `assets/blender/scripts/` |
| Manifest schema v1, validator (~70 check codes), JSON + Markdown reports, 28 Python tests, Lune `AssetPipeline.spec` (6 tests), CI step `scripts/check.sh assets` | [ASSET_VALIDATION](../08-art-production/ASSET_VALIDATION.md) |
| DEV-CAL-001 calibration block (4 × 3 × 2 studs, asymmetric): FBX + GLB round trip exact; Studio EditableMesh check (no upload) confirms the axis mapping | [ASSET_PIPELINE_BLENDER §4](../08-art-production/ASSET_PIPELINE_BLENDER.md#4-coordinate-system-and-units-verified) |
| EGG-MEADOW test egg: shell 384 + sprout 102 tris, 128² atlas, 2.2-stud shell, previews, FBX/GLB | `assets/blender/{source,exports,previews}/EGG-MEADOW` |
| CRT-001_S1 simplified Sproutling: 848 tris, 10 bones, ≤ 2 influences, Idle (61 f) + Walk (31 f) at 30 fps, 7 D-056 attachments, cosmetic-follow test, pose sheet | [RIGGING_ANIMATION_GUIDE](../08-art-production/RIGGING_ANIMATION_GUIDE.md) |
| Material library (12 families, 32 swatches), naming conventions, import guide | [MATERIAL_TEXTURE_GUIDE](../08-art-production/MATERIAL_TEXTURE_GUIDE.md), [ASSET_NAMING_CONVENTIONS](../08-art-production/ASSET_NAMING_CONVENTIONS.md), [ROBLOX_ASSET_IMPORT](../08-art-production/ROBLOX_ASSET_IMPORT.md) |
| Runtime: `src/client/Art/AssetResolver.luau` (Imported → procedural → placeholder for creatures **and eggs**), `AssetManifest.ATTACHMENT_OFFSETS`, `pipelineId` links | [ASSET_PIPELINE §8.1](../06-architecture/ASSET_PIPELINE.md) |

**Runtime verification (Studio MCP, EggVerse-dev.rbxl, 2026-12-15):**
- Rojo sync of `AssetResolver` confirmed.
- **Resolver test** in Edit mode with a temporary Part stand-in, then removed: the Imported path, the attachment creation and the procedural/missing/no-Root fallbacks all behaved as designed, with one warning per asset.
- **Calibration geometry** rebuilt with EditableMesh (no upload, then removed): 3.9 × 3 × 1.9 studs (letters omitted), mast +X, arrow −Z, faces correct.
- **Gameplay smoke playtest:** collect (GV-EGG-01, via the ProximityPrompt) → Hatchery panel (procedural egg) → hatch CRT-001 → equip → follower with Root + Aura/Overhead/Mouth.
- No EggVerse errors. Only the known test-avatar `rbxassetid://203785492` message appeared.
- The place was not saved because it had no intentional modifications.

**Not verified / owner actions:**
- Studio **3D Importer** behaviour (scale unit, yaw, embedded texture, bones) needs an owner import of DEV-CAL-001, which uploads a dev mesh.
- Rig and animation import into Roblox were not tested; runtime animation playback is not implemented.
- Blender MCP was evaluated and not installed.

**Checks:** `scripts/check.sh` passes: 217 Lune tests (13 spec files), 28 pipeline tests, static validation 3 assets / 0 errors / 0 warnings, Rojo build.

**Outstanding (unchanged):**
- Figma native deliverables;
- final visual approval;
- live multiplayer;
- real DataStore;
- mobile testing;
- controller testing;
- 12-player performance.

### 3.7 Roblox asset import and pipeline acceptance (Prompt 06.1) — 2026-12-15

Evidence: [ROBLOX_ASSET_IMPORT §2.1, §5](../08-art-production/ROBLOX_ASSET_IMPORT.md). Decisions D-072 … D-075.

| Area | Result | How |
|---|---|---|
| Owner's `EVCalibration.fbx` import | ✅ 4 × 3 × 2, mast +X, arrow −Z, cap up, base pivot, anchored, outward normals, atlas texture | Measured in Studio, and vertices read back from the uploaded mesh |
| Verified settings | Front / Top / Stud / 1 | Recorded in D-072 and the manifest `roblox.localImport` |
| GLB (calibration, egg, Sproutling) | ✅ Sizes and facing in engine; ⏳ importer not run | EditableMesh rebuild, no upload |
| Sproutling rig and clips in Roblox | ✅ 10 bones, skinning, Idle 2.0 s / Walk 1.0 s in an `Animator`, bone-attached cosmetic follows | EditableMesh bones + `RegisterAnimationClip`, no upload |
| Gameplay with Imported templates | ✅ fallback, egg look and collection, hatch reveal, equip, follow, ability, aura, reset; Idle on the follower via harness | Playtest; manifest flag temporarily flipped and reverted |
| Persistence | ✅ The owner's import survives save and reopen (cloud ids); EditableMesh models do not | `save_place` → `close_place` → `open_place` |

**Findings for Prompt 07:**
- the HatchPanel viewport crops the taller imported egg;
- the game does not play creature animations;
- the aura orbit ignores `Root.Aura`;
- `Model:GetBoundingBox` overstates the height of runtime-built models.

**Not verified:**
- 3D Importer handling of GLB, a two-mesh static FBX, a skinned FBX, and FBX animations;
- uploaded Animation assets.

The agent uploaded nothing. The importer-created ids (mesh `116643674730221`, image `131330768730271`) were read from your import. The calibration model was moved to `ServerStorage.EggVerseDev`. The place was saved locally and not published.

### 3.8 Imported assets in gameplay (Prompt 06.2) — 2026-12-15

Evidence: [ROBLOX_ASSET_IMPORT §5.3–§6.2](../08-art-production/ROBLOX_ASSET_IMPORT.md). Decisions D-076 … D-081. Completed 2026-12-16.

| Area | Result |
|---|---|
| Owner imports (3D Importer, FBX) | Meadow Egg (2 MeshParts) and Sproutling (skinned, 10 bones): sizes, facing, base pivots, textures, ids and ownership verified (creator type User; all load) |
| Skeleton and deformation | Bone hierarchy correct; `Bone.Transform` deforms the head, foot and leaf; a cosmetic on the Head bone follows it |
| Packaging | `ReplicatedStorage.EggVerseAssets.{Eggs.MeadowEgg, Creatures.Sproutling}`; `AssetManifest` CRT-001 and EGG-MEADOW now `Imported` |
| Code | `ViewportFraming` (imported egg and creature framing fixed), `CreatureAnimator` (Idle ↔ Walk, reduced motion, inert fallback), HatchPanel reveal in a `WorldModel`, aura on `Root.Aura` |
| Gameplay loop (playtest) | collect → hatch → equip → follow → ability → puzzle → reward → Leaf Swirl → reset, all on imported assets; no EggVerse errors |
| Persistence | Save → close → reopen: templates, bones, Animator and all ids intact |
| Animations | Idle `140125951536232` (2.0 s) and Walk `96425174223682` (1.0 s), owner-published, verified by playback on the imported skeleton; 0.2 s linear cross-fade; reduced motion = Idle; follower and hatch reveal animate in a playtest; survives character reset and save/reopen. Duplicate `75070291997757` unused |
| Tests | `scripts/check.sh`: 222 Lune tests in 14 spec files (new `ArtRuntime.spec`, 5 tests), 30 pipeline tests, validation 0/0, Rojo build |

**Not verified:**
- The in-game reduced-motion toggle was not exercised in a playtest (no in-game setting; it needs the owner's Roblox Reduced Motion setting). The same path was verified on the real controller and clips in Edit mode.
- Optional GLB import.
- Open Cloud uploads through Studio MCP fail ("x-api-key too long"), so the owner published the animations manually.

**Outstanding (unchanged):**
- Figma native deliverables;
- final visual approval;
- live multiplayer;
- real DataStore;
- mobile testing;
- controller testing;
- 12-player performance.

### 3.9 Sproutling production model (Prompt 07.1) — 2026-12-16

Evidence: [SPROUTLING_PRODUCTION_CONCEPTS](../08-art-production/SPROUTLING_PRODUCTION_CONCEPTS.md) (concepts, owner approved A) and [SPROUTLING_PRODUCTION_REVIEW](../08-art-production/SPROUTLING_PRODUCTION_REVIEW.md) (final visual review gate). Decisions D-082 … D-086 and the D-069 Sproutling exception.

| Area | Result |
|---|---|
| Concepts | Three rendered directions + prototype comparison; owner approved **A · Sunny Bean**; B and C preserved, not implemented |
| Production model | `CRT-001_S1` revision 0.2.0: 3,368 tris, 1 mesh, 1 material, 512² painted atlas with a designed UV layout, 10 closed parts, 1.68 × 2.45 × 1.64 studs |
| Rig and clips | Existing 10-bone skeleton unchanged; published Idle/Walk rebuilt **byte-identical** (hash-locked); new one-shot Hatch 1.6 s, Ability 0.8 s (`Cast` marker), Celebrate 0.6 s as `.rbxm` + FBX |
| Validation | `evtool.py build`: pass 0/0; `validate`: 3 assets 0/0; `test`: 33 OK |
| Prototype | Revision 0.1.0 archived under `prototype/` folders; still the live runtime model |
| Previews | `assets/blender/previews/CRT-001_S1/production/` (hero, views, wireframe, rig, atlas, comparisons, gameplay scale, animation sheets) |

**Not done (waiting for approval):** upload or import, runtime replacement, Studio playback on the production mesh, runtime one-shot clip playback.

## 4. Phase 1 deliverables

| Area | Document | ID | Status |
|---|---|---|---|
| Product | GAME_VISION | EV-PRD-001 | Draft v0.1.0 |
| Product | GAME_DESIGN_DOCUMENT | EV-PRD-002 | Draft v0.1.0 |
| Product | TARGET_AUDIENCE | EV-PRD-003 | Draft v0.1.0 |
| Product | MVP_SCOPE | EV-PRD-004 | Draft v0.1.0 |
| Product | FEATURE_ROADMAP | EV-PRD-005 | Draft v0.1.0 |
| Game design | CORE_GAMEPLAY | EV-GD-001 | Draft v0.1.0 |
| Game design | EGG_SYSTEM | EV-GD-002 | Draft v0.1.0 |
| Game design | CREATURE_SYSTEM | EV-GD-003 | Draft v0.1.0 |
| Game design | CREATURE_CATALOG | EV-GD-004 | Draft v0.1.0 |
| Game design | EVOLUTION_SYSTEM | EV-GD-005 | Draft v0.1.0 |
| Game design | COSMETIC_SYSTEM | EV-GD-006 | Draft v0.1.0 |
| Game design | WORLD_DESIGN | EV-GD-007 | Draft v0.1.0 |
| Game design | GREEN_VALLEY | EV-GD-008 | Draft v0.1.0 |
| Game design | PLAYER_PROGRESSION | EV-GD-009 | Draft v0.1.0 |
| Game design | GAME_ECONOMY | EV-GD-010 | Draft v0.1.0 |
| Game design | MULTIPLAYER_DESIGN | EV-GD-011 | Draft v0.1.0 |
| Game design | QUEST_AND_EVENT_SYSTEM | EV-GD-012 | Draft v0.1.0 |
| Experience | UI_UX_REQUIREMENTS | EV-UX-001 | Draft v0.1.0 |
| Experience | PLAYER_JOURNEY | EV-UX-002 | Draft v0.1.0 |
| Experience | ART_DIRECTION | EV-UX-003 | Draft v0.1.0 |
| Business | MONETIZATION_STRATEGY | EV-BIZ-001 | Draft v0.1.0 |
| Business | LIVE_OPERATIONS | EV-BIZ-002 | Draft v0.1.0 |
| Management | PROJECT_STATUS | EV-MGT-001 | Current |
| Management | DECISION_LOG | EV-MGT-002 | 21 decisions (2 confirmed, 19 proposed) |
| Management | RISK_REGISTER | EV-MGT-003 | 17 risks |
| Management | OPEN_QUESTIONS | EV-MGT-004 | 24 questions (4 × P1: OQ-007, OQ-009, OQ-015, OQ-020) — Phase 2 adds OQ-025…029 |

## 5. Consistency review (Phase 1 cross-check)

### 5.1 Checks performed

- Brief requirements vs. documents: every brief item (§§2–21) is mapped to a source document (see [README](../../README.md#documentation-index)).
- MVP counts: 1 world · 5 egg types · 15 species · 3 stages · 20 cosmetics · 1 currency · 10 quests · 1 boss · 12 players — all consistent across MVP_SCOPE, GDD and the source documents.
- Numerical cross-checks: quest reward totals (3,350 Coins / 6,000 PXP / 3,600 CXP); evolution totals (49,800 Coins / 709 Essence / 25 Glimmer Stones); coin cosmetic total (18,000); XP curve totals; egg pools vs. catalog egg sources (all 15 species obtainable from at least one repeatable free source; Verdantis also deterministic).
- Main-path obstacles vs. Two-Solution Rule: P-01, P-07, P-13–P-15, P-19, P-20 each have ≥ 2 solutions, at least one of which is a Common-rarity species or a starter.
- Internal links and section anchors validated by script.

### 5.2 Findings and resolutions

| # | Finding | Resolution |
|---|---|---|
| F-1 | Glimmer Stone sources in EVOLUTION_SYSTEM omitted the 12-species collection milestone | Added |
| F-2 | Species-count pace in EGG_SYSTEM (14 in week 1) differed from PLAYER_PROGRESSION (13–15) | Aligned to 13–15 |
| F-3 | Meadow Egg spawn zones omitted Whisperwood Hollow listed in GREEN_VALLEY | Added |
| F-4 | Keyboard hotkey conflict (Tab = inventory vs. menu hub) between CORE_GAMEPLAY and UI_UX | Tab = menu hub; G = eggs |
| F-5 | Equip slot unlock levels needed to match the first-15-minutes timeline | Set to L2 / L6 in all docs |
| F-6 | Ancient Conduit gates initially had two Uncommon-only solutions | Added Air windmill (Breezle, Common) and Earth crank (Mossback) |
| F-7 | Broken section anchors (headings with requirement tags) | Fixed |

### 5.3 Known tensions (accepted, flagged for review)

- **Crystal skin (CSM-002)** requires all 12 nests, which needs Rivertail (Rare) for N-05 — acceptable because it's an optional prestige cosmetic.
- **Quests vs. nest rewards:** Q-006 and the N-08 first discovery both grant a Glimmer Egg and a Glimmer Stone. This is intentional early generosity; it can be trimmed during tuning.
- **Boss Phase 3** benefits most from Electric/Ice; Tackle guarantees everyone can contribute, but players without those elements will clear more slowly.

### 5.1 Phase 2 corrections to Phase 1 documents

| Issue | Fix |
|---|---|
| PROJECT_STATUS counted 3 P1 questions; OPEN_QUESTIONS has 4 (OQ-007, 009, 015, 020) | Count corrected; OQ-009 marked P1 consistently |
| GDD said "6 stations/NPC hubs"; GREEN_VALLEY lists 8 stations & NPCs | GDD corrected to 8 |
| GAME_ECONOMY: achievements "≈ 4,000" Coins; actual sum of PLAYER_PROGRESSION rewards is 4,150 | Corrected; one-time Coins breakdown (≈ 11,450) added |
| EGG_SYSTEM §8.1: eggs "stored individually" | Changed to counts per type (ADR-0005 / D-032) |
| Working assumptions from Prompt 02 | Recorded as D-022…D-030 (provisional) and linked from OQ-001/007/009/010/015/020 |
| Vertical slice milestone | Added to MVP_SCOPE and FEATURE_ROADMAP (D-034), full MVP kept |

Re-verified with scripts (Phase 2): egg tier weights sum to 100 for every egg and variant; species attribute sums match rarity budgets (30/36/42/48/56); every egg pool references existing species of the matching rarity; quest prerequisites exist and are acyclic; quest totals 3,350 Coins / 6,000 PXP / 3,600 CXP; evolution totals 49,800 Coins / 709 Essence / 25 Glimmer Stones; coin cosmetics 18,000; steady-state income 1,745 Coins/h; Two-Solution Rule holds for all main-path puzzles; all Markdown links and anchors resolve.

## 6. MVP complexity validation summary

See [MVP_SCOPE §6](../01-product/MVP_SCOPE.md#6-complexity-validation). Conclusion: feasible if data persistence and the ability-verb framework come first, art uses a shared rig standard, and the flex list is used if needed. Top risks: art volume (R-001), mobile performance (R-006), ability/puzzle complexity (R-010).

## 7. Next steps (after owner review)

1. Owner reviews *Proposed* decisions and *Working assumptions* D-022…D-034 in the [DECISION_LOG](DECISION_LOG.md) and the [ADRs](../06-architecture/ADR/README.md).
2. Owner confirms or changes the P1 working assumptions (OQ-007, OQ-009, OQ-015, OQ-020).
3. Owner runs the two-client checks in §3.2.1 and records pass/fail there; closes the stale `Place1.rbxl` Studio window.
4. Start **M0.5 Vertical Slice**, beginning with PlayerDataService + DataStore adapter ([VERTICAL_SLICE_PLAN](../07-engineering/VERTICAL_SLICE_PLAN.md)).

## 8. Cross-references

[DECISION_LOG](DECISION_LOG.md) · [RISK_REGISTER](RISK_REGISTER.md) · [OPEN_QUESTIONS](OPEN_QUESTIONS.md) · [FEATURE_ROADMAP](../01-product/FEATURE_ROADMAP.md)

## 9. Assumptions

- All numbers are provisional until playtesting.

## 10. Open questions

- See [OPEN_QUESTIONS](OPEN_QUESTIONS.md); P1 items now carry working assumptions that let Phase 2 proceed, pending owner confirmation.
