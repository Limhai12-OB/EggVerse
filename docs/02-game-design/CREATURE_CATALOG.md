# EggVerse — Creature Catalog (MVP)

| Field | Value |
|---|---|
| Document ID | EV-GD-004 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

> **Source of truth** for: per-species data (IDs, names, elements, rarity, base attributes, abilities, utility, visuals). All numbers [P].

## 1. Purpose

Define the 15 MVP species [C — count] in implementation-ready form.

## 2. Scope

Green Valley species only. Rules for stats, abilities and evolution are defined in [CREATURE_SYSTEM](CREATURE_SYSTEM.md) and [EVOLUTION_SYSTEM](EVOLUTION_SYSTEM.md); this document supplies the data.

## 3. Originality requirement [C]

All species are original. Art direction must avoid silhouettes, color schemes, names or signature features recognizably derived from existing franchises. Every final concept must pass the originality review in [ART_DIRECTION §9](../03-experience/ART_DIRECTION.md#9-originality-review-c--no-copying--p--process).

## 4. Summary

| ID | Name | Element | Rarity | P / A / S | Active ability | Adult passive | Egg sources |
|---|---|---|---|---|---|---|---|
| CRT-001 | Sproutling | Nature | Common | 9 / 9 / 12 | Vine Call | Green Thumb | Meadow · Starter |
| CRT-002 | Emberpup | Fire | Common | 12 / 10 / 8 | Ember Snap | Lantern Keeper | Burrow · Starter |
| CRT-003 | Puddlet | Water | Common | 8 / 10 / 12 | Splash Jet | Dewdrop Sense | Brook · Starter |
| CRT-004 | Pebblit | Earth | Common | 12 / 7 / 11 | Dig | Treasure Nose | Burrow |
| CRT-005 | Breezle | Air | Common | 7 / 14 / 9 | Gust | Tailwind | Meadow · Brook |
| CRT-006 | Zappip | Electric | Uncommon | 11 / 15 / 10 | Spark Link | Static Recall | Brook · Burrow · Glimmer |
| CRT-007 | Frostling | Ice | Uncommon | 10 / 10 / 16 | Frost Step | Cool Footing | Brook · Glimmer |
| CRT-008 | Mossback | Earth | Uncommon | 16 / 7 / 13 | Heave | Steady Shell | Meadow · Burrow · Glimmer |
| CRT-009 | Glowcap | Nature | Uncommon | 9 / 11 / 16 | Lumen Spores | Night Bloom | Meadow · Glimmer |
| CRT-010 | Gliderwing | Air | Rare | 11 / 18 / 13 | Updraft | Long Glide | Meadow · Glimmer · Guardian |
| CRT-011 | Rivertail | Water | Rare | 13 / 15 / 14 | Dive Bubble | Deep Lungs | Brook · Glimmer · Guardian |
| CRT-012 | Cindermole | Fire | Rare | 18 / 10 / 14 | Burrow Blaze | Ore Sense | Burrow · Glimmer · Guardian |
| CRT-013 | Voltstag | Electric | Epic | 18 / 18 / 12 | Thunder Dash | Storm Herald | Brook · Burrow · Glimmer · Guardian |
| CRT-014 | Lumiwisp | Light | Epic | 12 / 16 / 20 | Truthlight | Guiding Light | Meadow · Glimmer · Guardian |
| CRT-015 | Verdantis | Nature | Legendary | 20 / 16 / 20 | Bloom Bridge | Valley's Blessing | Glimmer · Guardian · Collection reward |

Distribution: 5 Common · 4 Uncommon · 3 Rare · 2 Epic · 1 Legendary. Elements covered: Nature 3, Fire 2, Water 2, Earth 2, Air 2, Electric 2, Ice 1, Light 1 (Shadow and Cosmic reserved for future worlds).

## 5. Evolution requirements (all species)

Level, cost and material requirements follow the rarity table in [EVOLUTION_SYSTEM §4](EVOLUTION_SYSTEM.md#4-evolution-requirements-p). The species-specific **Adult mastery condition** is: *25 uses of the species' active ability on valid targets* (listed per species below for clarity).

## 6. Species entries

### CRT-001 — Sproutling (Nature · Common) — *Starter option*
- **Description:** A seedling pup with a two-leaf sprout on its head that perks up when it's happy. Loves sunbeams.
- **Base attributes:** P 9 · A 9 · S 12
- **Active — Vine Call:** Grows a vine ladder from *Sprout Soil* (climbable, 30 s) or pulls apart a *Bramble Knot*. Base CD 6 s, range 12 studs. **R2:** ladder height ×2; untangles Thick Brambles. **R3:** ladder lasts 60 s; untangles two targets at once.
- **Passive — Green Thumb:** Berry bushes yield +1 berry.
- **Exploration utility:** Vertical access to ledges; alternative to Fire for brambles (Two-Solution Rule).
- **Adult mastery:** 25 Vine Calls.
- **Visual identity:** Baby — round, bean-shaped body, two leaves. Juvenile — longer legs, leafy mane. Adult — sturdy quadruped with a flowering vine tail.

### CRT-002 — Emberpup (Fire · Common) — *Starter option*
- **Description:** A fluffy ember-furred pup whose tail tip glows like a warm coal. Hums when it naps.
- **Base attributes:** P 12 · A 10 · S 8
- **Active — Ember Snap:** Snaps a spark that burns *Brambles* and lights *Lanterns*. Base CD 5 s, range 10 studs. **R2:** burns Thick Brambles. **R3:** cone hitting up to 3 targets.
- **Passive — Lantern Keeper:** Lanterns you light stay lit twice as long.
- **Exploration utility:** Clears paths; lights Whisperwood Hollow (alternative to Light/Nature glow).
- **Adult mastery:** 25 Ember Snaps.
- **Visual identity:** Baby — puffball with stubby legs. Juvenile — flame-tipped ears. Adult — lean, with a mane of soft flame-colored fur (non-realistic, stylized embers).

### CRT-003 — Puddlet (Water · Common) — *Starter option*
- **Description:** A jelly-bodied tadpole-frog that wobbles when it hops and leaves tiny puddles.
- **Base attributes:** P 8 · A 10 · S 12
- **Active — Splash Jet:** Water arc that revives *Wilted Blooms* (they become bounce pads or petal bridges), extinguishes small flames, fills *Basins*. Base CD 5 s, range 14 studs. **R2:** fills large basins in one use. **R3:** arc splits to 3 targets.
- **Passive — Dewdrop Sense:** Berry bushes and Sparkle Caches within 60 studs appear on the minimap.
- **Exploration utility:** Bounce-pad traversal; basin puzzles.
- **Adult mastery:** 25 Splash Jets.
- **Visual identity:** Baby — translucent blue droplet with eyes. Juvenile — sprouts legs, fin crest. Adult — sleek frog-like with flowing fin ribbons.

### CRT-004 — Pebblit (Earth · Common)
- **Description:** A pebble-shelled critter that curls into a ball and rolls when excited.
- **Base attributes:** P 12 · A 7 · S 11
- **Active — Dig:** Digs up *Dig Spots* (berries, coins, Essence) and tunnels through *Soft Earth* walls. Base CD 6 s, range 6 studs. **R2:** tunnels Hardened Clay. **R3:** digs a 2-spot area.
- **Passive — Treasure Nose:** Dig Spots within 40 studs sparkle.
- **Exploration utility:** Shortcuts through earth walls; alternative to Fire for Hardened Clay at R2.
- **Adult mastery:** 25 Digs.
- **Visual identity:** Baby — single round pebble with feet. Juvenile — layered stone plates. Adult — armadillo-like with mossy gemstone ridges.

### CRT-005 — Breezle (Air · Common)
- **Description:** A puff of cloud with a curly tail that drifts after anything that flutters.
- **Base attributes:** P 7 · A 14 · S 9
- **Active — Gust:** Blows away *Fog Banks* and *Leaf Piles*, spins *Windmills*, pushes light crates. Base CD 4 s, range 16 studs. **R2:** pushes medium crates; gust length ×1.5. **R3:** clears fog in a 30-stud radius.
- **Passive — Tailwind:** +8% player walk speed (does not stack).
- **Exploration utility:** Windmill puzzles; reveals objects hidden under leaves.
- **Adult mastery:** 25 Gusts.
- **Visual identity:** Baby — tiny cloud. Juvenile — feathered cloud wings. Adult — graceful cloud-fox with swirl tail.

### CRT-006 — Zappip (Electric · Uncommon)
- **Description:** A squirrel-sized critter with crackling static fur; stores sparks in its cheeks.
- **Base attributes:** P 11 · A 15 · S 10
- **Active — Spark Link:** Powers an *Ancient Conduit* for 20 s. Base CD 8 s, range 12 studs. **R2:** chains to 2 conduits. **R3:** chains to 3 conduits, 40 s.
- **Passive — Static Recall:** Other equipped creatures' cooldowns −10%.
- **Exploration utility:** Activates ruins mechanisms and lifts.
- **Adult mastery:** 25 Spark Links.
- **Visual identity:** Baby — puff with zigzag tail. Juvenile — lightning-stripe fur. Adult — sleek with glowing cheek pouches and tail coil.

### CRT-007 — Frostling (Ice · Uncommon)
- **Description:** A small snow-sprite with crystalline antlers, always slightly chilly to the touch.
- **Base attributes:** P 10 · A 10 · S 16
- **Active — Frost Step:** Freezes a water surface into an 8×8-stud ice platform for 20 s. Base CD 7 s, range 14 studs. **R2:** freezes a 24-stud bridge line. **R3:** 45 s duration; freezes small waterfalls into climbable ice.
- **Passive — Cool Footing:** Ice platforms last +50%.
- **Exploration utility:** Crossing the Brook/Mirror Lake; alternative to glide for water gaps.
- **Adult mastery:** 25 Frost Steps.
- **Visual identity:** Baby — snowball with nubby antlers. Juvenile — frosted fur and longer antlers. Adult — elegant deer-sprite with ice-crystal antlers.

### CRT-008 — Mossback (Earth · Uncommon)
- **Description:** A slow, kind tortoise with a garden growing on its shell.
- **Base attributes:** P 16 · A 7 · S 13
- **Active — Heave:** Pushes a *Boulder* onto plates or into gaps, or turns a *Crank* (one Heave = one crank turn; conduits need 3 turns). Base CD 7 s, range 8 studs. **R2:** moves Giant Boulders. **R3:** turns *Cranks* twice as fast and pushes two boulders.
- **Passive — Steady Shell:** Boss knockback reduced by 50%.
- **Exploration utility:** Pressure-plate puzzles; Earth alternative for conduit cranks; boss Phase 1.
- **Adult mastery:** 25 Heaves.
- **Visual identity:** Baby — palm-sized with a single sprout. Juvenile — mossy shell with flowers. Adult — large, with a small tree on its shell.

### CRT-009 — Glowcap (Nature · Uncommon)
- **Description:** A shy mushroom creature whose cap glows softly in the dark.
- **Base attributes:** P 9 · A 11 · S 16
- **Active — Lumen Spores:** Lights a 25-stud radius in darkness for 30 s and reveals glowing glyphs. Base CD 9 s. **R2:** radius 40. **R3:** spores follow the player.
- **Passive — Night Bloom:** A 20-stud light circle around the player in dark zones.
- **Exploration utility:** Whisperwood Hollow navigation (alternatives: Fire lanterns, Light).
- **Adult mastery:** 25 Lumen Spores.
- **Visual identity:** Baby — button mushroom. Juvenile — spotted cap and tiny arms. Adult — tall cap with bioluminescent frills.

### CRT-010 — Gliderwing (Air · Rare)
- **Description:** A lightweight sugar-glider-like flyer with patterned wing membranes.
- **Base attributes:** P 11 · A 18 · S 13
- **Active — Updraft:** Creates an updraft at the player's position: lift 18 studs, then glide. Base CD 10 s. **R2:** lift 28 studs. **R3:** lift 36 studs, +20% glide speed.
- **Passive — Long Glide:** Glide distance +30%.
- **Exploration utility:** Windy Cliffs high ledges; water-gap alternative to Ice; Sky Kingdom preview.
- **Adult mastery:** 25 Updrafts.
- **Visual identity:** Baby — fluffy with folded flaps. Juvenile — patterned wings. Adult — wide, kite-like wings with tail ribbons.

### CRT-011 — Rivertail (Water · Rare)
- **Description:** A playful river otter-like creature that carries a shiny pebble everywhere.
- **Base attributes:** P 13 · A 15 · S 14
- **Active — Dive Bubble:** Wraps the player in a bubble allowing underwater swimming for 30 s. Base CD 12 s. **R2:** 45 s, faster swimming. **R3:** 60 s, lights the surroundings underwater.
- **Passive — Deep Lungs:** Dive duration +50%.
- **Exploration utility:** Mirror Lake Grotto (optional hidden area and nest).
- **Adult mastery:** 25 Dive Bubbles.
- **Visual identity:** Baby — round pup with flipper paws. Juvenile — streamlined with wave markings. Adult — long, with a flowing fin-tail.

### CRT-012 — Cindermole (Fire · Rare)
- **Description:** A mole with warm glowing claws that tunnels through clay like butter.
- **Base attributes:** P 18 · A 10 · S 14
- **Active — Burrow Blaze:** Melts through *Hardened Clay* walls and *Amber Seals*. Base CD 8 s, range 6 studs. **R2:** creates a temporary tunnel shortcut (30 s). **R3:** melts two seals at once.
- **Passive — Ore Sense:** Glimmer Nest chime radius +15 studs.
- **Exploration utility:** Pebble Quarry secrets; Ember Pass foreshadowing.
- **Adult mastery:** 25 Burrow Blazes.
- **Visual identity:** Baby — fuzzy with tiny glowing claws. Juvenile — goggles-like eye markings. Adult — broad with lava-vein patterns.

### CRT-013 — Voltstag (Electric · Epic)
- **Description:** A majestic stag whose antlers arc with gentle lightning.
- **Base attributes:** P 18 · A 18 · S 12
- **Active — Thunder Dash:** Player dashes 30 studs; powers all conduits along the path. Base CD 9 s. **R2:** breaks Storm Crystals. **R3:** dash 45 studs, leaves a 5 s speed trail for nearby players.
- **Passive — Storm Herald:** +10% Power to all your equipped creatures during boss encounters.
- **Exploration utility:** Fast traversal; multi-conduit puzzles.
- **Adult mastery:** 25 Thunder Dashes.
- **Visual identity:** Baby — fawn with spark spots. Juvenile — budding antlers. Adult — tall stag with forked lightning antlers.

### CRT-014 — Lumiwisp (Light · Epic)
- **Description:** A floating lantern spirit that hums ancient melodies.
- **Base attributes:** P 12 · A 16 · S 20
- **Active — Truthlight:** Reveals invisible *Spirit Platforms* and glyph doors within 30 studs for 20 s. Base CD 10 s. **R2:** 45-stud radius. **R3:** platforms stay solid 10 s after the light fades.
- **Passive — Guiding Light:** Spirit Platforms within 15 studs stay revealed.
- **Exploration utility:** Hidden paths in Ruins and Hollow; boss weak-point reveal.
- **Adult mastery:** 25 Truthlights.
- **Visual identity:** Baby — candle-flame wisp. Juvenile — lantern-shell body. Adult — ornate floating lantern with ribbon trails.

### CRT-015 — Verdantis (Nature · Legendary)
- **Description:** The ancient guardian of Green Valley, a gentle drake whose wings are woven from living leaves.
- **Base attributes:** P 20 · A 16 · S 20
- **Active — Bloom Bridge:** Grows a living bridge across *Chasm Roots* (up to 60 studs) for 60 s; also clears any bramble. Base CD 12 s. **R2:** 90 s and two bridges. **R3:** 120 s duration; the bridge blooms with flowers visible to other players (usable only by the owner — see OQ-018).
- **Passive — Valley's Blessing:** +10% creature XP for all equipped creatures (does not stack).
- **Exploration utility:** Shortcut bridges across the valley; Heartwood Ledge secret.
- **Adult mastery:** 25 Bloom Bridges.
- **Visual identity:** Baby — sapling-dragon hatchling. Juvenile — leaf-wing buds. Adult — majestic drake with flowering crown and leaf wings.
- **Deterministic route:** Granted at 14/14 non-legendary species registered ([EGG_SYSTEM §9](EGG_SYSTEM.md#9-guaranteed-progression--deterministic-routes-p)).

## 7. Cross-references

[CREATURE_SYSTEM](CREATURE_SYSTEM.md) · [EGG_SYSTEM](EGG_SYSTEM.md) · [EVOLUTION_SYSTEM](EVOLUTION_SYSTEM.md) · [GREEN_VALLEY](GREEN_VALLEY.md) · [ART_DIRECTION](../03-experience/ART_DIRECTION.md)

## 8. Assumptions

- A-CAT-1: Glide and underwater swimming can be implemented with acceptable effort (complexity flagged in [MVP_SCOPE §6](../01-product/MVP_SCOPE.md#6-complexity-validation)).
- A-CAT-2: Names are provisional pending trademark/originality check.

## 9. Open questions

- OQ-018: Should Verdantis R3 bridges be truly shared (usable by others), given per-player puzzle state? Current text: shared *visual*, usable only by the owner.
