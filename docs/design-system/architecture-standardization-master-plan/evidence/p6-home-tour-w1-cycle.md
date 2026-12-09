# P6 W1 Home / Tour cycle (D-402)

Date: 2026-12-07. Figma access was read-only: `get_design_context` on Master
`7P9rKyX2Qketzjwwah4peT` for Sponsored Game Card `21033:135766`, Tour Step Dot `20027:285` and
Tour Focus Ring `20047:302`. The Tour Step Dot SVG exports were read to check the stroke caps.

## 1. Sponsored Game Card (FIG-088) — done

| Before | Feature | Difference from Master |
|---|---|---|
| `SponsoredGameCard` | games | Plain meta text, no rating pill |
| `HomeSponsoredCard` | home | Verified icon in the ad badge, not on Master |

After: one L2 `SponsoredGameCard` (`lib/shared/widgets/sponsored_game_card.dart`). It has Master
geometry and Master identity (EN `20229:129995`, FA `21033:135737`). It is used in the games
catalog, the Game Details discover shelf and Home discover. Both old classes are deleted.

Evidence: `p6-sponsored-card-before-after/p6-sponsored-card-{before,after}-{en,fa}.png`.
In Before, the games card is on top and the home card is below. In After, the pressable and
non-pressable cases of the shared card are shown.

Severity: low. Game Details no longer shows the reward access label. The server still delivers
it, so no data is lost.

## 2. Daily Streak coin tag → PriceTag (FIG-029) — done

`_CoinTag` in `home_streak_card.dart` is replaced by
`PriceTag(type: coins, size: medium, style: pill)` and then deleted.

Evidence: `p6-streak-coin-tag-before-after/p6-streak-coin-tag-{before,after}-{en,fa}.png`.

Severity: low. The pill background changes from Surface Container/Base to the Master Highest, and
the text follows the Master Price Tag sizes.

## 3. Tour dots and focus ring (D-403) — done after owner approval

Findings from the Master read:
- Tour Step Dot bars are 4px round-cap strokes. The caps reach 2px past the slot: Regular Active
  draws 24×4 for a 20 slot, and Compact Next draws 8×4 for a 4 slot.
- The Focus Ring has a blue 1px line and a grey 1.5px line. The grey line is 6 outside the target
  and the blue line is 4 outside the grey. The scrim hole is the grey frame.

Changes:
1. `AppPageIndicator` (L1)
   - Tour styles draw the Master round caps outside the slot.
   - New opt-in `animate` eases width and colour over `CollectionMotion.tourStepDuration`.
     The values (450ms, cubic 0.22/1/0.36/1) are the Home HTML `tour-n` ones, generated from
     `design/engineering/home.json`.
   - Contract: `contracts/page_indicator.md`.
   - Tests: `app_page_indicator_master_test.dart` (caps, animation, reduced motion).
2. Home `_Progress` now uses `AppPageIndicator(tourStepCompact, animate: true)` with Master colours.
   `GamesTourMessage` uses `tourStep` / `tourStepCompact`, and the private `_ProgressPaint` is
   deleted.
3. `GamesTourSpotlight` and the Home `_HolePainter` are replaced by one `TourSpotlight`
   (`widgets/tour_spotlight.dart`) with Master identity `20047:302`.
   - Home keeps its hole, move and pulse values.
   - Games keeps its outer bounds and radii lerp.

Evidence: `p6-tour-before-after/p6-tour-{home,games}-{before,after}-{en,fa}.png`.
- Home: the blue Master line is added and the grey line changes from white 28% to Outline/Base.
- Home tip: the 13 compact dots now fit beside Skip/Next, so the tip is one row shorter.
- Games: the compact dots change from 20/10 to 12/4.

Severity: medium. The visible change is on every tour step. No motion duration, navigation or l10n
changed.

Residual (low): the Games grey frame is target + 4.5, against Master + 6, because the measured
padding of 8.5 is kept, so tip placement and scrolling do not move. Changing this needs its own
Before/After.

## Unchanged

Navigation, press motion, server data and l10n.
