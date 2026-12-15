# EggVerse — UI Screen Specifications

| Field | Value |
|---|---|
| Document ID | EV-UX-006 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose and how to read this

This document specifies every designed screen: what it is for, where it gets its data, its layout, states, inputs and limits. Designs are in [`design/screens/`](../../design/screens/), drawn at 1920 × 1080 from a 1280 × 720 logical layout (× 1.5). The phone HUD is drawn at 844 × 390 pt (× 2). Components and tokens are in [UI_DESIGN_SYSTEM](UI_DESIGN_SYSTEM.md).

**Status tags** (also printed on every sheet):

| Tag | Meaning |
|---|---|
| IMPLEMENTED | Exists in the Roblox slice today, as drawn |
| REDESIGN | The feature exists in the slice; the sheet proposes a new look. Behaviour is unchanged |
| FUTURE | Not in the game. Concept only; needs owner approval and engineering work |

**Gameplay is not changed by any screen.** All values come from existing content (`src/shared/Content`), localization (`Strings.luau`) or design docs. Where a screen shows a future system, it uses the values already in [EVOLUTION_SYSTEM](../02-game-design/EVOLUTION_SYSTEM.md), [EGG_SYSTEM](../02-game-design/EGG_SYSTEM.md) or [WORLD_DESIGN](../02-game-design/WORLD_DESIGN.md), and invents no currencies or requirements.

## 2. Screen index

| # | File | Screen | Status | Live code today |
|---|---|---|---|---|
| S-01 | `hud-new-player.svg` | New-player HUD (goal 1 of 7) | REDESIGN | `ObjectiveTracker`, `Notifications`, HUD in `Client` |
| S-02 | `hud-established.svg` | Established-player HUD | FUTURE (Index, Map, Settings, player level, Field Tasks) | — |
| S-03 | `hud-puzzle.svg` | HUD at the Bramble Knot, target in range | REDESIGN | `HudViewModel.ability` |
| S-04 | `hud-exploration.svg` | Exploration objective (end of flow D) | FUTURE | — |
| S-05 | `hud-phone.svg` | Phone landscape HUD (touch) | REDESIGN | — |
| S-06 | `creature-inventory.svg` | My Creatures | REDESIGN (tabs, sort, filter, XP are FUTURE) | `CreaturesPanel` |
| S-07 | `creature-details.svg` / `-equipped.svg` | Creature details, equip | FUTURE layout over existing equip | `CreaturesPanel` equip / unequip |
| S-08 | `egg-inventory.svg` | Egg bag + odds | FUTURE | — |
| S-09 | `hatchery-panel.svg` | Hatchery | REDESIGN | `HatchPanel` |
| S-10 | `hatch-confirm.svg` | Hatch confirmation | FUTURE, optional | — |
| S-11 | `hatch-storyboard.svg` | Hatching beats + reduced motion | REDESIGN | `HatchPanel` sequence |
| S-12 | `hatch-reveal.svg` | Reveal, new species | REDESIGN | `HatchPanel` revealed state |
| S-13 | `hatch-reveal-duplicate.svg` | Reveal, duplicate | FUTURE copy | — |
| S-14 | `customization*.svg` | Style Studio (preview → equip) | FUTURE screen; Leaf Swirl itself is IMPLEMENTED | Aura toggle in `CreaturesPanel` |
| S-15 | `evolution.svg` | Evolution Shrine | FUTURE | — |
| S-16 | `collection-index.svg`, `species-details.svg`, `collection-progress.svg` | Creature Index | FUTURE | — |
| S-17 | `world-map.svg`, `world-map-region.svg` | World map | FUTURE | — |
| S-18 | `feedback-tutorial.svg` | Tutorial and feedback moments | REDESIGN | `ToastQueue`, `Objectives` |
| S-19 | `responsive-layouts.svg` | Responsive rules | REDESIGN | — |
| S-20 | `before-after.svg` | Quality review | — | — |

## 3. HUD (S-01 … S-05)

**Layout** (1280 × 720 logical):

| Region | Contents |
|---|---|
| Top-left | Reserved for the Roblox top bar and chat (about 330 × 230) |
| Top-right | Objective card (340 wide) with toasts stacked below it |
| Bottom-left | Coins, eggs `n/50`, follower chip ("Puddlet is with you"); the XP bar is future |
| Bottom-right | Ability button (112) + Creatures (C) + future Index (I), Map (M), Settings |
| Centre | Clear, except world prompts and markers |

