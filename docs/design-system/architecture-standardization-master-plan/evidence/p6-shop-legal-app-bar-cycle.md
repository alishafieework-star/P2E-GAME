# P6 W1 App Bar row 40: Shop and Legal (D-418)

Date: 2026-12-08. Figma access was read-only. No new Master read was needed:
D-409 read App Bar Container `18422:12447` and Page=Back `18618:13169`
(FA `21035:142`), and this change reuses that composition.

## What changed

1. The D-409 `AccountBackAppBar` moved to L2 as `PageBackAppBar`
   (`lib/shared/widgets/page_back_app_bar.dart`), because three features now
   use it (ADR-DS-02): player_profile, Shop and Legal. Its code is unchanged.
2. The last three `ProfileBackBar` sites use `PageBackAppBar.notifications`:
   - `shop.delivery.app-bar` (Shop delivery)
   - `shop.verify-first.app-bar` (Shop verify-first)
   - `legal.back-bar` (Legal reader)
3. Deleted:
   - `ProfileBackBar` (`lib/shared/widgets/settings_back_bar.dart`)
   - its player_profile export `widgets/profile_back_bar.dart`
4. Not changed: `_ShopAppBar`, `_GameDetailsBar` and `GamesBackBar` already
   compose L1 `AppBarContent` with no styling of their own (D-391/D-393).

## Visible effect (severity very low)

- Before and After match at DPR 1 in EN and FA, because D-409 had already
  moved the L1 Back geometry to Master.
- Verify-first takes the L1 Master back glyph instead of its own
  `shopGateBack` export. Its size and color are the same.
- Light shows no bar on these pages, as in D-409: Back Light has no source
  (D-175, R-010). The product theme is Dark (D-065).

Before/After (EN, FA, Dark, DPR 1): `p6-shop-legal-app-bar-before-after/`.

## Tests

- `test/features/player_profile/profile_back_bar_test.dart` became
  `test/shared/widgets/page_back_app_bar_test.dart`. It covers 402/320 ×
  LTR/RTL × 1x/2x: height 64, 48 targets, centers at 40, 16 glyph, unread
  artwork and disabled bell.
- Tap keys moved to the L1 `.back.hit` in:
  - `settings_phase03_routes_test`
  - `settings_legal_reader_test`
  - `integration_test/settings_phase06_legal*`
- Capture test: `test/features/shop/p6_shop_legal_app_bar_capture_test.dart`
  (after).
