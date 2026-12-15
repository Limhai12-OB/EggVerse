# UI Architecture (vertical slice)

> Status: Implemented (Prompt 04, 2026-12-15) · Owner: Engineering · Related: [CLIENT_ARCHITECTURE §7](CLIENT_ARCHITECTURE.md#7-ui-architecture-p), [UI_UX_REQUIREMENTS](../03-experience/UI_UX_REQUIREMENTS.md), D-046

## 1. Purpose

Describes how the slice HUD is split into replaceable layers, so that a later Figma-based design system can change the look in one place without touching controllers or server code.

## 2. Layers

| Layer | Module (`src/client/…`) | Responsibility | Roblox APIs at load |
|---|---|---|---|
| Theme tokens | `UI/Theme.luau` | Colours, fonts, `Theme.text` sizes, `spacing`, `radius`, `touch` (44 / 56 px minimum), `z` (hud 1 · panel 10 · guide 20 · toast 21) | Colour/Font only |
| Components | `UI/Components.luau` | `statPill`, `modal`, `keyCap` (input hint badge), `creaturePortrait`, `eggIcon` (ViewportFrames) | Instance creation |
| View models (pure) | `UI/HudViewModel.luau`, `UI/ToastQueue.luau`, `Objectives.luau` | Derived display data: ability state (noCreature / cooldown / ready), hatch odds, metres, toast ordering, current goal + marker + highlight | **None** (Lune-tested in `Client.spec`) |
| Widgets | `UI/Notifications.luau`, `UI/ObjectiveTracker.luau` | Toasts (2 visible, 4 queued, de-duplicated, errors first); goal card with change flash | Instance creation |
| Panels | `UI/CreaturesPanel.luau`, `UI/HatchPanel.luau` | Presentation only; callbacks (`onEquip`, `onHatch`, …) supplied by the controller. Hatch phases `idle → pending → animating → revealed` | Instance creation |
| Composition | `Controllers/HudController.luau` | Builds the layout, subscribes to `StateController`, sends requests, routes results to panels/toasts | Services |
| Input | `Controllers/InputController.luau` | Input Action System actions (Interact, Ability, Creatures, Back) and `hint()` for the **active** device only (`UserInputService.PreferredInput`) | Services |

Rule: panels and widgets never call remotes; only controllers do. All player text goes through the `Localizer` (keys in `Shared/Localization/Strings.luau`; `Client.spec` fails on a missing key).

## 3. Layout (safe areas)

- **Top-right guide column** (340 px): goal card and toasts. Roblox chat and the top-bar sit top-left, so the guide never overlaps them.
- **Bottom-left**: Coins, Eggs (red at capacity), follower pill; the dev badge beneath (dev environments only).
- **Bottom-right**: Creatures button and the 112 px ability button. Key caps sit on each button's top-left corner and are hidden for touch.
- **Panels** are centred and shifted left on narrow screens so the guide column never covers their Close button.
- `ScreenGui.ScreenInsets = CoreUISafeInsets`; a `UIScale` adapts to the viewport.

## 4. State subscriptions and cost

- The HUD re-renders on `StateController.changed` (debounced full projection, D-039). Panels re-render only while open (dirty flag).
- The ability cooldown uses `RenderStepped` only while a cooldown is running.
- The goal marker and ability-target glow are updated from `WorldController`'s single Heartbeat.

## 5. Accessibility

Reduced motion (`GuiService.ReducedMotionEnabled`) skips the hatch animation, the stat pop and the goal flash (toasts appear and disappear without tweens). The hatch reveal has a Skip button. Touch targets are at least 44 px. Gamepad Back (ButtonB) closes panels.

## 6. Open questions

- Gamepad `SelectedObject` navigation in panels is not yet explicit (relies on Roblox defaults); not exercised (no gamepad in the MCP).
