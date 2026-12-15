# EggVerse — Ability Framework

| Field | Value |
|---|---|
| Document ID | EV-ARC-008 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Technical design for creature abilities interacting with the world: verbs, interactable types, validation, the Two-Solution Rule, cooldowns and personal puzzle state.

## 2. Scope

Implemented: content data (`Shared/Content/Abilities.luau`, `World.luau`) and **build-time validation** (`ContentValidator`, including Two-Solution checks). Runtime AbilityService is designed only.

## 3. Model

```text
Ability (ABL-###) ── has ──> Verbs { Burn, Melt, Soak, Freeze, Push, Dig, Grow, Activate,
                                     Gust, Fly, Swim, Illuminate, Reveal, Dash, Span }
Interactable type (BrambleKnot, SoftEarth, ConduitGate, …)
     ── accepts ──> { verb, minRank } list
World object (tagged Part/Model) ── is an instance of ──> Interactable type (+ puzzle id)
```

- **Verbs decouple abilities from objects.** A new creature only needs a verb list; a new object only needs an `accepts` list. No ability-specific code per object.
- **Rank** = creature stage (1 Baby, 2 Juvenile, 3 Adult). `minRank` lets stronger versions of a verb solve harder variants (e.g., `ConduitVault` requires Activate rank 2).

## 4. Runtime flow (designed)

1. Client targets an object (highlight shows which equipped creatures can affect it — computed locally from public content data).
2. `RequestUseAbility { instanceId, targetId }`.
3. Server: creature owned & equipped → species ability → verbs; target exists in WorldService registry → interactable type; find first verb accepted with `rank ≥ minRank`; check range (ability `rangeStuds` + slack) from character root to target pivot; check cooldown (server clock); check personal puzzle state allows transition.
4. Apply: update the **player's personal state** (e.g., `BrambleKnot → Cleared` for 30 s or permanently if it is a puzzle step), start cooldown, increment `abilityUses`, emit `AbilityApplied` (QuestService, ProgressionService listen).
5. Respond with new state; client plays the VFX and changes the object's local appearance/collision.

**Shared/global objects** (e.g., P-16 shared conduit, boss mechanics) are server-owned instances whose state change replicates to everyone.

## 5. Personal state & collision

Personal puzzle objects are present for all players on the server; the *solved* presentation is applied client-side for the solving player (local collision toggles, e.g., a cleared bramble's barrier part is removed locally). Server validation remains authoritative for rewards: progress beyond a gate that the server considers closed grants nothing (rewards are tied to server-validated puzzle state, not to position).

## 6. Two-Solution Rule (D-006) — validation

`ContentValidator.validate` enforces at build time (CI) and at boot (non-production):

| Rule | Check |
|---|---|
| Main-path puzzles (`mainPath = true`) | ≥ 2 distinct **elements** among solver species **and** at least one **Common** species solves it at **rank 1** |
| P-01 tutorial | each of the 3 starters (Sproutling, Emberpup, Puddlet) can solve it |
| Optional puzzles | at least one solver at rank 1 (no unsolvable content) |
| All puzzles | interactable type exists; every referenced ability/verb exists |

`ContentValidator.solversFor(bundle, interactableType, rank)` is also used by the client highlight and by designers to audit coverage. Current content passes all rules (see Lune `Content.spec`).

## 7. Cooldowns

`effective = baseCooldownSeconds × stage multiplier` (per CREATURE_SYSTEM). Stored in session memory per (player, instanceId). Clients show predicted rings; server is authoritative (`OnCooldown` response includes nothing that reveals other state).

## 8. Adding content (checklist)

1. Add/extend verbs in `Types/Content.luau` (only if the existing 15 cannot express it).
2. Add the ability to `Abilities.luau`, species to `Creatures.luau`.
3. Add interactable type `accepts` entries to `World.luau`.
4. Tag the world object in Studio (see [WORLD_ARCHITECTURE](WORLD_ARCHITECTURE.md)).
5. Run `scripts/check.sh test` — the validator will fail if a main-path puzzle lost its second solution.

## 9. Open questions

- None new.
