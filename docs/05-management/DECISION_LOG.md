# EggVerse — Decision Log

| Field | Value |
|---|---|
| Document ID | EV-MGT-002 |
| Version | 0.2.4 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-16 |

## 1. Purpose

Record significant design decisions, alternatives considered, and reasoning, so future changes are made deliberately.

## 2. Scope

Phase 1 and Phase 2 decisions. Status values: **Confirmed** (from brief) · **Proposed** (recommendation awaiting owner approval) · **Working assumption** (provisional, from the Phase 2 brief, awaiting owner review) · **Approved** · **Superseded**.

## 3. Decisions

| ID | Date | Decision | Alternatives considered | Reasoning | Status | Affects |
|---|---|---|---|---|---|---|
| D-001 | 2026-12-15 | **Hybrid egg ownership:** personal-instanced world eggs/nests/resources; shared Egg Storm goals; individual boss rewards | Fully shared; fully personal | Shared causes stealing/camping and harms young players; fully personal feels less social. Hybrid keeps fairness and adds shared moments | Proposed | EGG_SYSTEM, MULTIPLAYER_DESIGN |
| D-002 | 2026-12-15 | No paid randomized eggs or any paid random items | Paid eggs with disclosed odds | Brief requirement; ethical stance; young audience | Confirmed | EGG_SYSTEM, MONETIZATION |
| D-003 | 2026-12-15 | Coins are the only currency and are **never** sold; materials are non-currency and non-tradeable | Premium currency; sellable Coins | Keeps economy un-buyable; avoids obscured pricing | Proposed (Coins as primary: Confirmed) | GAME_ECONOMY |
| D-004 | 2026-12-15 | MVP uses 5 rarity tiers (Common–Legendary); Mythical & Secret deferred | All 7 tiers in MVP | 15 species can't meaningfully populate 7 tiers; saves rare tiers for new worlds | Proposed | EGG_SYSTEM |
| D-005 | 2026-12-15 | Visible Hatch Luck pity (Rare+ ≤ 10, Epic ≤ 50 standard hatches) + New Species Bias | Hidden pity; no pity | Transparency and fairness; limits RNG frustration | Proposed | EGG_SYSTEM |
| D-006 | 2026-12-15 | **Two-Solution Rule** for main-path obstacles | Single-element gates | Prevents RNG hard-blocking progression; supports player creativity | Proposed | CREATURE_SYSTEM, GREEN_VALLEY, QUESTS |
| D-007 | 2026-12-15 | Starter choice of 3 (Sproutling / Emberpup / Puddlet) | Random starter; single fixed starter | Early meaningful choice; ensures tutorial is deterministic | Proposed | QUESTS, CATALOG |
| D-008 | 2026-12-15 | Progression puzzle state is per-player; co-op puzzle P-16 shared | All shared; all personal | Prevents griefing/blocking while keeping some cooperation | Proposed | MULTIPLAYER, GREEN_VALLEY |
| D-009 | 2026-12-15 | Skins are universal material variations; cosmetics account-wide | Per-species bespoke skins | Scales across species cheaply; clear ownership | Proposed | COSMETIC_SYSTEM, ART |
| D-010 | 2026-12-15 | All 20 MVP cosmetics earnable through free play | Some MVP cosmetics Robux-only | Builds trust; paid cosmetics added separately later (OQ-001) | Proposed | COSMETIC_SYSTEM, MONETIZATION |
| D-011 | 2026-12-15 | 3 equip slots (L1 / L2 / L6) | 1, 2, 4–6 slots | Supports elemental problem-solving without cluttering mobile HUD; 36 followers max per server | Proposed | CREATURE_SYSTEM |
| D-012 | 2026-12-15 | Hatching is free and instant (no timers, no fee); renaming free | Incubation timers; coin hatch fee | Timers invite pay-to-skip pressure; fees punish collection | Proposed | EGG_SYSTEM, ECONOMY |
| D-013 | 2026-12-15 | Equal boss rewards above a participation threshold; no damage leaderboard | Contribution-ranked rewards | Fairness, supports helping play, reduces pressure | Proposed | MULTIPLAYER, QUESTS |
| D-014 | 2026-12-15 | Legendary (Verdantis) guaranteed at 14/14 species registered | Luck only; paid route | Deterministic route to every species | Proposed | EGG_SYSTEM, PROGRESSION |
| D-015 | 2026-12-15 | Level caps per stage 10 / 25 / 40; level does not reset on evolution | Reset levels per stage | Simpler mental model; evolution is a clear milestone | Proposed | CREATURE_SYSTEM, EVOLUTION |
| D-016 | 2026-12-15 | Three attributes: Power / Agility / Spirit | HP/Attack/Defense combat stats | No combat outside boss; attributes map to exploration (cooldown, duration) and boss damage | Proposed | CREATURE_SYSTEM |
| D-017 | 2026-12-15 | Duplicates: player chooses Keep or Convert; optional auto-convert by rarity | Auto-merge; forced release | Player agency; resources from duplicates fund evolution | Proposed | EGG_SYSTEM |
| D-018 | 2026-12-15 | No PvP; creatures non-colliding with players | Opt-in PvP | Audience & pillar 6 | Proposed (PvP ranked exclusion: Confirmed) | MULTIPLAYER |
| D-019 | 2026-12-15 | No idle/AFK rewards | Idle income | Pillar 3 (active exploration) and anti-bot | Proposed | CORE_GAMEPLAY, ECONOMY |
| D-020 | 2026-12-15 | Single source of truth per data domain (see README) | Repeat numbers across docs | Avoids drift and conflicts | Proposed | All |
| D-021 | 2026-12-15 | Daily boss first-clear bonus & Field Tasks, **no** streak systems or login calendars | Login streak calendar | Avoids manipulative retention | Proposed | QUESTS, PROGRESSION |

