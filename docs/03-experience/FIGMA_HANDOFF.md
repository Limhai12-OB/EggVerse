# EggVerse — Figma Handoff and Developer Mapping

| Field | Value |
|---|---|
| Document ID | EV-UX-007 |
| Version | 0.1.0 |
| Status | Draft — **No Figma file exists yet** |
| Last updated | 2026-12-15 |

## 1. Status: Figma was not created

Prompt 05 asked for a Figma file with components, variants, variables, Auto Layout and prototypes. **This was not possible in this session**, and no Figma URL exists.

**The blocker:**
- The claude.ai Figma connector was reconnected twice during the session and then reported **"Disconnected from claude.ai Figma"**.
- After that, no Figma tools were available to the agent, so it could not create files, pages, variables or components.
- No Figma file, URL or design was produced or claimed.

**The fallback used (in the repo, reviewable and versioned):**
- design tokens in `design/tokens/eggverse.tokens.json`, in the W3C DTCG format that Figma variable importers accept;
- editable SVG for every page planned below (`design/**`), generated from the tokens;
- PNG previews in `design/previews/`;
- a click-through HTML prototype for flows A–E (`design/prototype/index.html`).

## 2. Owner setup (minimal steps to unblock Figma)

1. In Claude Code, run `/mcp`, select **claude.ai Figma**, and authenticate with the Figma account that should own the file.
2. Make sure that account can **edit** in the target team or project. A Professional plan or above is needed for team libraries and variable modes; the free plan is enough for a single file.
3. Tell the agent: "Figma is connected — build the EggVerse design file from `design/`".
4. The agent will then:
   - create the file with the pages in §3;
   - import the tokens as variables (§4);
   - build the components in §5 with variants and Auto Layout;
   - rebuild the screens and wire flows A–E;
   - **report the real URL only after the file exists**.

No access tokens or credentials should be pasted into chat or committed. The connector handles authentication.

## 3. Planned Figma page structure (00–16)

| Page | Content | Repo source today |
|---|---|---|
| 00 Cover | Title, version, status legend (Implemented / Redesign / Future / Direction) | `brand/logo-primary.svg` |
| 01 Brand | Logo concepts A/B/C, selected lock-ups, icon, clear space, don'ts | `brand/*` |
| 02 Colour | Palette, semantic variables, element, rarity, contrast table | `foundations/colour-system.svg` |
| 03 Typography | Text styles, Roblox mapping | `foundations/typography.svg` |
| 04 Iconography & Shapes | 24-grid icons, element icons, shape language | `foundations/iconography-shapes.svg` |
| 05 Components — Actions | Button, icon button, close, tabs, input hints, prompt | `components/components-actions.svg` |
| 06 Components — Data | Currency, bars, rarity, element, cards, slots, grid, tooltip, locked, reward | `components/components-data.svg` |
| 07 Components — Feedback | Ability, objective, toasts, marker, dialogs, empty, loading, error | `components/components-feedback.svg` |
| 08 HUD | New-player, established, puzzle, exploration, phone | `screens/hud-*.svg` |
| 09 Creatures | Inventory, details, equipped | `screens/creature-*.svg` |
| 10 Eggs & Hatching | Egg bag, hatchery, confirm, storyboard, reveals | `screens/egg-*`, `hatch*` |
| 11 Customization | Style Studio states | `screens/customization*.svg` |
| 12 Progression | Evolution, Index, collection progress | `screens/evolution.svg`, `collection-*`, `species-details.svg` |
| 13 World Map | Map, region | `screens/world-map*.svg` |
| 14 Art Direction | Creatures, eggs, environment, motion | `creatures/*`, `eggs/*`, `environment/*`, `motion/*` |
| 15 Prototype | Flows A–E | `prototype/index.html` + `hotspots.json` |
| 16 Developer Handoff | This document's mapping, redlines, responsive rules | `screens/responsive-layouts.svg` |

## 4. Variables (from tokens)

| Collection | Modes | Variables |
|---|---|---|
| Palette | — | `palette/forest/500` … (all ramps) |
| Semantic colour | Default (future: High contrast) | `text/*`, `surface/*`, `border/*`, `action/*`, `status/*`, `currency/*`, `progress/*` |
| Element | — | `element/<name>/fill`, `ink` |
| Rarity | — | `rarity/<tier>/fill`, `ink` (shape stays a component variant) |
| Dimension | compact / regular / wide | spacing, radius, stroke, size |
| Typography | — | text styles for the 8 styles |

