# EggVerse — Asset Pipeline

| Field | Value |
|---|---|
| Document ID | EV-ARC-010 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

How 3D models, rigs, animations, textures, audio and VFX are created, named, imported, versioned and licensed — supporting reusable modular models and original placeholder assets [WA-3].

## 2. Principles

- **Original assets only.** No copyrighted creature designs; no Toolbox *scripts*; Toolbox meshes only if the license/creator is verified and the asset contains no scripts (checked in Explorer before use) — preference is to avoid them entirely.
- **Placeholders first.** Every creature starts as a primitive/blocky placeholder that satisfies the rig standard, so gameplay can be built before final art.
- **Reuse over uniqueness** (ART_DIRECTION): shared body archetypes, swappable parts, palette-driven variety.

## 3. Rig standard [P]

| Item | Standard |
|---|---|
| Root | `Model` with `PrimaryPart = Root` (invisible, non-colliding, anchored = false) |
| Archetypes | Quadruped, Biped-small, Flyer, Floater (shared skeleton per archetype) |
| Attachments | `HeadAttachment`, `BackAttachment`, `TrailAttachmentA/B`, `AuraAttachment`, `NameplateAttachment` — required for universal cosmetics |
| Animation | `AnimationController` + `Animator`; clips: Idle, Walk, Run, Jump, Ability, Happy, Hatch |
| Scale | Baby 1.0, Juvenile 1.25, Adult 1.5 via `Model:ScaleTo` |
| Collision | Followers `CanCollide = false`, `CanQuery = false`, `CanTouch = false`; massless |
| Budget | see [PERFORMANCE_STRATEGY](PERFORMANCE_STRATEGY.md) |

## 4. Storage & naming

| Asset | Location at runtime | Name pattern |
|---|---|---|
| Creature models | `ReplicatedStorage.Assets.Creatures` (client needs them) | `CRT-001_Sproutling_S1` (stage) |
| Cosmetic parts | `ReplicatedStorage.Assets.Cosmetics` | `CSM-002_Crystal` |
| Eggs | `ReplicatedStorage.Assets.Eggs` | `EGG-MEADOW` |
| VFX | `ReplicatedStorage.Assets.VFX` | `VFX_Hatch_Rare` |
| Server-only props | `ServerStorage.Assets` | — |

`ReplicatedStorage.Assets` is **Studio-managed** (not in the Rojo project) to keep binary assets out of the code sync. Reusable models are exported as `.rbxm` into `assets/models/…` for version history (allowed by `.gitignore`); large or frequently-changing world pieces stay in the place file only.

## 5. Import workflow

1. Model in Blender (free) or build in Studio from parts.
2. Import via the 3D Importer; check triangle count, materials, pivot, scale.
3. Add required attachments; run the rig checklist (§3).
4. Upload meshes/images/animations to the experience owner (user or group) so IDs work in published servers.
5. Place under `ReplicatedStorage.Assets.*` with the naming pattern; export `.rbxm` to `assets/` if reusable.
6. Reference by **name/content ID** in content config (species → model name), never hard-coded asset IDs in logic.

## 6. Audio & licensing

Use Roblox-uploaded audio the experience owner has rights to (own creations or Roblox-licensed library). Track every third-party asset in `assets/LICENSES.md` (created when the first third-party asset is added): name, source, license, creator, date.

## 7. Open questions

- None new (art style questions remain in Phase 1 ART_DIRECTION).