**Progressive disclosure:**
- A new player sees only the goal, coins, eggs and the contextual prompt.
- Creatures appears after the first hatch.
- The ability button appears once a creature is equipped.
- Future menu buttons appear as their features unlock.

**Ability button states** (from `HudViewModel.ability`):

| State | Display |
|---|---|
| `noCreature` | Hidden in the new-player HUD; otherwise a dimmed "No creature" |
| `ready` | Element colour + icon + name |
| `ready` with a valid target in range | Adds a glowing amber ring (S-03) |
| `cooldown` | Ring sweep + whole seconds remaining; the name moves below |

**Inputs:**
- Keyboard: Q ability, C creatures, G eggs (future), I index (future), M map (future), E interact, Esc back.
- Gamepad: X ability, Y creatures, X-hold interact (ProximityPrompt default, per `InputController` / `EggController`), B back.
- Touch: on-screen buttons. Hints show only for the active input (`UserInputService.PreferredInput`).

**Phone (S-05):**
- Currency moves to the top row next to the Roblox buttons, because the thumbstick owns the bottom-left.
- The objective is compact (250 pt).
- The ability button is scaled to 72 pt, and the jump button stays Roblox-default.
- Touch prompts use the hand glyph.

## 4. Creatures (S-06, S-07) — flows A and C

**Inventory:**
- Grid of creature cards with name, element icon, level, stage pips and an XP bar.
- The "With you" badge marks the equipped creature; the selected card gets an amber border.
- An empty slot shows "Hatch more", linking to eggs.
- Tabs (All / element), sort and filter are FUTURE. The capacity "3 / 100" is from CREATURE_SYSTEM.

**Details:**
- Large preview (rotate by drag or right stick).
- Rarity badge + element chip; level/XP (future).
- Ability card: name, Active, rank, cooldown, and the `Strings.luau` description.
- Passive card (locked until Adult, future), current aura, stats (P/A/S from the catalog).

**Actions:**
- Equip `<name>` (primary), then "Following you" (disabled) + Unequip.
- Style (secondary) opens S-14.
- Evolve stays disabled with "(future)" until the system exists.

**Server-authoritative:** pressing Equip sends a request and shows loading. The success toast appears only after the server confirms. There is no optimistic success.

## 5. Eggs and hatching (S-08 … S-13) — flow B

- **Egg bag (FUTURE):**
  - one card per egg type, with count and an empty state;
  - the detail side shows the source and the can-hatch list with % odds and rarity shapes;
  - in the slice, odds are 33.3 % each before any discovery and 40 / 40 / 20 after;
  - the new-species bias is explained in one line.
- **Hatchery (REDESIGN):**
  - shows egg count, odds, one large egg on the pedestal, and "Hatch a Meadow Egg";
  - hatching is free with no timer (D-012);
  - batch hatching (up to 5 after Q-003) is a future control.
- **Confirmation (FUTURE, optional):** only for future multi-egg types, with "Don't ask again". The slice hatches with one press.
- **Storyboard:**
  - wobble 1.0 s → crack 1.5 s with a **neutral** glow → burst and reveal 1.5 s, where the light shows the **actual** rarity → card;
  - "Skip" appears after 0.5 s once that rarity has been seen (EGG-R-007);
  - no fake-outs (EGG-R-006);
  - reduced motion uses a 0.3 s cross-fade straight to the card, with no shake, flash or rays.
- **Reveal:**
  - name (display 36), rarity shape + label, element chip, ability line;
  - "NEW!" and the Index toast only for a first discovery;
  - buttons: Continue (secondary) and Equip `<name>` (reward).
  - **Duplicate:** neutral rays and "You have 2". Duplicate conversion is future (EGG_SYSTEM §10), and no currency is invented.

## 6. Style Studio (S-14) — flow C

- **Tabs:** Skins / Auras / Trails / Head / Back (future categories from COSMETIC_SYSTEM).
- **Preview:** a 3D creature preview. Previewing is client-only; Equip sends a request.
- **Items:** Leaf Swirl (CSM-011, owned) is the reference. The locked items show their **unlock requirement**, never a price: Ember Halo and Bubble Ring are illustrative placeholders, marked FUTURE.
- **Collection progress:** "1 / 3 collected".
- Cosmetics are visual only (copy on the screen).

## 7. Evolution (S-15) — FUTURE