### 3.1 Phase 2 working assumptions (provisional — owner review required, **not** confirmed approvals)

Status **Working assumption** = recorded from the Prompt 02 brief so architecture can proceed; the owner may change any of them.

| ID | Date | Decision | Alternatives considered | Reasoning | Status | Affects |
|---|---|---|---|---|---|---|
| D-022 | 2026-12-15 | Team: one primary developer assisted by AI coding agents | Small team | Drives small explicit codebase, strong automated checks | Working assumption | All engineering |
| D-023 | 2026-12-15 | Milestone-based timeline, no fixed release date; vertical slice milestone before full MVP | Fixed date | Quality over date; reduces risk | Working assumption | MVP_SCOPE, ROADMAP |
| D-024 | 2026-12-15 | Reusable modular models and original placeholder assets | Bespoke final art from the start | Lets gameplay proceed before art; scales species | Working assumption | ASSET_PIPELINE, ART_DIRECTION |
| D-025 | 2026-12-15 | English launch; all text externalized and localization-ready | Multi-language launch | Lower scope; no rework later | Working assumption | CLIENT_ARCHITECTURE (resolves OQ-009 for MVP) |
| D-026 | 2026-12-15 | Roblox-native analytics only, minimal data collection | External analytics | Privacy, no backend, young audience | Working assumption | SECURITY, LIVE_OPERATIONS (resolves OQ-015) |
| D-027 | 2026-12-15 | One Roblox Place for the MVP; additional Places for future worlds only if justified | Place per world/zone | Simplicity, social density | Working assumption | WORLD_ARCHITECTURE, ADR-0006 (resolves OQ-020) |
| D-028 | 2026-12-15 | Fully free initial MVP; optional paid cosmetics possibly later | Paid cosmetics at launch | Focus on core loop; trust | Working assumption | MONETIZATION (resolves OQ-001 for MVP) |
| D-029 | 2026-12-15 | 12 players per server, subject to performance testing | 8 / 20 | Matches Phase 1 multiplayer design | Working assumption | PERFORMANCE_STRATEGY (resolves OQ-007 provisionally) |
| D-030 | 2026-12-15 | No custom external backend for the MVP | Custom web backend/DB | Cost, security, scope | Working assumption | SYSTEM_ARCHITECTURE |

### 3.2 Phase 2 technical decisions (Proposed; details in ADRs)

