# P4 — Steps, Tour and Pager (FAM-13) cycle

Figma access: read-only (`get_metadata`, `get_design_context`, `get_variable_defs`). Master `7P9rKyX2Qketzjwwah4peT`, Dark only.

## Master facts
- Pager Dots `20490:43` (Active=1|2|3 x EN|FA; EN `20490:31/35/39`, FA `21058:75742/46/50`): 6px dots radius 3 (On Surface/Muted), active pill 20x6 (On Surface/Emphasis), gap 6, frame 44x6.
- Tour Step Dot `20027:285` (State Active|Next|Done x Size Regular|Compact): 4px bars. Regular widths 20/16/16, Compact 12/4/4. Active and Done = Palette/Primary #00a6f4, Next = Surface Container/High.
  Variant ids: Regular `20027:278/281/284`, Compact `20027:528/530/532`.
- Tour Focus Ring `20047:302` and Step Wizard `20632:203392` not part of this cycle (see open items).

## Diff vs `AppPageIndicator` (legacy detached Pagination 18457:13149)
Legacy: all circles (active 7.5, inactive 5, gap 5), legacy file key. Master: pill active, 6/20 sizes, gap 6.
Tour dots live in feature code (`games_tour_message.dart`, `home_tour.dart`): compact legacy width 10 for every state vs Master 12/4/4.

## Change (additive)
- `AppPageIndicatorStyle { legacy, pager, tourStep, tourStepCompact }`, default `legacy` (no call site or golden changes).
- `pager`/`tourStep*` use Master geometry, colors (`Action/Accent` for the accent) and Master identity; Pager variant ids resolve when count is 3, otherwise variantId is null.
- Test `test/collections/app_page_indicator_master_test.dart` (6 pager + 2 tour + legacy guard).

## Parallels not migrated
Nine `AppPageIndicator` call sites (games, home, missions, shop), private `_Dots` (missions countdown, onboarding), `_WalletDots` (player_profile), tour `_Progress`/`_ProgressPaint` (tour files are modified by another agent right now). Migration is an OD-03 Before/After per feature.

## Open items
- Tour Focus Ring (FIG-034, `AppTourSpotlight` CR-06) and Step Wizard (FIG-040, L2) are separate cycles; no code change here.
- Master Pager Dots only defines 3 dots (Wallet cards); other counts use the same geometry by extension.
- Master Light values not captured (pager roles reuse the legacy Light mapping).
- Tour Step Dot FA variants do not exist (no Language axis); direction comes from the Row.
