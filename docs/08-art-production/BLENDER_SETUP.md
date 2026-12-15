# EggVerse — Blender Setup

| Field | Value |
|---|---|
| Document ID | EV-ART-007 |
| Version | 0.1.0 |
| Status | Active (Prompt 06) |
| Last updated | 2026-12-15 |

## 1. Purpose

How Blender is installed, found and verified for the EggVerse asset pipeline ([ASSET_PIPELINE_BLENDER](ASSET_PIPELINE_BLENDER.md)). Agents and people use the same steps.

## 2. Requirements

| Item | Requirement |
|---|---|
| Blender | **4.2 or newer** (the pipeline uses slotted actions and the built-in FBX + glTF add-ons); free from blender.org |
| Host Python | `python3` 3.9+ (stdlib only) to run `evtool.py`; CI uses it without Blender |
| Disk | ~10 MB for the tracked outputs of the 3 prototype assets; staging builds are temporary |
| Network | None at build time. No add-ons, no paid services, no AI generation |

Never install Blender with administrator credentials supplied to an agent, and never bypass macOS Gatekeeper. If Blender is missing, the owner installs it from blender.org (drag `Blender.app` to `/Applications` or `~/Applications`).

## 3. Verified environment (2026-12-15)

Recorded with `python3 assets/blender/scripts/evtool.py doctor`. The full local report is written to `assets/blender/reports/environment.local.json`, which is git-ignored because it contains machine paths.

| Item | Value |
|---|---|
| Blender | **5.3.0**, build hash `02f0899d78e3` (built 2026-11-10) |
| Location | `/Applications/Blender.app/Contents/MacOS/Blender`, found via Spotlight (bundle id `org.blenderfoundation.blender`). Already installed; the agent installed nothing |
| Architecture | Mach-O 64-bit arm64 (native Apple Silicon) |
| Bundled Python | 3.13.13; numpy 2.3.4 bundled. The pipeline uses **only** Blender's bundled Python for `bpy`, never a system `bpy` |
| Exporters / importers | FBX ✓ / ✓ · glTF 2.0 (GLB) ✓ / ✓ |
| Render engines | `BLENDER_EEVEE` (used for previews). Workbench is not listed by this build's engine enum, so `--quick` uses low-sample EEVEE |
| GPU query | Not available in background mode (`gpu` module raises in `-b`); renders still work (EEVEE on Metal) |
| Background launch | 1.1–1.6 s (`-b --factory-startup`) |
| Host | macOS 26.6.2, Apple M4, 16 GB RAM; host Python 3.15.2 |
| Limits | 16 GB unified memory: builds run **sequentially**; previews 512 px / 16 samples (default) or 256 px / 8 samples (`--quick`) |

## 4. How Blender is found (no hard-coded paths)

`evtool.py` tries, in order:

1. `$BLENDER_BIN` (any absolute path to the Blender executable);
2. `blender` on `PATH`;
3. macOS Spotlight (`mdfind` on the bundle id);
4. `/Applications/Blender.app` and `~/Applications/Blender.app` (Windows: `C:\Program Files\Blender Foundation\Blender*`; Linux: `/usr/bin`, `/snap/bin`, `~/blender`).

If nothing is found, the command exits with code **2** and prints every location it tried.

## 5. Verify

```bash
python3 assets/blender/scripts/evtool.py doctor     # version, Python, exporters, timing → exit 0
BLENDER_BIN=/path/to/Blender python3 assets/blender/scripts/evtool.py doctor   # explicit override
```

`doctor` fails (exit 2) when Blender is older than 4.2 or the FBX or glTF exporter is missing.

## 6. Blender MCP (optional): evaluated, not installed

| Question | Finding |
|---|---|
| What exists | Community projects (most widely used: `ahujasid/blender-mcp`, plus many forks and PyPI variants). Each is a Blender add-on that opens a local TCP socket (commonly `localhost:9876`) and a separate MCP server process that forwards an agent's commands. |
| Capability | They expose scene editing **and arbitrary Python execution** inside Blender. Any local process that can reach the port can run code with the user's permissions. |
| Official status | blender.org publishes a page about connecting LLMs to Blender. The agent could not read it (HTTP 403 to automated fetches), so its contents are **unverified**. Search snippets say it warns that external tools must be downloaded manually and requires Blender 5.1+. |
| Network | Localhost by default; some variants offer optional third-party 3D-generation APIs (paid or external, so not allowed here). |
| Decision | **Not installed** (D-063). The pipeline does not need it: headless `blender -b --python` with versioned scripts is deterministic, reviewable and works in automation. Re-evaluate only with the owner's approval, a pinned release, a localhost-only bind, and arbitrary-code tools disabled. |

## 7. Cross-references

[BLENDER_AGENT_WORKFLOW](BLENDER_AGENT_WORKFLOW.md) · [ASSET_PIPELINE_BLENDER](ASSET_PIPELINE_BLENDER.md) · [BLENDER_PRODUCTION_PLAN](BLENDER_PRODUCTION_PLAN.md)
