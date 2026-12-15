# EggVerse — Environment Art Guide (Green Valley)

| Field | Value |
|---|---|
| Document ID | EV-ART-003 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review (D-059) |
| Last updated | 2026-12-15 |

## 1. Purpose

This guide sets the visual direction for Green Valley, beginning with the slice area. It is **direction only**: the Studio world is not modified by Prompt 05 (world lives in Studio, see AGENTS.md).

**Sheets:**

| Sheet | Shows |
|---|---|
| `design/environment/green-valley-top-down.svg` | Slice layout |
| `view-arrival.svg` | Player view on arrival |
| `view-bramble-knot.svg` | Player view at the Bramble Knot |
| `environment-kit.svg` | Prop kit |

## 2. Baseline review (Studio capture, 2026-12-15)

| Observed today | Direction |
|---|---|
| Square floating-island edge visible from the meadow | Organic shoreline, reed beds, mist ring and distant hill silhouettes; never a straight edge in view |
| Uniform, repeated hills (same radius) | At least 3 radii per hill group, overlapping layers, with darker, desaturated colour as distance grows |
| Slab cliffs that read as walls | Stacked, rounded strata with grass caps and a soft top highlight |
| Blue-grey cube rocks | Irregular, mossy rocks in 4–6 variants, warm grey #B5ADA0 |
| Ball-shaped creature followers | Species models (see CREATURE_ART_GUIDE) |
| Egg pads read clearly | Keep the warm pad, softened to a ring |

## 3. Slice layout intent (top-down sheet)

1. **Spawn → Sunrise Village:** the Hatchery roof and the Egg Meadow sign are visible on arrival, so the first goal is shown by the world itself.
2. **Egg Meadow:** a soft bowl slightly below the path. Six egg spots, placed irregularly, never in a grid.
3. **Sprout Path:** an S-bend with lantern posts about every 30 studs as breadcrumbs, and one long sight-line to the Knot.
4. **Bramble Knot gate:** a narrow rock gate makes the block unmistakable. The purple thorns contrast with the greens.
5. **Reward glade:** a sunlit clearing with warmer light, flowers, and the chest on a stump. This is the visual payoff.
6. **Future spaces:** Babbling Brook and the Windy ridge are visible as promises but not reachable.

## 4. Palette and lighting

- **Greens:** grass #86C06A, near hills #9CCB82, far hills #BFDDB0 → #B9D6C8 (aerial perspective). Path #EAD6A8, rock #B5ADA0, wood #8A5A3B.
- **Saturation hierarchy:** interactables (eggs, chest, Knot, lanterns) are the most saturated; set dressing is calmer.
- **Lighting:** keep D-050 (Brightness 2.2, capped Bloom, Glass instead of Neon). A warm morning sun at ClockTime ≈ 9–10 gives long, soft shadows.

## 5. Kit and repetition rules

- Trees:
  - oak in 3 tints;
  - pine and birch.
- Other props:
  - bushes, with and without berries;
  - mossy rocks;
  - flowers and fungi;
  - lantern post, signboard, reward chest;
  - Bramble Knot.
- Each prop has a darker base and a soft top highlight; no photoreal textures.
- The same prop appears at most 3 times in one view unless rotated or scaled by ±15 % or more.
- At most 150 visible props in the slice view; instance everything from the kit.

## 6. Bramble Knot colour (D-059)

ART_DIRECTION describes a "purple-thorned knot", but the slice uses brown/red. **Proposal:** align the slice to purple (#7D4E8C vines, #CFC2F2 thorns), because it is a unique "obstacle" colour that no plant uses. This is an owner decision; no Studio change has been made.

## 7. Cross-references

- [GREEN_VALLEY](../02-game-design/GREEN_VALLEY.md)
- [WORLD_ARCHITECTURE](../06-architecture/WORLD_ARCHITECTURE.md)
- [PERFORMANCE_STRATEGY](../06-architecture/PERFORMANCE_STRATEGY.md)
- [ASSET_PRODUCTION_CATALOG](ASSET_PRODUCTION_CATALOG.md)
