# EggVerse — UI/UX Requirements

| Field | Value |
|---|---|
| Document ID | EV-UX-001 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Specify the required interfaces and the usability, input, readability and accessibility standards they must meet.

## 2. Scope

All MVP screens [C], cross-platform input, typography, accessibility, reduced motion, notifications. Visual style: [ART_DIRECTION](ART_DIRECTION.md).

## 3. Global UX principles [P]

- **UX-R-001 Mobile-first:** Layouts are designed for a 16:9 phone in landscape first, then scaled up. Safe areas respected (notches, Roblox top bar).
- **UX-R-002 Touch targets:** ≥ 44 × 44 pt; primary actions ≥ 56 pt; ≥ 8 pt spacing between targets.
- **UX-R-003 Controller parity:** Every screen fully navigable with gamepad (D-pad/stick focus, A confirm, B back, LB/RB tabs); visible focus ring; no hover-only information.
- **UX-R-004 Keyboard/mouse:** Hotkeys (Tab menu hub, C creatures, G eggs, J quests, I index, M map, 1–3 abilities, E interact, Esc back).
- **UX-R-005 Readable typography:** Body text ≥ 18 px equivalent at 1080p-scaled mobile (≈ 14 pt min on smallest phone); headings ≥ 24 px; max ~40 characters per line in panels; high-contrast text (≥ 4.5:1 body, ≥ 3:1 large text). Rounded, highly legible font family (e.g., a Roblox-supported rounded sans; final choice in art phase).
- **UX-R-006 Text scaling:** 100% / 125% / 150% setting; layouts must not clip at 150%.
- **UX-R-007 Icons + text:** Every important label pairs an icon with text; rarity uses **color + shape + label** (never color alone).
- **UX-R-008 Reduced motion:** Setting disables screen shake, flashes, parallax and large-scale VFX; hatch/evolution use cross-fades.
- **UX-R-009 Photosensitivity:** No flashing faster than 3 Hz anywhere.
- **UX-R-010 Max 2 taps:** Hatch, equip and evolve reachable within 2 taps from the HUD when at the relevant station.
- **UX-R-011 Honest UI:** No dark patterns: no confirm-shaming, no fake scarcity, no pre-selected purchases, no disguised ads (see [MONETIZATION_STRATEGY](../04-business/MONETIZATION_STRATEGY.md)).
- **UX-R-012 Destructive actions** (convert creature) require confirmation with the creature shown; locked/favorite creatures cannot be selected.

## 4. Screen requirements