| ID | Date | Decision | Alternatives considered | Reasoning | Status | Affects |
|---|---|---|---|---|---|---|
| D-031 | 2026-12-15 | Environment isolation: Studio uses in-memory data by default; `studio`/`dev`/`prod` DataStore scopes; production only for listed PlaceIds | Single scope | Never touch production data from Studio | Proposed | ADR-0007, DATA_PERSISTENCE |
| D-032 | 2026-12-15 | Egg inventory stored as counts per egg type (supersedes EGG_SYSTEM §8.1 "stored individually") | Individual egg records | No per-egg properties in MVP | Proposed | ADR-0005, EGG_SYSTEM, DATA_MODEL |
| D-033 | 2026-12-15 | Toolchain Rojo + Rokit; no framework; native DataStore adapter (ProfileStore fallback); guarded RemoteFunctions; Lune CI tests; strict typing | Knit, ProfileStore, Studio-only tests | See ADR-0001…0004, 0008…0010 | Proposed | Engineering |
| D-034 | 2026-12-15 | Add a **vertical slice** milestone (M0.5) before full MVP, keeping the full MVP scope | Cut MVP scope | Validates tech and fun early | Proposed | MVP_SCOPE, VERTICAL_SLICE_PLAN |

### 3.3 Prompt 03 — vertical slice implementation decisions (Proposed; owner review required)

| ID | Date | Decision | Alternatives considered | Reasoning | Status | Affects |
|---|---|---|---|---|---|---|
| D-035 | 2026-12-15 | Slice override: the Meadow Egg pool is the **3 starters only** (all Common, weight 100) via `Eggs.verticalSlice`; new-species bias 2:1 | Full Meadow pool (Breezle etc.) | Every hatch is a starter that solves P-01; ContentValidator enforces that each override species solves every `requiresAllStarters` puzzle (no random blocker) | Proposed | EGG_SYSTEM, ContentValidator |
| D-036 | 2026-12-15 | Slice `maxEquipped = 1`; equipping another creature swaps | Several followers | Slice scope (one follower) | Proposed | CREATURE_SYSTEM |
| D-037 | 2026-12-15 | P-01 reward chest (`RWD-P01`) gives **100 Coins + Leaf Swirl aura (CSM-011)**, claimable once per profile | Catalog unlock "Evolve 3 to Adult" | Evolution is out of slice scope; gives the slice its one cosmetic | Proposed | COSMETIC_SYSTEM, GAME_ECONOMY |
| D-038 | 2026-12-15 | The first starter comes from **hatching the first Meadow Egg** (no separate starter-choice screen) | Starter-choice UI (VERTICAL_SLICE_PLAN §2) | Prompt 03 defines the loop as collect → hatch → equip; less UI | Proposed | VERTICAL_SLICE_PLAN, PLAYER_JOURNEY |
| D-039 | 2026-12-15 | State sync: the server pushes the **full `PlayerState` projection** (debounced) on every change, and clients can pull `RequestSnapshot`; personal egg spawns use `PersonalWorldSync` | Fine-grained `StateDelta` events | Small state in the slice; simpler and self-healing; revisit for the MVP | Proposed | NETWORK_CONTRACTS |
| D-040 | 2026-12-15 | Mutating requests carry a client GUID `requestId`; per-player LRU **ReplayCache** (32) returns the cached response for a repeated id | Server-only idempotency keys | Safe client retries without double effects | Proposed | NETWORK_CONTRACTS, SECURITY_ARCHITECTURE |
| D-041 | 2026-12-15 | Single hatch only (`count` fixed at 1); re-using an ability on a solved puzzle returns `AlreadyClaimed` | Batch hatch | Slice scope | Proposed | EGG_SYSTEM, ABILITY_FRAMEWORK |
| D-042 | 2026-12-15 | Slice world built by the Git-tracked `GreenValleyBuilder` devtool (ServerStorage.EggVerseDevTools) | Hand-built world only in the place file | Recoverable world (ADR-0011) | Proposed | WORLD_ARCHITECTURE, AI_AGENT_WORKFLOW |
| D-043 | 2026-12-15 | Studio-only fault injection: ServerStorage attribute `EggVerseDevFailNextLoads = N` fails the next N storage calls (memory adapter, non-production only) | No runtime fault test | Verifies "kick, never default profile" in-engine | Proposed | DATA_PERSISTENCE |
| D-044 | 2026-12-15 | Terrain `Decoration` (tall grass) is off in Green Valley | Default decoration | Tall grass hid eggs and followers and clashes with the low-poly art direction | Proposed | ART_DIRECTION |