## 5. Component → Roblox primitive mapping

Built with the existing imperative helpers (`src/client/UI/Components.luau`, `Theme.luau`). **No React Lua or other UI framework is introduced.** Changing that needs an ADR, and nothing in this system requires it.

| Design component | Roblox primitives | Behaviour notes |
|---|---|---|
| Panel | `Frame` + `UICorner`(18) + `UIStroke`(3, ink) + `UIPadding`(24) + `UIListLayout` | Width = min(620, 90 %) through `UISizeConstraint`; content in a `ScrollingFrame` with `AutomaticCanvasSize` |
| HUD chip | `Frame` (BackgroundTransparency 0.12, deep 900) + `UICorner`(pill) + `UIStroke` | Anchored with `AnchorPoint` to a corner |
| Button (primary, secondary, reward) | `TextButton` (or `ImageButton` + `TextLabel`) + `UICorner` + `UIStroke` + `UIPadding`; icon is an `ImageLabel` | States via `MouseEnter`/`MouseLeave`, `Activated`; focus via `SelectionImageObject` (amber ring frame); press with `TweenService` 100 ms |
| Icon button | `ImageButton` 44–72 + `UIAspectRatioConstraint` + key-hint `TextLabel` | Hint visibility from `UserInputService.PreferredInput` |
| Tabs | `Frame` + `UIListLayout` (horizontal) of `TextButton`s | LB/RB through the existing `InputController` pattern |
| Currency chip | `Frame` + `ImageLabel` + `TextLabel` (Nunito 900) | Value from the server state replica; the count-up tween is cosmetic |
| Progress / XP bar | `Frame` track + `Frame` fill (`Size` X scale) + `UICorner` | |
| Ability button | `ImageButton` circle + `UIGradient` / ring `ImageLabel` with rotation, or `CanvasGroup` + a radial-fill image | Cooldown from `HudViewModel.ability`; seconds `TextLabel` |
| Creature / egg card | `ImageButton` + `ViewportFrame` (3D creature) or an `ImageLabel` thumbnail + text | Prefer pre-rendered thumbnails in grids for performance; `ViewportFrame` only for the details preview |
| Rarity badge | `Frame` + shape `ImageLabel` + `TextLabel` | Shape images from one sprite sheet |
| Tooltip | `Frame` positioned on `SelectionGained` / `MouseEnter` | Never the only carrier of information |
| Dialog | Panel inside a modal `ScreenGui` (DisplayOrder 30) + scrim `Frame` 55 % | `GuiService.SelectedObject` set to the safe button |
| Toast | Existing `ToastQueue` + `Notifications`, restyled | Kind → icon + colour |
| Objective card | Existing `ObjectiveTracker`, restyled | Strings from `Strings.luau` |
| Interaction prompt | **Native `ProximityPrompt`** with `Style = Custom` + a `BillboardGui` template | Keeps controller and touch handling built in |
| World marker | `BillboardGui` (AlwaysOnTop) + distance `TextLabel` | |
| Responsive scale | `UIScale` on each root `ScreenGui` + `ScreenInsets = CoreUISafeInsets` | Formula in UI_DESIGN_SYSTEM §7 |

**Fonts:** `Font.new("rbxasset://fonts/families/FredokaOne.json")` for display and `Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold)` for body.

**Token pipeline (proposal):** a small Lune script converts `eggverse.tokens.json` into a generated `src/client/UI/Tokens.luau`, which `Theme.luau` then reads. That keeps Figma, SVG and the game on one source. This is not implemented in Prompt 05.

## 6. Redlines (key measurements, 1280 × 720 logical)

| Item | Value |
|---|---|
| Screen margin | 24 |
| Objective card | 340 wide, top 70, right 16 |
| Ability button | 112, 24 from the bottom-right |
| Menu buttons | 72, gap 12 |
| Currency chips | 56 high, gap 2 |
| Panel padding | 24; title 28; subtitle 16 muted |
| Card | 206 × 262, radius 18, stroke 3; selected = 4 amber |
| Focus ring | 3 amber outside 2 ink, offset 4 |

## 7. Cross-references

- [UI_DESIGN_SYSTEM](UI_DESIGN_SYSTEM.md)
- [UI_SCREEN_SPECIFICATIONS](UI_SCREEN_SPECIFICATIONS.md)
- [UI_ARCHITECTURE](../06-architecture/UI_ARCHITECTURE.md)
- [CLIENT_ARCHITECTURE](../06-architecture/CLIENT_ARCHITECTURE.md)
