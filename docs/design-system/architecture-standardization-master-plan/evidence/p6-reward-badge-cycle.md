# P6 RewardBadge cycle (D-396), 2026-12-07

Figma Master read-only: `get_metadata` on Game Card `18451:10177` (contains a Price Tag instance `20590:271462`), `get_design_context` on that instance
(Points Small Pill: Surface Container/Highest, pad 4/6/4/4, radius 12, plate Container/Pink 16, text 12/14). The legacy node `18457:13272` does not exist in Master.

| Call site | Before | After |
|---|---|---|
| `game_compact_card.dart` | `RewardBadge.pill` | `PriceTag` Small Pill |
| `coming_soon_card.dart` | `RewardBadge.pill` | `PriceTag` Small Pill |
| `studio_event_card.dart` | `RewardBadge.pill` | `PriceTag` Small Pill |
| `game_expand_card.dart` | `RewardBadge.overlay` (scrim) | `PriceTag` Small Glass |
| `lib/shared/widgets/event_offer_card.dart` | `RewardBadge.overlay` (scrim) | `PriceTag` Small Glass |
| `quest_card.dart` (total), `quest_progress.dart` (step x2), `onboarding_quests.dart` (total) | `RewardBadge` | unchanged: no Master Price Tag twin |

Two states (owner, 2026-12-07): opaque Pill and transparent Glass. Glass keeps the Master scrim + 1px White-14 border; the Master 5px backdrop blur is
not painted on cards (D-129, E-120). `RewardBadge` lost `pill`/`overlay` (usage zero, Expand-Contract complete for them).

Before/After (Dark, DPR 1, on a media-like gradient): `p6-reward-badge-before-after/p6-reward-badge-before-after-{en,fa}.png`.
Visible change: crown plate 18 -> 16, Glass gains the border; fill and transparency unchanged.

Tests: `home_rows_test.dart` overlay cases now assert the Glass `PriceTag` (scrim colour, no `BackdropFilter`); capture test
`test/shared/widgets/p6_reward_badge_capture_test.dart` keeps the Before replica. Root suite green.
