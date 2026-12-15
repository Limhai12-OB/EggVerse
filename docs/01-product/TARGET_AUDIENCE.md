# EggVerse — Target Audience

| Field | Value |
|---|---|
| Document ID | EV-PRD-003 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Describe who EggVerse is for, what each group needs, and the design constraints that follow — especially the obligations that come with a young audience.

## 2. Scope

Player segments, motivations, device profile, safety and accessibility implications. UI specifics live in [UI_UX_REQUIREMENTS](../03-experience/UI_UX_REQUIREMENTS.md).

## 3. Audience statement [C]

EggVerse targets **children, teenagers, and adults** on **desktop, mobile, tablet, and console**. It must be accessible to casual players while offering strategic depth for experienced players.

## 4. Segments [P]

| Segment | Est. age | Share (hypothesis) | Core motivation | What they need | Design response |
|---|---|---|---|---|---|
| **Young Explorers** | 7–10 | 30% | Cute creatures, surprise, "I found it!" | Very clear goals, icons over text, no failure punishment | Quest tracker with arrow guidance, voiceless pictogram hints, no death penalty |
| **Collectors** | 10–15 | 40% | Completing the index, rare finds, showing off | Visible goals, transparency, cosmetics | Collection index with silhouettes, pity meter, showcase/inspect |
| **Adventurers** | 12–18 | 20% | Puzzles, secrets, co-op boss | Optional challenge, hidden areas | Hidden nests, Ranger Trials, boss phases |
| **Casual Adults / Co-players** | 18+ (incl. parents) | 10% | Relaxed play, playing with kids | Respectful economy, no pressure | No timers-for-money, co-op without competition |

Segment shares are hypotheses to be replaced with analytics after soft launch.

## 5. Player motivations mapped to systems [P]

```mermaid
flowchart LR
  Discovery[Discovery] --> Nests[Hidden nests & puzzles]
  Collection[Collection] --> Index[Collection index]
  Mastery[Mastery] --> Evo[Evolution & ability ranks]
  Expression[Self-expression] --> Cos[Cosmetics & names]
  Social[Social] --> Boss[Co-op boss & Egg Storm]
```

## 6. Device profile [C — devices] / [P — priorities]

| Device | Expected share (hypothesis) | Key constraints |
|---|---|---|
| Mobile phone | ~55% | Small screens, touch, thermal/memory limits, intermittent connections |
| Desktop | ~25% | Keyboard/mouse; largest screens |
| Tablet | ~12% | Touch, larger layouts |
| Console | ~8% | Gamepad only, 10-foot UI, no free-text input assumptions |

**Requirement TA-R-001 [P]:** All flows must be designed mobile-first and verified on the lowest-spec supported phone tier defined in the technical phase.
**TA-R-002 [P]:** All flows must be fully completable with a gamepad (no mouse-only interactions).

## 7. Safety obligations for a young audience [P]

- **TA-R-003:** All player-entered text (creature names) must pass Roblox's text filtering before being stored or shown to others. This is a Roblox platform requirement and treated as confirmed for implementation.
- **TA-R-004:** No off-platform links, no requests for personal information, no social features beyond those Roblox provides (chat governed by Roblox settings).
- **TA-R-005:** No gambling-like mechanics tied to Robux; no paid random items (see [MONETIZATION_STRATEGY](../04-business/MONETIZATION_STRATEGY.md)).
- **TA-R-006:** No fear-of-missing-out on power: limited-time content may only be cosmetic and must return in a later rotation (see [LIVE_OPERATIONS](../04-business/LIVE_OPERATIONS.md)).
- **TA-R-007:** Content tone suitable for the broadest Roblox maturity label achievable (target: "Minimal"); bosses are whimsical, no gore, no realistic violence. Final label depends on Roblox's questionnaire (OQ-002).

## 8. Readability & comprehension [P]

- Reading level of UI and quest text: target ≈ age 8 (short sentences, common words).
- Every instruction pairs text with an icon or visual cue.
- Adults must not find the presentation childish: the art direction is "storybook premium", not "toddler" (see [ART_DIRECTION](../03-experience/ART_DIRECTION.md)).

## 9. Cross-references

[GAME_VISION](GAME_VISION.md) · [UI_UX_REQUIREMENTS](../03-experience/UI_UX_REQUIREMENTS.md) · [PLAYER_JOURNEY](../03-experience/PLAYER_JOURNEY.md) · [MONETIZATION_STRATEGY](../04-business/MONETIZATION_STRATEGY.md)

## 10. Assumptions

- A-TA-1: Segment sizes and device shares are hypotheses based on general Roblox audience knowledge, not project data.
- A-TA-2: Localization beyond English is not required for MVP (OQ-009).

## 11. Open questions

- OQ-002 maturity label; OQ-009 launch languages — see [OPEN_QUESTIONS](../05-management/OPEN_QUESTIONS.md).