| # | Screen | Purpose | Key elements | Platform notes |
|---|---|---|---|---|
| 4.1 | **Main menu / Title** | Entry, settings, continue | Play, Settings, Credits; shows last-session highlight (e.g., favorite creature) | Loading tips with pictograms |
| 4.2 | **Gameplay HUD** | Moment-to-moment | Coins, player level/XP bar, ability hotbar (3 creature portraits with cooldown rings), quest tracker (collapsible), minimap, menu button, context interact button, event banner | Mobile: hotbar bottom-right above jump; tracker top-left collapsible |
| 4.3 | **Player profile** | Identity & stats | Avatar, title selector, level, index %, achievements, favorite creature, play stats | Also shown (read-only) as inspect card for others |
| 4.4 | **Creature inventory** | Manage creatures | Grid with portrait, rarity frame+shape, element icon, level, stage pips; filters/sort; detail panel (stats, ability ranks, passive, XP, cosmetics, nickname, favorite, equip, feed berry, convert) | Grid 4 columns mobile, 6 desktop |
| 4.5 | **Egg inventory & hatching** | Store & hatch eggs | Egg stacks by type, count/50, odds panel per egg, Hatch Luck meter, Hatch / Hatch ×5, duplicate preference | Hatch only enabled at Hatchery; elsewhere shows "Go to Hatchery" with waypoint |
| 4.6 | **Evolution interface** | Evolve | Before/after silhouette preview, requirement checklist (level, coins, essence, glimmer, mastery) with "Where to get" links, Evolve button (disabled until ready) | Celebration sequence per [EVOLUTION_SYSTEM §7](../02-game-design/EVOLUTION_SYSTEM.md#7-visual-transformation--animation-p) |
| 4.7 | **Skin customization (Style Studio)** | Cosmetics | 3D preview (rotate/zoom), slot tabs (Skin, Aura, Trail, Head, Back, Hatch FX), owned/locked states with progress, Equip / Unequip | Locked items show requirement; no Robux items in MVP |
| 4.8 | **Collection index** | Track collection | Species grid (silhouette/art), filters by element/rarity/egg type, species page (stages seen, egg sources, mastery badges, lore), milestone track | Undiscovered species show which egg types contain them |
| 4.9 | **Quest tracker & log** | Goals | Active quest list, objectives with progress, waypoint toggle, rewards preview, Field Tasks tab | Tracker max 3 lines on mobile HUD |
| 4.10 | **World selection** | Travel (future-ready) | World cards; Green Valley available; others locked with requirements & progress | MVP: informational |
| 4.11 | **Settings** | Preferences | Audio sliders, text size, reduced motion, colorblind modes, others' creatures visibility, VFX quality, camera sensitivity, auto-convert duplicates, notification toggles, controls reference | All settings persist per account |
| 4.12 | **Tutorial interface** | Teaching | Contextual prompts (one at a time), highlight rings, pictogram hints, "Show me again" in the quest log | Never blocks input for > 3 s; skippable for returning players |
| 4.13 | **Notifications** | Feedback | Toast queue (max 2 visible), priority: event > quest complete > unlock > collection; inbox for missed toasts | Toasts never cover the hotbar or joystick |
| 4.14 | **Map** | Navigation | Zone map with discovered zones, stations, quest markers, event markers | — |

## 5. Navigation map

```mermaid
flowchart TD
  HUD[Gameplay HUD] --> MENU[Menu hub]
  MENU --> INV[Creature inventory]
  MENU --> EGGS[Egg inventory]
  MENU --> IDX[Collection index]
  MENU --> QL[Quest log]
  MENU --> PROF[Profile]
  MENU --> MAP[Map]
  MENU --> SET[Settings]
  HUD -->|at Hatchery| HATCH[Hatching]
  HUD -->|at Shrine| EVO[Evolution]
  HUD -->|at Style Studio| STY[Customization]
  HUD -->|at World Gate| WS[World selection]
  INV --> CD[Creature detail]
  CD --> STY
```

## 6. Accessibility checklist (launch-blocking) [P]

- [ ] All screens operable by touch, mouse/keyboard and gamepad.
- [ ] Colorblind modes (protanopia, deuteranopia, tritanopia) adjust rarity/element/telegraph colors; shapes/patterns always present.
- [ ] Text scale 150% without clipping.
- [ ] Reduced motion & no-flash compliance.
- [ ] Audio cues have visual equivalents (nest chime ring, event banners, boss telegraphs).
- [ ] Subtitles for all NPC voice/sounds with meaning.
- [ ] Hold-to-interact duration adjustable (0.4 / 0.75 / 1.2 s) or toggle "tap to interact".
- [ ] Camera shake off by default on mobile.

## 7. Younger-player understandability vs. adult appeal [P]

- Use **pictograms + short text**; never more than one new concept per prompt.
- Celebrate success loudly, treat failure softly (no "FAILED" screens; "Try again!").
- Adults: provide depth in detail panels (stats, formulas summarized), sorting/filtering, and a clean, premium visual language (no clutter, consistent grid, subtle animation).

## 8. Cross-references

[ART_DIRECTION](ART_DIRECTION.md) · [PLAYER_JOURNEY](PLAYER_JOURNEY.md) · [EGG_SYSTEM](../02-game-design/EGG_SYSTEM.md) · [EVOLUTION_SYSTEM](../02-game-design/EVOLUTION_SYSTEM.md) · [COSMETIC_SYSTEM](../02-game-design/COSMETIC_SYSTEM.md) · [TARGET_AUDIENCE](../01-product/TARGET_AUDIENCE.md)

## 9. Assumptions

- A-UX-1: Roblox GuiService selection supports the required gamepad navigation patterns.
- A-UX-2: Console certification-style requirements for Roblox console are met by Roblox's platform layer plus UX-R-003.

## 10. Open questions

- OQ-009 localization; OQ-024: Voiced NPC lines or text-only with sound "barks"?
