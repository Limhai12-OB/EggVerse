# assets/

Exported **reusable** Roblox models (`.rbxm` / `.rbxmx`) kept under version control, e.g. creature rigs, cosmetic parts, egg models.

- The live copies used at runtime are Studio-managed in `ReplicatedStorage.Assets` (not synced by Rojo — ADR-0002).
- Naming follows [ASSET_PIPELINE](../docs/06-architecture/ASSET_PIPELINE.md): `CRT-001_Sproutling_S1.rbxm`, `CSM-002_Crystal.rbxm`, `EGG-MEADOW.rbxm`.
- Original or verifiably licensed assets only; no scripts inside models; record third-party assets in `LICENSES.md`.
- Place files (`.rbxl`, `.rbxlx`) are git-ignored and must not be committed.

Folders (create as needed): `models/creatures`, `models/cosmetics`, `models/eggs`, `models/props`.
