# Color audit (read-only) — 2026-12-07

Method: palette = 242 Master primitives (`docs/reference/colors` registry) + 37 Dark/Light roles (`product_skin.g.dart`).
Scanned `lib/` and `packages/design_system/lib/` (all `Color(0x…)` literals, incl. generated token files; tests and test_skin excluded). Figma was not called; no code changed.

## Backgrounds (Dark)
- Page: theme `scaffoldBackgroundColor`/`canvasColor` and `PageScaffold` use role `Surface/Base` = #0A0A0A. OK.
- Module: `Surface Container/Base` = #171717 (74 uses), `Surface Container/High` = #262626 (47), `Highest` = #404040 (15).
- Light: Surface/Base = #F5F5F5, Container/Base = #F5F5F5 (same as page), High = #E5E5E5.

## Literals
- 116 distinct literal colors; 49 are in the palette; 67 are not.
- 26 are within dE <= 6 of a primitive (likely accidental near-colors), 41 are far (dE > 6).
- Concentrated in generated feature token files: player_profile (18 far), account_menu (10), html_journey (7), shop_components (4), settings_profile_instances (3).
- Hand-written: `password_strength.dart` #FF9F0A (Amber/500 is #FE9A00).
