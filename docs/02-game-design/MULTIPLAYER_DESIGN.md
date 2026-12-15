# EggVerse — Multiplayer Design

| Field | Value |
|---|---|
| Document ID | EV-GD-011 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Define how up to 12 players share a server in a way that is cooperative, fair, and resistant to griefing.

## 2. Scope

Server size, shared exploration, visibility, egg ownership model, shared/personal world state, cooperative content, reward distribution, social features, anti-griefing, and future multiplayer features.

## 3. Server model

- **MP-R-001 [C]:** Target **12 players per server**.
- **MP-R-002 [P]:** Matchmaking prefers servers with friends; private servers (future monetization) allow invited groups.
- **MP-R-003 [P]:** No PvP of any kind. Creatures and abilities never affect other players or their creatures.

## 4. Player & creature visibility [P]

| Item | Visible to others | Notes |
|---|---|---|
| Player avatars & titles | Yes | Standard Roblox |
| Equipped creatures (up to 3 each, max 36) | Yes | Distance LOD: full model < 60 studs, simplified 60–150, hidden > 150 |
| Creature cosmetics & nicknames | Yes | Nicknames filtered for viewer |
| Personal eggs, nests, caches | No | Personal instances |
| Ability VFX | Yes (simplified for others) | Mobile can reduce others' VFX |
| Personal puzzle state | No (others see the default state) | §6 |

**Setting:** "Other players' creatures: All / One each / None" — default *All* on desktop/console, *One each* on low-end mobile.
**MP-R-004 [P]:** Creatures have no collision with other players and cannot block paths.

## 5. Egg ownership model

### 5.1 Alternatives evaluated

| Model | Pros | Cons |
|---|---|---|
| **Shared** (first to grab wins) | Feels "live"; simple | Competition and stealing; frustrates young/mobile players; camping & bots; conflicts with "others are a help" pillar |
| **Personal** (each player has own eggs) | Fair; no griefing; predictable pacing | World can feel less social; harder to create shared excitement |
| **Hybrid** (personal standard eggs + shared events) | Fairness of personal + shared excitement through events and shared goals | Slightly more complex to implement (per-player spawn tokens + event layer) |

### 5.2 Recommended approach — **Hybrid** [P] (D-001)

- Standard world eggs, Glimmer Nests, Sparkle Caches, berry bushes and Dig Spots are **personal instances** at shared locations.
- **Egg Storms** are shared, server-wide events: everyone in the zone gets personal eggs at an increased rate, and all collected eggs count toward a **shared server goal** that rewards all participants.
- **Boss rewards** are individual, with equal rewards above a participation threshold.

## 6. Shared vs. personal world state [P]

| State | Scope | Reason |
|---|---|---|
| Progression puzzles (P-01–P-15, P-17–P-20) | Personal | Nobody can block or undo another's progress; everyone gets the "aha" |
| Temporary ability objects (ice platforms, vine ladders, bridges) | Personal (usable by owner); others see a faded ghost | Prevents trolling (e.g., removing a bridge under someone) |
| Co-op puzzle P-16 Conduit Vault | **Shared** | Invites cooperation; resets 60 s after success |
| Boss encounter | Shared | Cooperative content |
| Egg Storm server goal | Shared counter | Social excitement |

## 7. Fair reward distribution [P]

- **Boss participation threshold:** a player qualifies if, during the encounter, they (a) dealt ≥ 2% of total damage, **or** (b) completed ≥ 1 phase objective, **or** (c) were inside the arena with input in the last 60 s for ≥ 90 s of combat.
- All qualifying players receive **identical** rewards. No MVP leaderboard or "top damage" bonus (avoids pressure on young players and rewards supportive play).
- **Egg Storm:** players who collected ≥ 3 storm eggs qualify for the shared goal reward.
- Late joiners can join a boss fight during Phase 1 and still qualify via the threshold.

## 8. Cooperative content

| Content | Players | Summary |
|---|---|---|
| Thornroot Colossus | 1–12 (scales) | See [QUEST_AND_EVENT_SYSTEM §8](QUEST_AND_EVENT_SYSTEM.md#8-cooperative-boss--thornroot-colossus) |
| Egg Storm | Server-wide | See [QUEST_AND_EVENT_SYSTEM §9](QUEST_AND_EVENT_SYSTEM.md#9-server-wide-egg-storms-p) |
| Conduit Vault (P-16) | 1–3 | Shared puzzle; solvable solo with an Electric R2+ or Voltstag |

## 9. Social features (MVP) [P]

- **Inspect:** tap/click a player to see their profile card: title, equipped creatures, index count, favorite creature (cosmetics visible).
- **Emotes:** 6 free player emotes (wave, cheer, clap, point, dance, sit) + "creature cheer" (equipped creatures perform a happy animation).
- **Quick reactions:** predefined icon reactions (👍 ❤️ 🎉 ❓) above the head — usable even where chat is disabled.
- **Chat:** standard Roblox chat with Roblox's age-based settings; no custom chat systems.
- **Celebrations:** opt-out server toasts for first Adult evolution and Egg Storm goal success.
- **Friend join:** standard Roblox join-friend support.

## 10. Anti-griefing considerations [P]

| Risk | Mitigation |
|---|---|
| Egg/resource stealing | Personal instances |
| Blocking paths with creatures/objects | No creature collision; personal ability objects |
| Undoing others' puzzles | Personal puzzle state |
| Boss sabotage/leeching | No friendly fire; participation threshold |
| Harassment | Roblox chat filtering, block/mute, report button in the player inspect card |
| Offensive creature names | Roblox text filter; report option on nameplates |
| Spam of VFX/emotes | Per-player emote cooldown (3 s); VFX quality settings |

## 11. Future multiplayer features (not MVP) [C]

| Feature | Notes for later design |
|---|---|
| **Trading** | Requires anti-scam UI (two-step confirmation, value-neutral display), trade cooldowns, account-age gating, and Roblox policy review; affects economy (inflation) |
| **Breeding** | Requires deterministic or transparent outcome rules; never sold for Robux |
| **Competitive racing** | Opt-in, cosmetic-only rewards, age-appropriate |
| **Personal islands** | Decoration-based; visit friends |
| Parties | Shared quest progress for up to 4 players (OQ-003) |

## 12. Cross-references

[EGG_SYSTEM](EGG_SYSTEM.md) · [QUEST_AND_EVENT_SYSTEM](QUEST_AND_EVENT_SYSTEM.md) · [GAME_ECONOMY §9](GAME_ECONOMY.md#9-exploit-prevention-p) · [UI_UX_REQUIREMENTS](../03-experience/UI_UX_REQUIREMENTS.md)

## 13. Assumptions

- A-MP-1: 12 players with 36 followers is within mobile performance budget with LOD (to be load-tested — R-006).

## 14. Open questions

- OQ-003 (parties), OQ-004 (chat policy beyond Roblox defaults), OQ-010 (validate 12-player boss performance), OQ-011 (boss summoning model).
