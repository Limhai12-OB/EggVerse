# EggVerse — Client Architecture

| Field | Value |
|---|---|
| Document ID | EV-ARC-002 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Define the client: controllers, presentation responsibilities, UI composition, localization, accessibility and settings — within the rule that the client never decides authoritative outcomes.

## 2. Scope

`src/client` (StarterPlayerScripts). Implemented today: bootstrap, `ConnectionController`, `ReadinessController`, dev readiness indicator.

## 3. Bootstrap (implemented)

`Main.client.luau`: waits for `game.Loaded` (so `ReplicatedStorage.Shared` is fully replicated), resolves the environment, builds the context `{ logger, config, environment, localizer, get }`, and runs the same `Lifecycle` as the server.

## 4. Client responsibilities [C]

| Allowed | Forbidden |
|---|---|
| Read input, render UI/VFX/audio, animate followers, predict cosmetic feedback, send requests, display server results | Deciding currency, rewards, egg outcomes, ownership, progression, cooldown completion, or puzzle completion |

Any client-side prediction is **cosmetic only** and is reconciled when the server answers.

## 5. Controllers

| Controller | Responsibility | Talks to (server) | Status |
|---|---|---|---|
| ConnectionController | Readiness handshake with backoff; connection state signal | `Handshake` | ✅ Implemented |
| ReadinessController | Dev-only status badge (hidden in Production) | — | ✅ Implemented |
| InputController | Maps KB/M, touch, gamepad to actions (Interact, Ability 1–3, Menu); context-action priority | — | Designed |
| StateController | Holds the replicated player-state projection (snapshot + deltas); exposes signals | `ProfileSnapshot`, `StateDelta` | Designed |
| HudController | Coins, level/XP, ability hotbar with cooldown rings, quest tracker, minimap | state | Designed |
| EggInteractionController | Renders personal eggs from spawn tokens; hold-to-collect UX; requests collection | `RequestCollectEgg`, `PersonalWorldSync` | Designed |
| HatchingController | Hatchery UI, odds panel, Hatch Luck meter, plays reveal after server results | `RequestHatchEgg` | Designed |
| CreatureFollowerController | Spawns and animates follower models for **all** players locally from replicated equipped species; LOD | Player attributes | Designed |
| CreatureInventoryController | Inventory grid, detail panel, equip/favorite/convert/nickname | `RequestEquipCreature`, … | Designed |
| CosmeticController | Style Studio preview & equip; applies cosmetic visuals to followers | `RequestEquipCosmetic` | Designed |
| QuestController | Tracker, log, waypoints | `RequestClaimQuestReward` | Designed |
| WorldInteractionController | Ability targeting, context highlights, personal puzzle visuals, stations/NPC prompts | `RequestUseAbility`, `RequestWorldInteraction` | Designed |
| NotificationController | Toast queue (max 2 visible), inbox, priorities | `Notification` | Designed |
| SettingsController | Settings UI; persists via server; applies locally immediately | `RequestUpdateSettings` | Designed |
| AccessibilityController | Text scale, reduced motion, colorblind palettes, hold duration; exposes a read-only "a11y profile" to other controllers | settings | Designed |
| LocalizationController | Chooses locale (player's Roblox locale when translations exist; English otherwise); provides `Localizer` | — | Partially (Localizer implemented) |

## 6. Localization [WA-4]

- All player-facing text is referenced by **key** (`Shared/Localization/Strings.luau`); English is the source table.
- `Localizer:format(key, params)` supports `{name}` placeholders and falls back to English, then to the key.
- When translation starts, string tables are exported to a Roblox **LocalizationTable** so Roblox's translation tooling can be used; keys remain stable. Text must never be concatenated from fragments (word order differs by language).
- Error codes map to keys `error.<Code>`.

## 7. UI architecture [P]

**Implemented layering (Prompt 04):** see [UI_ARCHITECTURE](UI_ARCHITECTURE.md): theme tokens → components → pure view models → widgets/panels → HudController composition.

- Plain Roblox UI instances built by small UI modules (`src/client/UI/*`), one module per screen/component, each returning `{ mount, update, destroy }`. No UI framework is introduced until a screen's complexity justifies one (revisit at the vertical slice; candidates must be maintained, MIT-licensed, Wally-installable).
- Layout uses `UIScale` driven by the text-scale setting, `UIListLayout`/`UIGridLayout`, safe-area aware anchors (`ScreenGui.ScreenInsets`), minimum 44 pt touch targets.
- Gamepad: `GuiService.SelectedObject` navigation with explicit `NextSelection*` where automatic selection is wrong.

## 8. Accessibility & settings [C — Phase 1 UX]

Settings are stored server-side in the profile (`settings`) and applied locally the moment they change (optimistic, cosmetic), then confirmed. Reduced motion disables camera shake, flashes, parallax and long reveals; colorblind modes swap palettes while shapes/icons remain.

## 9. Cleanup discipline

Every controller/UI module tracks its connections and instances and disconnects/destroys them on teardown (character respawn, screen close). Use a small `Janitor`-style helper when the first screen needs it (not added yet).

## 10. Cross-references

[SYSTEM_ARCHITECTURE](SYSTEM_ARCHITECTURE.md) · [NETWORK_CONTRACTS](NETWORK_CONTRACTS.md) · [PERFORMANCE_STRATEGY](PERFORMANCE_STRATEGY.md) · [UI_UX_REQUIREMENTS](../03-experience/UI_UX_REQUIREMENTS.md)

## 11. Assumptions

- A-CLI-1: Followers rendered purely client-side are acceptable because they have no gameplay authority.

## 12. Open questions

- OQ-027: Adopt a UI library (e.g., a React-style library via Wally) at the vertical slice, or stay with plain instances?
