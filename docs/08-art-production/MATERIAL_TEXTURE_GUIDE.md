# EggVerse — Material & Texture Guide

| Field | Value |
|---|---|
| Document ID | EV-ART-013 |
| Version | 0.1.0 |
| Status | Active (Prompt 06) |
| Last updated | 2026-12-15 |

## 1. Approach: one palette atlas per asset (D-065)

Roblox meshes take **one material** and **one UV set**. Each asset therefore gets:
- one material `M_<Model>`, shared by its meshes;
- one small albedo atlas `T_<Model>_Albedo.png`: flat 32-px colour cells on a power-of-two grid (2×2 = 64², 4×4 = 128², 8×8 = 256²);
- face UVs packed into the centre 30 % of their colour cell, so mip-mapping never bleeds colours.

This fits the flat/gradient style ([ART_DIRECTION](../03-experience/ART_DIRECTION.md)) and is tiny: ~1.2 KB per texture. The prototypes use 128² atlases (budget: creatures 512, eggs 256).

## 2. Library (`assets/blender/materials/library.json`)

Families carry the intended surface values; swatches carry sRGB colours from the design tokens and concept art.

| Family | Roblox fallback material | Roughness | Metal | Notes |
|---|---|---|---|---|
| grass | SmoothPlastic | 0.9 | 0 | accents only; terrain stays Roblox Grass |
| foliage | SmoothPlastic | 0.8 | 0 | leaves/sprouts; light top, dark base |
| wood | Wood | 0.85 | 0 | warm browns, no grain texture at this scale |
| stone | Slate | 0.9 | 0 | blue-grey, rounded shapes |
| soil | Ground | 1.0 | 0 | paths, planters |
| creature-skin | SmoothPlastic | 0.65 | 0 | satin; belly one step lighter |
| eggshell | SmoothPlastic | 0.45 | 0 | slight sheen |
| water | Glass (transparency 0.35) | 0.1 | 0 | use Water terrain for volumes |
| fire | Neon / emissive 1.0 | 0.5 | 0 | keep small |
| magic | Neon / emissive 0.8 | 0.3 | 0 | Spark and rarity accents |
| detail | SmoothPlastic | 0.6 | 0 | eyes, outlines |
| debug | SmoothPlastic | 0.6 | 0 | calibration only |

Add colours by adding swatches. Unknown swatch names fail the build.

## 3. Rules

- **No metalness on organics.** One roughness value per asset (the material uses the swatch average). Per-surface roughness, if ever needed, means a baked 8-bit roughness map.
- **Textures:**
  - PNG, sRGB albedo, power of two;
  - ≤ 1024² (platform), category budgets in [ASSET_PIPELINE_BLENDER §5](ASSET_PIPELINE_BLENDER.md#5-geometry-standards-and-budgets);
  - Roblox guidance is 256² for ~5-stud objects, 512² for 10 studs.
- **Transparency:** avoid on creatures (sorting issues); Puddlet's shell ≤ 0.15 is a separate mesh. Water uses terrain.
- **Emissive:** a SurfaceAppearance emissive mask (8-bit, single channel) or Neon parts; never on large areas. Reduced motion means no pulsing faster than 1 Hz.
- **Normals:** smooth shading on organic parts, flat on hard props. Normal maps only for large props (OpenGL tangent space, per Roblox).
- **SurfaceAppearance:** optional, later (PBR). The albedo atlas becomes `ColorMap`; add `RoughnessMap` / `NormalMap` / emissive mask only when they add value at play distance.
- **Baking:** none needed for palette assets. Painted gradients (Prompt 05 concepts) would be baked into a 256–512² albedo in B-2, still one material.
- **Embedding:** FBX exports embed the atlas (Path Mode Copy + Embed). The `.blend` packs it.
