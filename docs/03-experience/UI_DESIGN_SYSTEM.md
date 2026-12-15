# EggVerse — UI Design System

| Field | Value |
|---|---|
| Document ID | EV-UX-005 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review (D-052, D-054, D-055, D-057) |
| Last updated | 2026-12-15 |

## 1. Purpose

Define the tokens, components and rules that every EggVerse UI is built from, so it stays consistent across desktop, phone, tablet and controller. It also supports the requirements in [UI_UX_REQUIREMENTS](UI_UX_REQUIREMENTS.md): touch ≥ 44, body ≥ 18, never colour alone, controller parity and honest UI.

- **Token source of truth:** [`design/tokens/eggverse.tokens.json`](../../design/tokens/eggverse.tokens.json) (DTCG format).
- **Sheets:**
  - `design/foundations/*`
  - `design/components/components-actions.svg`
  - `components-data.svg`
  - `components-feedback.svg`
- **CI check:** `tests/specs/DesignTokens.spec.luau` validates hex values, the contrast pairs below, and rarity shapes and labels.

## 2. Style in one line

**Cream storybook panels for menus and dark deep-forest chips for the HUD over the 3D world.** Both use soft 2–3 px outlines, rounded corners and one accent per element.

This is a change from today's slice, which uses dark slate (#1B2635) for everything. It restores ART_DIRECTION §7 ("cream/white panels with deep text") for menus. The dark HUD chips stay, because they read better over bright grass and sky (D-054).

## 3. Colour

### 3.1 Palette (refined)

| Family | 50 / 100 | 200 / 300 | 500 | 600 / 700 | 800–950 |
|---|---|---|---|---|---|
| forest | 100 #E3F1E6 | 300 #7DB68C | **#438B59** | 600 #2F7A4B · 700 #22603A | — |
| meadow | — | 300 #CDEBAE | **#A8D879** | — | — |
| amber | — | 300 #FBE3A1 | **#F6C453** | 700 #8A6A12 | — |
| cream | 50 #FFFDF7 · 100 **#FFF3DC** | 200 #F5E6C8 · 300 #E6D3AE | — | — | — |
| sky | — | 300 #BDE5F7 | **#79C9EE** | 700 #1F6E8C | — |
| mystic | — | 300 #CFC2F2 | **#9274D9** | 700 #6B4FBF | — |
| deep | — | — | — | 600 #55695E | 800 #34493F · 900 **#293D35** · 950 #1C2B25 |
| coral | — | 300 #F9C4AF | **#F28C68** | 700 #B8463A | — |
| neutral | — | 300 #D9D2C3 | 500 #8C948E | — | white #FFFFFF |

**Bold** marks the provisional starting colours.

Refinements:
- added a 600/700 shade for each colour so text reaches AA;
- added the cream ramp for surfaces;
- added a deep ramp for muted text and the HUD;
- renamed Purple to **Mystic** to avoid confusion with the Epic rarity.

### 3.2 Semantic tokens and measured contrast

All values below were computed from the token file with the WCAG 2.1 formula (`design/tools/foundations.py`).

| Token pair | Colours | Ratio | Use |
|---|---|---|---|
| `text.primary` on `surface.panel` | #293D35 / #FFF3DC | 10.54 | Body text |
| `text.muted` on `surface.panel` | #55695E / #FFF3DC | 5.35 | Secondary text |
| `text.muted` on `surface.raised` | #55695E / #FFFDF7 | 5.79 | Card captions |
| `text.link` on `surface.panel` | #1F6E8C / #FFF3DC | 5.21 | Links, "Where to get" |
| `action.primary.text` on `.bg` | #FFFFFF / #2F7A4B | 5.24 | Primary button |
| `action.primary.text` on `.bgPressed` | #FFFFFF / #22603A | 7.49 | Pressed |
| `action.secondary.text` on `.bg` | #293D35 / #FFFDF7 | 11.39 | Secondary button |
| `action.reward.text` on `.bg` | #293D35 / #F6C453 | 7.14 | Claim / equip new |
| `action.disabled.text` on `.bg` | #55695E / #D9D2C3 | 3.91 | Disabled (WCAG-exempt; also shows a lock or "why" text) |
| `surface.hudText` on `surface.hud` | #FFFDF7 / #293D35 | 11.39 | HUD chips |
| `status.success` on panel | #2F7A4B | 4.77 | |
| `status.warning` on panel | #8A6A12 | 4.60 | |
| `status.error` on panel | #B8463A | 4.81 | |
| `status.info` on panel | #1F6E8C | 5.21 | |
| `currency.coinInk` on panel | #8A6A12 | 4.60 | Coin amounts on cream |
| `progress.xpInk` on panel | #1F6E8C | 5.21 | XP labels |
| `progress.discoveryInk` on panel | #6B4FBF | 5.47 | Index / discovery |

