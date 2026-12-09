# P6 onboarding wall card cycle (D-404)

Date: 2026-12-07. Figma: no new read. The Master Game Compact Card FIG-068 (`18457:14096`) was already mapped in W0 and P5.

## Layering

Onboarding may not import games, because `tool/check_architecture.dart` allows only `home:games`, `games:missions` and a few other feature edges.
Following ADR-DS-02, `GameCompactCard` moved unchanged to L2 `lib/shared/widgets/game_compact_card.dart`.
`games.dart` re-exports it. A registry entry was added in `implementations-added.json`.

## Before / After

| | Before | After |
|---|---|---|
| Class | private `_GameCard` (Home tokens, HTML shadow) | L2 `GameCompactCard`, Detailed |
| Geometry | 120, r16, gap 8 | same |
| Shadow | HTML drop shadow under the art | none (Master) |
| Reward | baked into the art | baked into the art; card reward slot empty |

Evidence (Dark, DPR 1, reduced motion so the wall holds still): `p6-onboarding-card-before-after/p6-onboarding-card-{before,after}-{en,fa}.png`.

Severity: low.

## Unchanged

- Wall marquee and fade timing.
- Sample copy (ARB).
- Navigation.

## Follow-up (P7)

These are unused now:

- the ARB key `onboardingRegisteredMark`;
- the HTML tokens `obCardShadowAlpha`, `obCardShadowY` and `obCardShadowBlur`.