### 3.4 Prompt 04 — refinement and QA decisions (Proposed; owner review required)

| ID | Date | Decision | Alternatives considered | Reasoning | Status | Affects |
|---|---|---|---|---|---|---|
| D-045 | 2026-12-15 | Seal the reward glade **geometrically**: sheer 22-stud cliffs replace the climbable rock mounds; the knot fills a stone **KnotArch** doorway at full height; invisible walls flush with the arch pillars plus a cap wall above the arch. Reward eligibility stays server-side (`PrerequisiteNotMet`) | Kill-bricks; server teleport-back; taller invisible walls only | Natural-looking boundary; a sealed plane is testable (seal test). Physical access never granted rewards anyway | Proposed | GREEN_VALLEY, WORLD_ARCHITECTURE |
| D-046 | 2026-12-15 | HUD layout: **goal + toasts in a top-right guide column** (clear of chat), stats bottom-left, actions bottom-right with device-specific key caps; UI split into tokens/components/view models/panels/composer | Keep the top-left tutorial; adopt a UI framework | Fixes the chat overlap; prepares for a Figma design system; pure view models are Lune-testable | Proposed | UI_UX_REQUIREMENTS, UI_ARCHITECTURE |
| D-047 | 2026-12-15 | Placeholder SFX use **Roblox built-in engine sounds** only, until original audio is commissioned | Creator Store audio | Store uploads could not be verified as authorised (several were ripped) | Proposed | ASSET_PIPELINE §7 |
| D-048 | 2026-12-15 | `AssetManifest` maps content ids to models/sounds; `source = Imported` swaps a procedural model for a Studio-managed Blender model with Root/attachment conventions | Hard-coded model names in controllers | Blender models drop in without gameplay changes | Proposed | ASSET_PIPELINE §8 |
| D-049 | 2026-12-15 | Signboards are rendered by a client `SignController` from the `SignKey` attribute (localized SurfaceGuis on both faces) | Text baked into the place | Root cause of blank signs: no code rendered `EV_Sign`; keys keep localization working | Proposed | WORLD_ARCHITECTURE |
| D-050 | 2026-12-15 | Lighting toned down: Brightness 2.2, no Atmosphere glare, Glass instead of Neon on crystals/lanterns, Bloom capped | Keep Neon glow | Owner observation "excessive brightness"; eggs must not be confused with glowing decor | Proposed | ART_DIRECTION |

### 3.5 Prompt 05 — art direction, brand and design system (Proposed; owner review required)

No gameplay, economy, content or Studio-world values were changed by these decisions. Each one is a recommendation until the owner approves it.