**Rules:**
1. Ink-coloured text (status, element, rarity, currency inks) is used only on `surface.panel` or `surface.raised`. On `surface.sunken` (#F5E6C8), some inks drop to about 4.1–4.3, so sunken wells use `text.primary` only.
2. `status.*Bg` colours are for icon chips and borders, not for text backgrounds. For example, error on errorBg is only 3.41.
3. Forest 500 (#438B59) with white text is 4.14, so it is allowed only for large text (≥ 24 px bold); buttons use forest 600.
4. Mystic 500 and the element and rarity **fills** are decorative. Text always uses the matching **ink**.

### 3.3 Element tokens

| Element | Fill | Ink (text) | Ink on panel |
|---|---|---|---|
| Nature | #5CC85C | #2F7A4B | 4.77 |
| Fire | #FF7A3D | #B54A2E | 4.80 |
| Water | #3DA5FF | #1F6E8C | 5.21 |
| Ice | #A8E6FF | #1F6E8C | 5.21 |
| Earth | #A47148 | #7A4F2C | 6.41 |
| Electric | #FFD93D | #7A5B00 | 5.75 |
| Air | #C9F2E8 | #2F6F63 | 5.34 |
| Light | #FFF3B0 | #8A6A12 | 4.60 |
| Shadow | #5B4B8A | #5B4B8A | 6.78 |
| Cosmic | #7B6CFF | #4F43B8 | 6.76 |

The fills keep the colours documented in ART_DIRECTION §5.2 and `Theme.luau`, so existing gameplay colour coding is unchanged. Each element also has a **filled icon**: leaf, flame, drop, snowflake, rock, bolt, swirl, sun, crescent and ringed planet. An element chip therefore always shows icon + label + colour.

### 3.4 Rarity (never colour alone)

| Tier | Fill | Ink | Shape | Label |
|---|---|---|---|---|
| 1 Common | #9AA5B1 | #55606B (5.84) | circle | "Common" |
| 2 Uncommon | #4CAF50 | #2F7A4B (4.77) | rounded square | "Uncommon" |
| 3 Rare | #2F80ED | #1F5FB4 (5.70) | diamond | "Rare" |
| 4 Epic | #9B51E0 | #6B4FBF (5.47) | hexagon | "Epic" |
| 5 Legendary | #F2C94C | #8A6A12 (4.60) | star | "Legendary" |

The fills and shapes are unchanged from ART_DIRECTION §5.1. The badge has two sizes:
- **full:** shape + label;
- **compact:** shape only, ≥ 16 px, for tight grids, with the label in the tooltip and the screen-reader name.

Mythical and Secret are future tiers and stay undefined here.

## 4. Typography

| Style | Font | Size (px @ 1280×720) | Weight | Line height | Use |
|---|---|---|---|---|---|
| display | Fredoka | 40 | 600 | 1.1 | Screen titles, reveal names |
| heading | Fredoka | 28 | 600 | 1.15 | Panel titles |
| title | Fredoka | 24 | 600 | 1.2 | Card titles, section headers |
| button | Fredoka | 22 | 600 | 1.0 | Buttons |
| bodyLarge | Nunito | 22 | 700 | 1.3 | Objective text, dialogs |
| body | Nunito | 20 | 700 | 1.3 | Default text (≥ 18 per UX-R) |
| caption | Nunito | 16 | 700 | 1.25 | Secondary only, never the only carrier of key information |
| number | Nunito | 24 | 900 | 1.0 | Currency, counters (tabular feel) |

- Text must support 150 % scaling: use `AutomaticSize` + `TextWrapped`, and never fix the height on a text container.
- Roblox mapping is in [BRAND_GUIDELINES §7](BRAND_GUIDELINES.md#7-typography).

## 5. Spacing, radius, stroke, size, layers

| Token | Values |
|---|---|
| spacing | 4 · 8 · 12 · 16 · 24 · 32 · 48 |
| radius | s 8 · m 12 · l 18 · xl 24 · pill 999 |
| stroke | 1 hairline · 2 default · 3 strong · focus 3 (amber) + 2 (ink) |
| size | touchMin 44 · touchPrimary 56 · abilityButton 112 · keyCap 30 · icon 20 / 28 / 40 |
| layer (ZIndex / DisplayOrder) | hud 1 · panel 10 · guide 20 · toast 21 · modal 30 |
| breakpoint | compact < 900 · regular 900–1599 · wide ≥ 1600 logical px |
| motion | fast 150 · base 220 · slow 350 · celebrate 1500 ms; Quad.Out / Back.Out / Quad.In |

## 6. Components

Every interactive component defines these states:
- **default**
- **hover** (mouse)
- **pressed**
- **focused** (keyboard or gamepad: 3 px amber ring + 2 px ink ring, never hover-only)
- **selected**
- **disabled** (with a reason)
- **loading** (spinner, label kept)

The gamepad uses the same focus ring (via `GuiService.SelectedObject`). Touch has no hover, so pressed feedback must be visible within 100 ms.

| Component | Variants | Notes |
|---|---|---|
| Button | primary · secondary · reward · danger × 7 states × sizes 44 / 56 / 64 | Optional leading icon. Optional key or glyph hint, shown only for the active input. Reward is reserved for claim and equip-new moments. Danger is reserved for destructive actions (none in MVP) |
| Icon button | light / dark (HUD) · badge · key hint · label below | ≥ 44 touch (64–72 on HUD) |
| Close button | 44 square, top-right of panels | Esc / B also closes |
| Navigation (tabs) | segmented pill, 2–6 tabs, optional counts | LB / RB cycles; the selected tab is filled ink, not colour only |
| Currency chip | coins · eggs (with cap) · states: normal, gained (+delta), full | Server values only; the count-up is cosmetic |
| XP bar | level disc + bar | Future (player level not in the slice) |
| Progress bar | track + fill + optional label | |
| Creature card | default · selected · equipped ("With you") · focused · disabled; aura and NEW badges; stage pips | Rarity is shown as shape + label |
| Egg card | count · selected · empty (0 owned) | |
| Rarity badge | full · compact | |
| Element chip | icon + label | |
| Item slot / inventory grid | filled · empty · locked · selected | Columns: 4 compact · 6 regular · 8 wide |
| Tooltip | top / bottom arrow | Never the only place for key information |
| Dialog / confirmation | title, body, secondary + primary | The primary action is on the right, and focus starts on the safe option |
| Toast / notification | info · success · error · reward · discovery | Icon + text; one at a time, queued (ToastQueue) |
| Objective card | goal, step "n of 7", marker + distance, highlight | Strings come from `Strings.luau` |
| Ability button | none · ready · target in range · cooldown (ring + seconds) | 112 px desktop, ≥ 72 pt on phones; Q / X / touch |
| Interaction prompt | keyboard · gamepad · touch · hold | Mirrors ProximityPrompt |
| World marker | label + distance | |
| Empty / loading / error states | illustration + one sentence + one action | |
| Locked content | lock overlay + requirement text | Never a Robux price |
| Reward card | item art + amount + claim | |

## 7. Layout rules

- **Safe areas:**
  - keep clear of the Roblox top bar and chat (top-left, about 330 × 230 logical px);
  - respect `ScreenInsets.CoreUISafeInsets`;
  - on phones, keep away from notches and the home indicator.
- **HUD anchoring:**
  - currency and follower: bottom-left;
  - objective and toasts: top-right;
  - ability and menu buttons: bottom-right;
  - the centre stays clear for the world, except world-space prompts.
- **Panels:** width = min(620 logical, 90 % of the screen); content scrolls, panels don't grow. Modals use a 55 % scrim.
- **Scale:** UIScale = clamp(viewportHeight / 720, 0.75, 1.6). Compact screens use touch-first sizes from §5.
- See `design/screens/responsive-layouts.svg` and `hud-phone.svg`.

## 8. Accessibility checklist (per screen)

- [ ] All text ≥ 18 px at 720p (captions 16 only for secondary information).
- [ ] Contrast ≥ 4.5 : 1 for text (≥ 3 : 1 for large text and UI shapes).
- [ ] Never colour alone: rarity uses a shape, element uses an icon, state uses an icon or label.
- [ ] Every action is reachable with the keyboard, gamepad and touch; the focus order is defined; B / Esc always backs out.
- [ ] Touch targets ≥ 44 (primary ≥ 56).
- [ ] Reduced motion honoured; no flashing above 3 Hz.
- [ ] Honest UI: odds shown before hatching, no fake scarcity, no Robux in randomised rewards.

## 9. Roblox implementation notes

Components map to native Roblox UI primitives; see [FIGMA_HANDOFF §5](FIGMA_HANDOFF.md#5-component--roblox-primitive-mapping). Tokens become a `Theme` table generated from the JSON (a proposed follow-up; today `Theme.luau` is hand-written). **React Lua is not introduced**: the existing imperative `Components.luau` pattern scales to this system, and any framework change needs an ADR.

## 10. Cross-references

- [BRAND_GUIDELINES](BRAND_GUIDELINES.md)
- [UI_SCREEN_SPECIFICATIONS](UI_SCREEN_SPECIFICATIONS.md)
- [FIGMA_HANDOFF](FIGMA_HANDOFF.md)
- [UI_ARCHITECTURE](../06-architecture/UI_ARCHITECTURE.md)
- [ART_DIRECTION](ART_DIRECTION.md)
