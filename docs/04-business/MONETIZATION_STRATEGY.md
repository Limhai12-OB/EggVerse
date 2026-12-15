# EggVerse — Monetization Strategy

| Field | Value |
|---|---|
| Document ID | EV-BIZ-001 |
| Version | 0.1.0 |
| Status | Draft — Pending Owner Review |
| Last updated | 2026-12-15 |

## 1. Purpose

Define an ethical, sustainable monetization strategy based on optional cosmetic purchases [C]. **Implementation is out of scope for Phase 1** [C].

## 2. Scope

Principles, prohibited practices, candidate products, purchase UX standards, policy compliance, and success measures.

## 3. Principles [C]

1. **No pay-to-win.** Nothing purchasable affects attributes, abilities, XP, drop rates, progression speed, or access to gameplay content.
2. **No paid randomized egg purchases** — and no paid random items of any kind (D-002).
3. **No deceptive purchase interfaces.**
4. **No artificial spending pressure.**
5. **No monetization that prevents meaningful free progression.**
6. **Follow applicable Roblox community, commerce, and safety policies.**

## 4. Prohibited practices (explicit list) [P]

| Prohibited | Why |
|---|---|
| Robux → eggs, creatures, Coins, Essence, Glimmer Stones, Berries | Power/progression would become purchasable |
| XP boosts, luck boosts, auto-collect, extra equip slots, extra inventory as paid items | Pay-to-progress |
| Timers that can be skipped with Robux | Artificial pressure |
| Limited-time **power** offers; countdown sale timers | FOMO pressure |
| Purchases from within reward/celebration screens | Exploits emotional moments |
| Confirm-shaming ("No thanks, I don't like cute pets") | Deceptive |
| Paid currencies that obscure Robux prices | Deceptive |
| Random paid cosmetics ("mystery boxes") | Gambling-adjacent |
| Gifting pressure / requests to ask parents | Targets children |

## 5. Candidate products (future; post-MVP or launch per OQ-001) [P]

| Product | Type (Roblox) | Notes | Indicative Robux band* |
|---|---|---|---|
| Creature skins (premium sets) | Developer Product (non-consumable via ownership record) or Game Pass for sets | Universal skins, same rules as [COSMETIC_SYSTEM](../02-game-design/COSMETIC_SYSTEM.md) | 75–250 |
| Cosmetic effects (auras/trails/particles) | Developer Product | Visual only | 50–150 |
| Emotes (player + creature) | Developer Product | | 25–100 |
| Decorative accessories | Developer Product | Head/back attachments | 50–150 |
| Custom hatching animations | Developer Product | Replace burst VFX only; never timing/info | 75–150 |
| Private servers | Roblox private servers | Play with friends; no gameplay advantages | Roblox-set price (e.g., 100/month) |
| Personal island decorations | Future | When islands ship | TBD |
| Supporter Pack (Game Pass) | Game Pass | Cosmetic bundle + supporter title; no gameplay value | 199–399 |

\* Indicative only; final pricing requires market review.

**MON-R-001 [P]:** Every paid cosmetic must have a quality bar equal to or below earnable cosmetics in *prestige* (earnable achievement cosmetics like Golden/Galaxy/Crystal remain the most prestigious and are never sold).
**MON-R-002 [P]:** Players can preview any paid cosmetic on their own creatures before purchase.

## 6. Purchase UX standards [P]

- Robux price shown clearly on the button; one confirmation using Roblox's native purchase prompt.
- Shop is reachable only from the Style Studio and a single menu entry — **never** pops up unprompted.
- No purchase prompts during the tutorial (first 15 minutes) or inside hatch/evolution/boss reward screens.
- Clear "Owned" state; restoring ownership is automatic.

## 7. Policy compliance [C — requirement] / [P — process]

- Comply with the Roblox Terms of Use, Community Standards, monetization/commerce rules, and advertising standards in force at implementation time. Because these change, the technical/implementation phase must include a **policy re-check** before any monetized feature ships.
- Paid random items are not used; therefore odds-disclosure obligations for paid random items do not apply, but EggVerse still discloses odds for free eggs.
- Respect Roblox parental controls and spending limits; no circumvention.
- Complete the experience maturity/content questionnaire accurately (OQ-002).

## 8. Revenue model rationale [P]

Revenue expectation is lower per user than pay-to-win competitors; the strategy relies on (a) higher trust and retention, (b) a large catalog of attractive cosmetics, (c) private servers for friend groups, (d) seasonal cosmetic releases. This trade-off is accepted by design (R-011).

## 9. Success measures [P]

- Conversion and ARPPU tracked, but also: refund/complaint rate, sentiment in community channels, and retention of non-payers (must not decline after cosmetic launches).

## 10. Cross-references

[COSMETIC_SYSTEM](../02-game-design/COSMETIC_SYSTEM.md) · [GAME_ECONOMY](../02-game-design/GAME_ECONOMY.md) · [LIVE_OPERATIONS](LIVE_OPERATIONS.md) · [UI_UX_REQUIREMENTS](../03-experience/UI_UX_REQUIREMENTS.md) · [DECISION_LOG](../05-management/DECISION_LOG.md)

## 11. Assumptions

- A-MON-1: Roblox product types (Developer Products, Game Passes, private servers) remain available in their current form.

## 12. Open questions

- OQ-001: Launch MVP with a small paid cosmetic catalog, or launch fully free and add the shop in v1.1? (Recommendation: v1.1, after economy and sentiment validation.)