| ID | Date | Decision | Alternatives considered | Reasoning | Status | Affects |
|---|---|---|---|---|---|---|
| D-051 | 2026-12-15 | Brand mark: Concept **B "Hatch Orbit"** (hatching Meadow Egg + sprout inside an amber orbit ring) with the Fredoka "EggVerse" wordmark | A "World Egg" (busy at small sizes); C "Shell Wordmark" (no standalone icon) | Readable at 32 px; ties the brand to the first in-game egg; the orbit carries the "verse" idea | Proposed | BRAND_GUIDELINES |
| D-052 | 2026-12-15 | `design/tokens/eggverse.tokens.json` (W3C DTCG) is the single source for colour, type, spacing, motion; the provisional palette is refined with 100–950 ramps; Purple is renamed **Mystic**; white text sits only on forest.600 | Keep the 9 flat colours; hand-maintain `Theme.luau` | Measured contrast: forest.500 + white = 4.14 (fails AA), so 600 is used (5.24). One file feeds SVG, a future Figma file and a generated Theme; checked by `DesignTokens.spec` | Proposed | UI_DESIGN_SYSTEM, Theme.luau (future) |
| D-053 | 2026-12-15 | Typography: **Fredoka** (display, 600) + **Nunito** (body, 700/900), both SIL OFL 1.1; Roblox mapping FredokaOne + Nunito families | Fredoka One only (current); paid fonts | Free for commercial use, already built into Roblox, and body text becomes more legible at 18–20 px | Proposed | BRAND_GUIDELINES, UI_DESIGN_SYSTEM |
| D-054 | 2026-12-15 | UI style: **cream panels** for menus + **deep-forest HUD chips** over the world | Keep dark slate (#1B2635) everywhere; cream everywhere | Restores ART_DIRECTION §7 for menus; dark chips stay readable over bright grass and sky | Proposed | UI_DESIGN_SYSTEM, ART_DIRECTION |
| D-055 | 2026-12-15 | Rarity is always shown as a **shape + label** (circle, rounded square, diamond, hexagon, star); elements always as **icon + label** | Colour or text only | UX-R "never colour alone"; the slice today shows rarity as text only | Proposed | UI_DESIGN_SYSTEM |
| D-056 | 2026-12-15 | Unified creature attachment set: `RootAttachment`, `HeadAttachment`, `OverheadAttachment`, `BackAttachment`, `MouthAttachment`, `TrailAttachment0/1`; live names `Aura`/`Overhead`/`Mouth` kept as aliases during migration | Keep the three diverging sets (ART_DIRECTION, ASSET_PIPELINE §3, AssetManifest) | One naming set is needed before any Blender rig work | Proposed | CREATURE_ART_GUIDE, ASSET_PIPELINE, AssetManifest (future code change) |
| D-057 | 2026-12-15 | Responsive model: 1280×720 logical reference + `UIScale` clamp(0.75–1.6); **compact** breakpoint (< 900 logical) with touch-first sizes; phone HUD moves currency to the top row | One scale for all devices | The thumbstick owns the bottom-left on phones; touch targets must stay ≥ 44 pt | Proposed | UI_DESIGN_SYSTEM, UI_SCREEN_SPECIFICATIONS |
| D-058 | 2026-12-15 | (Observation) Gamepad ButtonX is used for both the ability and ProximityPrompt interact (hold). Proposal: move the ability to RB | Keep X for both | Hold-versus-tap prevents misfires today; RB frees X. **No code changed** | Proposed | InputController (future), UI_SCREEN_SPECIFICATIONS §13 |
| D-059 | 2026-12-15 | Align the slice Bramble Knot to ART_DIRECTION's **purple thorns** (#7D4E8C / #CFC2F2) | Change ART_DIRECTION to the slice's brown/red | Purple is a unique obstacle colour that no plant uses, so it reads at range. **No Studio change made** | Proposed | ENVIRONMENT_ART_GUIDE, GreenValleyBuilder (future) |
| D-060 | 2026-12-15 | Figma unavailable (connector disconnected): design delivered as token-generated editable SVG + PNG previews + an HTML click-through prototype; Figma page plan 00–16 documented for later | Wait for Figma; hand-draw static images | Keeps work reviewable and versioned; no Figma URL is claimed | Proposed | FIGMA_HANDOFF, design/ |
| D-061 | 2026-12-15 | Future progression UI (evolution, index, map) uses **only documented** values and materials (Coins, Evolution Essence, Glimmer Stone; EVOLUTION_SYSTEM §4, PLAYER_PROGRESSION §5, WORLD_DESIGN §4). No new currencies; locked content shows requirements, never Robux | Placeholder currencies or prices | Prompt 05 constraint; honest UI | Proposed | UI_SCREEN_SPECIFICATIONS |

### 3.6 Prompt 06 — Blender setup and asset pipeline (Proposed; owner review required)

Gameplay, economy, content values and the Studio world are unchanged. All `AssetManifest` entries remain `Procedural`.

| ID | Date | Decision | Alternatives considered | Reasoning | Status | Affects |
|---|---|---|---|---|---|---|
| D-062 | 2026-12-15 | Pipeline lives in `assets/blender/` (manifests, scripts, materials, source, exports, textures, previews, reports, tests, rigs). Small binaries are tracked in Git **without LFS**; `.staging/` and `*.local.json` are ignored | `art/blender/` + `assets/models/` (BLENDER_PRODUCTION_PLAN v0.1); Git LFS; keep sources outside Git | One home next to the existing `assets/` policy. Total tracked output ~4.9 MB, files ≤ 160 KB, so LFS adds cost and setup for no benefit | Proposed | assets/, .gitignore |
| D-063 | 2026-12-15 | Core pipeline = headless `blender -b --factory-startup --python` driven by `evtool.py` (stdlib Python). Blender MCP evaluated and **not installed** | Blender MCP add-on (local socket + arbitrary Python execution); interactive work only | Deterministic, reviewable and CI-friendly; no open port and no third-party add-on | Proposed | tooling |
| D-064 | 2026-12-15 | Units and axes: scene unit system None, 1 BU = 1 stud; model faces −Y; `roblox = (−x, z, y)`; base-centre pivot; FBX Forward Z / Up Y / FBX Unit Scale / no leaf bones (Roblox docs); GLB Y-up | Metric units with 0.01 scale; default FBX axes (−Z forward) | Matches the Roblox Blender guide; verified by round trip and a Studio EditableMesh check. **Importer check pending owner** | Proposed (partially verified) | exports, AssetManifest |
| D-065 | 2026-12-15 | One material + one palette atlas (flat 32-px cells, power of two, 128² for prototypes) per asset; families in `materials/library.json` | Multiple materials (Roblox allows one per mesh); vertex colours (importer support unverified); painted 512² textures now | Fits the flat art direction, survives mip-maps, ~1 KB textures; painted textures can replace the atlas later | Proposed | materials |
| D-066 | 2026-12-15 | Manifest schema v1 + validator with errors/warnings, staging → promote only on pass, SHA-256 of promoted files, approved assets need `--allow-approved`; Roblox ids `null` until an upload is recorded with `uploadedBy`/`uploadedOn` | Manual checklists; validation after export only | A failed generation cannot overwrite good files; ids are never invented | Proposed | pipeline, CI |
| D-067 | 2026-12-15 | Rig/animation conventions: unweighted `Root` at the origin, PascalCase bones with `_L/_R`, ≤ 4 influences, 30 fps, in-place clips, rotation/location keys only, every clip keys every animated bone, one clip per FBX | Root motion; scale keys; per-clip partial keys | Roblox requirements, and a pose-leak bug found on the prototype | Proposed | rigs |
| D-068 | 2026-12-15 | Attachment positions travel in the manifest (Roblox space); empties are not exported; the runtime creates missing attachments on `Root` from `AssetManifest.ATTACHMENT_OFFSETS` | Export empties and rely on importer conversion | Importer handling of empties is unverified; one source of truth, tested by `AssetPipeline.spec` | Proposed | AssetManifest, AssetResolver |
| D-069 | 2026-12-15 | Internal per-category budgets (creature-small 2,000 tris / 512² / 20 bones …) kept separate from Roblox platform limits (20,000 tris/mesh, 1024², 4 influences) | Platform limits only | Mobile-friendly targets that can be tightened per asset | Proposed | catalog, validator |
| D-070 | 2026-12-15 | `AssetResolver` shared by creatures **and eggs**; an imported egg keeps the procedural pivot (`Root.PivotOffset = heightStuds / 2`) | Change callers to a base pivot | Zero changes to EggController/HatchPanel; reversible by setting `source = "Procedural"` | Proposed | src/client/Art |
| D-071 | 2026-12-15 | **No upload performed.** Studio import (3D Importer or Open Cloud) creates permanent assets and requires explicit owner authorization; the agent verified only with runtime EditableMesh (not saved) | Upload calibration assets via Open Cloud | Prompt 06 forbids unauthorised uploads | Accepted (constraint) | ROBLOX_ASSET_IMPORT |

### 3.7 Prompt 06.1 — Roblox import acceptance (Proposed unless marked)

| ID | Date | Decision | Alternatives considered | Reasoning | Status | Affects |
|---|---|---|---|---|---|---|
| D-072 | 2026-12-15 | Standard FBX import settings: Studio 3D Importer, World Forward **Front**, World Up **Top**, Scale Unit **Stud**, Scale Factor **1**; Blender export unchanged (D-064) | GLB as the primary format; per-asset rotation fixes in Studio | Verified on DEV-CAL-001: exact size, facing and base pivot from the owner's import | Accepted for static FBX (verified); skinned FBX pending | ROBLOX_ASSET_IMPORT §3 |
| D-073 | 2026-12-15 | Manifests record importer-created ids as `roblox.meshAssetIds` / `textureAssetIds` (per mesh/texture), numeric strings with `uploadedBy` / `uploadedOn`, **read from the imported instances**; the validator enforces both | Only `modelAssetId`; keeping ids out of Git | The importer creates Mesh + Image assets, not a Model asset. Recording what exists (never invented) keeps provenance | Proposed | manifests, validator |
| D-074 | 2026-12-15 | Shipping templates must be uploaded assets (owner-authorised imports). `EditableMesh` rebuilds are a **verification tool only** (not saved with the place) | Generating meshes at runtime from data modules | Verified by save and reopen: only `rbxassetid://` content persists; EditableMesh has runtime budgets | Proposed | AssetResolver, import process |
| D-075 | 2026-12-15 | The owner's calibration import is kept in `ServerStorage.EggVerseDev.EVCalibration` (outside the playable world) as the import reference | Delete it | Cheap reference for later importer checks; not replicated to clients | Proposed | Studio place |

### 3.8 Prompt 06.2 — imported assets in gameplay (Proposed)

| ID | Date | Decision | Alternatives considered | Reasoning | Status | Affects |
|---|---|---|---|---|---|---|
| D-076 | 2026-12-15 | CRT-001 and EGG-MEADOW switch to `Imported`. Templates are packaged in Studio (`ReplicatedStorage.EggVerseAssets`, Root at the base, pivot at the origin); the procedural builders remain the fallback | Keep procedural until final art | The owner imported both prototypes; reversible with one line per entry | Proposed | AssetManifest, place file |
| D-077 | 2026-12-15 | Viewport auto-framing only for imported models (bounding sphere of visible parts, keeping the camera direction); hand-tuned procedural framing unchanged | Auto-frame everything | Fixes the cropped imported egg without changing approved procedural visuals | Proposed | HatchPanel, Components |
| D-078 | 2026-12-15 | `CreatureAnimator`: one client module plays manifest clips (Idle ↔ Walk cross-fade 0.2 s, reduced motion = Idle only) and is inert without clips; FollowerController drops its procedural bob/walk hop only when clips play | Per-controller animation code; Humanoid-based rigs | Single place for creature animation; fallback preserved | Proposed | FollowerController, HatchPanel |
| D-079 | 2026-12-15 | The aura orbit centres on `Root.Aura` | Hard-coded 1.2 × scale | One source for attachment positions (D-068); about 0.13 studs lower on procedural followers | Proposed | FollowerController |
| D-080 | 2026-12-16 | Animation sources are KeyframeSequence `.rbxm` files built reproducibly from the Blender GLB clips (`anim_rbxm`, Lune). The owner publishes them from Studio (Insert from File → Save to Roblox). Every id is verified by playback (length + motion) before it is recorded | Animation Editor FBX import (native dialog, not scriptable); Open Cloud upload (blocked: MCP token rejected, header too long) | Scriptable, diffable, byte-reproducible; caught a mislabelled duplicate upload | Proposed | Pipeline, CRT-001 manifest |
| D-081 | 2026-12-16 | Development continues in the owner's **private** experience 10788694227 (saved, never published by the agent); `places/EggVerse-dev.rbxl` stays as the local backup; Rojo unchanged | Local file only | Owner decision; animation assets must belong to the experience owner | Proposed | Workflow |

D-071 update: the owner performed the first upload (EVCalibration via the 3D Importer). The agent still has made **no** upload.

### 3.9 Prompt 07.1 — Sproutling production (owner approvals marked)

| ID | Date | Decision | Alternatives considered | Reasoning | Status | Affects |
|---|---|---|---|---|---|---|
| D-082 | 2026-12-16 | Concept **A "Sunny Bean"** is the official base Sproutling design. Concept B "Bloom Bud" is preserved as a possible future evolution; concept C "Eggshell Sprout" as a possible newborn look, hatch-reveal prop or cosmetic. Neither is implemented in this milestone | B or C as the base | Matches the approved 2D sheet; clearest 64 px read; fits the existing skeleton | **Approved (owner, 2026-12-16)** | SPROUTLING_PRODUCTION_CONCEPTS, CRT-001_S1 |
| D-083 | 2026-12-16 | The production model is a new **revision 0.2.0 of `CRT-001_S1`** (same asset id, new mesh and texture ids). Revision 0.1.0 files are archived under `prototype/` folders. In Studio the current template is kept as `SproutlingPrototype` until production acceptance | New asset id; overwrite the prototype | Owner instruction; keeps the fallback and the history | **Approved (owner, 2026-12-16)** | manifest, exports, Studio templates |
| D-084 | 2026-12-16 | Production creatures use **one painted 512² albedo atlas** with a designed UV layout, painted from 3D functions by UV rasterisation (`evblend/paint.py`). The flat palette atlas (D-065) stays the default for prototypes and props | Cycles texture baking; hand painting; the palette atlas | Owner approved one 512² atlas for Sproutling. Deterministic, seam-safe (island dilation), no external tools | Approved for CRT-001_S1 (owner); Proposed as the general rule | evblend, CREATURE_ART_GUIDE |
| D-085 | 2026-12-16 | New clips are **one-shots**: Hatch 1.6 s, Ability (Vine Call) 0.8 s with a `Cast` KeyframeMarker at frame 12 (VFX timing), Celebrate 0.6 s. All are non-looping, Action priority, start or end at rest, and are keyed on the existing 10 bones. Reduced motion skips them at runtime. Pipeline slot `Hatch` added | New bones for secondary motion; looping clips | No skeleton change, so the published Idle/Walk stay valid. Lengths follow CREATURE_ART_GUIDE §6 | Proposed | conventions, manifest, CreatureAnimator (future) |
| D-086 | 2026-12-16 | The Sproutling skeleton and the published Idle/Walk keys live in `generators/sproutling_rig.py`, shared by every revision. The manifest records SHA-256 of the published `.rbxm` sources and a test fails if they drift. 0.2.0 rebuilds them byte-identically | Copy keys per revision | Prevents silently invalidating live animation ids | Proposed | generators, tests |

**D-069 update (owner, 2026-12-16): Approved exception.** `CRT-001_S1` (Sproutling) may use up to **4,000 triangles** as a hero creature. It still uses one mesh, one material, one 512² texture, the 10-bone skeleton and ≤ 4 influences, and should use fewer triangles where quality allows (0.2.0 uses 3,368). The 2,000-triangle `creature-small` default is **unchanged for every other creature** until performance testing justifies more exceptions. Recorded in the manifest `budget` block (`decision`, `approvedBy`, `approvedOn`); the validator now rejects any above-default budget without these fields (`budget.exception`). D-069 itself remains Proposed.

**Conventions used for Sproutling production (owner instruction, 2026-12-16).** The owner asked to proceed with the summarized conventions of D-056 (attachments), D-064 (axes/pivot/units), D-065 (one material), D-067 (rig/animation), D-078 (CreatureAnimator) and D-080 (animation route). They were followed; **their status stays Proposed**. Commitments in the full entries beyond those summaries, reported separately:
- **D-056**:
  - the live names `Aura`/`Overhead`/`Mouth` stay as aliases during a migration that is a future AssetManifest code change.
  - The production model keeps all seven attachment positions unchanged. `MouthAttachment` (Roblox 0, 1.3, −1.1) sits about 0.3 studs in front of the production face, as it sat 0.5 studs in front of the prototype face. It is unchanged because changing it needs approval.
- **D-064**:
  - also fixes GLB Y-up export and the exact FBX exporter settings (Forward Z, Up Y, FBX Unit Scale, no leaf bones); both are used unchanged.
  - Its "importer check pending owner" note was satisfied in 06.1.
- **D-065**: specifies a **flat-cell palette atlas** (128² for prototypes). Sproutling 0.2.0 instead uses a painted 512² atlas, per the owner's "one 512×512 texture atlas" instruction (recorded as D-084).
- **D-067**:
  - also requires every clip to key every animated bone, one clip per FBX, rotation/location keys only, in-place clips, and an unweighted Root.
  - All five clips follow this: the Celebrate hop is vertical and in place.
- **D-078**: plays only Idle ↔ Walk today (reduced motion = Idle only). Playing Hatch/Ability/Celebrate needs a runtime extension after the owner approves the model and publishes the clips (checklist §4).
- **D-080**: requires every new id to be verified by playback before it is recorded. This applies to the three new clips.

## 4. Cross-references

[OPEN_QUESTIONS](OPEN_QUESTIONS.md) · [RISK_REGISTER](RISK_REGISTER.md) · [PROJECT_STATUS](PROJECT_STATUS.md)

## 5. Assumptions

- Decisions marked *Proposed* are recommendations until the owner approves them in review.

## 6. Open questions

- Owner to mark each Proposed decision Approved / changed.