The screen uses EVOLUTION_SYSTEM §4.1 exactly. For Baby → Juvenile (Common), the requirements are Lv 10, 300 Coins and 5 Evolution Essence.
- Each requirement row shows ✓ or a lock, progress, and "Where to get ›".
- The next stage is a silhouette until evolved.
- The new ability rank is described: Vine Call R2 (ladder × 2, Thick Brambles).
- The Evolve button stays disabled with the reason until all requirements are met.

Essence and Glimmer Stone are **materials already in the design docs**, not new currencies.

## 8. Collection Index (S-16) — flow E, FUTURE

- **Grid:** 15 Green Valley species in catalog order.
  - Discovered species show art + name.
  - Undiscovered species show a silhouette + "???" + their rarity shape, so collectors can plan without spoilers.
- **Progress:** "3 / 15", 20 %.
- **Milestones** ([PLAYER_PROGRESSION §5](../02-game-design/PLAYER_PROGRESSION.md#5-collection-milestones)): 3 → 200 Coins · 6 → 400 Coins + 3 Essence · 9 → 600 Coins + 5 Essence · 12 → 800 Coins + Glimmer Stone. The 14-species Verdantis milestone is not drawn.
- **Species details:** description (catalog), where found, stages seen, ability mastery (25 uses).
- **Collection progress** per zone (counts on the sheet are illustrative).

## 9. World map (S-17) — flow D, FUTURE

- **Worlds:** Green Valley (open), Volcano Kingdom (Q-010 · Lv 20 · 10 species), Frozen Realm, Sky Kingdom, Cosmic Universe (each unlocked by the previous boss + level). Requirements come from WORLD_DESIGN §4; no Robux gates.
- **Zones:** Z-01 … Z-09 with their documented names; undiscovered zones are locked.
- **Region panel:** eggs, puzzles, discoveries, points of interest, and "Set as objective". The objective card and world marker then update (S-04).

## 10. Tutorial and feedback (S-18)

- Twelve feedback moments, each with an icon, ≤ 10 words, and a defined toast kind:
  - egg collected · bag full · hatched · equipped · ability used · puzzle solved · reward · cosmetic · locked · error · reconnecting · back online
- **First-session guide:** the 7 goals from `Objectives.luau`.
- **Rules:**
  - tips never block input for more than 3 s;
  - the goal is recomputed from saved state after reset or rejoin;
  - returning players skip tips.

## 11. Prototype flows

`design/prototype/index.html` is a click-through of the PNG renders with hotspots (`design/prototype/hotspots.json`, generated by `screens.py`). Use A–E to pick a flow, arrows to step through it, and H to show hotspots.

| Flow | Steps |
|---|---|
| A | HUD (established) → My Creatures → Puddlet details → Equipped |
| B | New-player HUD (pick up) → Hatchery → Confirm → Reveal → Equipped |
| C | My Creatures → Details → Style Studio → Preview Leaf Swirl → Equipped |
| D | World Map → Blossom Meadows region → Exploration objective HUD |
| E | Index → Sproutling details → Collection progress |

**Limits:** these are static images. Hover, focus and animation are documented on the component and motion sheets, not simulated.

## 12. Before / after (S-20)

| Area | Today (Studio capture, 2026-12-15) | Proposed |
|---|---|---|
| HUD | Dark slate everywhere | Cream panels + deep-forest HUD chips |
| Type | Fredoka One only | Fredoka + Nunito |
| Ability | Rectangular button with text + countdown | Round, element icon, cooldown ring |
| Rarity | Text label | Shape + label + colour |
| Creatures | Ball followers | Species silhouettes |
| World | Square island edge, cube rocks | Organic edges, mossy rocks |

The raw captures were taken through Studio MCP and are not stored in the repo; the sheet uses a labelled schematic.

## 13. Open questions

- **Gamepad X conflict (observation, no change made):** the slice binds the ability to ButtonX, and ProximityPrompts also use ButtonX (hold). The hold-versus-tap difference prevents misfires today. Moving the ability to R1 / RB would free X for interact. This is an owner decision, D-058.

## 14. Cross-references

- [UI_UX_REQUIREMENTS](UI_UX_REQUIREMENTS.md)
- [UI_DESIGN_SYSTEM](UI_DESIGN_SYSTEM.md)
- [FIGMA_HANDOFF](FIGMA_HANDOFF.md)
- [UI_ARCHITECTURE](../06-architecture/UI_ARCHITECTURE.md)
- [EGG_SYSTEM](../02-game-design/EGG_SYSTEM.md)
- [EVOLUTION_SYSTEM](../02-game-design/EVOLUTION_SYSTEM.md)
- [WORLD_DESIGN](../02-game-design/WORLD_DESIGN.md)
