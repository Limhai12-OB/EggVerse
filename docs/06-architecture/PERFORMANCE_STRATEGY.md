# EggVerse — Performance Strategy

| Field | Value |
|---|---|
| Document ID | EV-ARC-011 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

> **All numbers are provisional budgets. None has been measured or achieved yet.** They are targets for the vertical slice to validate on real devices.

## 1. Purpose

Budgets and techniques that keep EggVerse smooth for 12 players [WA-8] on mobile-first hardware.

## 2. Target devices (provisional)

| Tier | Example | Target |
|---|---|---|
| Low | ~3–4 GB RAM Android phone | 30 FPS stable, client memory < 1.2 GB |
| Mid | recent iPhone / mid Android | 60 FPS typical |
| Desktop | any | 60 FPS |

## 3. Budgets (provisional)

| Area | Budget |
|---|---|
| Server heartbeat | ≥ 55 Hz with 12 players (≈ < 10 ms Luau work per frame avg) |
| Server memory | < 2.5 GB |
| Network | < 50 KB/s per client average (receive), spikes < 200 KB/s on join |
| Remote calls | ≤ ~10 requests/s per player steady state (rate limits enforce upper bound) |
| Followers | 36 (12 × 3) visible max; LOD: full anim < 60 studs, simplified < 150 studs, hidden beyond; "otherCreatures" setting can reduce to 12 or 0 |
| Creature model | ≤ 2,000 triangles, ≤ 3 textures (512²), ≤ 20 parts |
| VFX | ≤ 400 active particles (low tier ≤ 150); reduced motion disables non-essential VFX |
| UI | ≤ 1 full-screen overlay at once; no per-frame UI rebuilds |
| Draw calls / instances | world zones tuned with streaming; target < 60k instances streamed-in on low tier |

## 4. Techniques

- **Client-simulated followers**: no server physics; position derived from owner's character each frame using simple follow logic (lerp + ground raycast every few frames), animations local.
- **Personal state client-side**: eggs and puzzle visuals are local objects → no replication cost for other players.
- **StreamingEnabled** (WORLD_ARCHITECTURE §7).
- **Batching**: state deltas coalesced per frame (`StateDelta` sends one message with many changes).
- **Event-driven over polling**; any loop uses `task.wait` intervals ≥ 0.1 s, staggered per player.
- **Object pooling** for VFX and egg visuals.
- **No per-frame `Instance.new`**; reuse.
- **Graphics tiers** chosen from `UserSettings().GameSettings.SavedQualityLevel` + device type, adjustable in settings.

## 5. Measurement plan

| Tool | What |
|---|---|
| Studio MicroProfiler (client & server) | frame time breakdown |
| Developer Console (F9) — Memory, Network, Server Stats | memory, KB/s, heartbeat |
| Script Profiler | hot functions |
| Studio "Start" with 12 local players | load test approximation |
| Real device tests (owner's phone + one low-end Android) | FPS, memory, thermal |

Results are recorded in `docs/07-engineering/` test reports at each milestone. No result is claimed before it is measured.

## 6. Open questions

- OQ-029: Which concrete low-end device(s) are available for testing?
