# Home v2 — Phase 01 report

Date: 2026-11-30  
Phase/title: 01 / Skeleton and existing sections  
Overall: PASS for the v2 skeleton, with the visual bounds below  
Previous report read: none. This is the first Home v2 phase report.  
PRD consulted: `docs/reports/home/home-implementation-prd-v2.md`, 2026-11-30, phase 1  
Navigation audit consulted: `docs/reports/home/home-wireframe-navigation-audit-v2.md`, Home section `23168:184625`  
Applicable decisions: D-240, D-104 (status scrim and 600 column remain), D-136, D-184  
Figma access: read-only. Metadata for viewport `23168:184627` supplied the section order and sizes. `get_design_context` was not used for this pass.

## Outcome

Home no longer paints the full-bleed hero. The scrolling body order is the status inset, App Bar, then placeholders that phase 2 fills, then Recommended, Multiplayer, Competition, and Mission/Quest. The shell Navigator stays a fixed sibling. View More on the three game shelves and View All Missions stay pressable and open no route.

## Implemented changes

- `lib/features/home/src/presentation/home_screen.dart`: v2 order, scrolling App Bar, status scrim after offset > 0, Medium/Expanded column at `AdaptiveTokens.contentMaxWidth`.
- `game_shelf_section.dart` and `quest_home_section.dart`: header actions are press-only.
- `design/engineering/home.json` and generated `HomeTokens` v2 measurements. Generated tokens were not edited by hand.
- D-240 recorded in `docs/agents/registers/decisions.md`. D-104's hero overlap and parallax are superseded; the scrim and 600 column stay.

## Source and visual evidence — PASS with bounds

Emulator `p2e_phone` / `emulator-5554`, debug build, Dark, English, text scale 1, compact width. Captures:

- [Top](evidence/home-v2-top.png): App Bar, Stories, image-only Event Banner, Discover, Recommended, fixed Navigator.
- [Middle](evidence/home-v2-mid.png): Recommended cards, Event reels, Multiplayer. The App Bar has scrolled away. The Navigator stays put.
- [End](evidence/home-v2-end.png): Competition, Daily Streak, Mission and Quest, fixed Navigator.

The hero is absent. Light was not synthesized and was not opened on the device. Text scale 2 and RTL were not switched on the emulator; those two configurations passed the widget tests below.

Known visual gaps, low severity: the Event Banner uses the existing dot `AppPageIndicator`, not the Figma 32×4 bars. The Home App Bar still has Help and has no bell. No new Design System variant was contracted for either.

## Functional evidence — PASS

`test/features/home/home_screen_test.dart` passed, including shelf fling in en and fa, the 402 geometry (no hero, App Bar at y=55 height 64, stories immediately under it), source copy, Persian digits and mirroring, 2.0 text scale, nine section error rows, the status scrim after a vertical drag, and the centered 600 column. A horizontal shelf fling does not leave the vertical page offset dirty.

## Motion, accessibility and platform — PASS for this phase

Press remains D-136 on existing controls. No new duration was added. Reduced Motion is unchanged. The emulator run was Android debug only.

## Automated checks — PASS for the scoped commands

- `dart analyze` on `lib/features/home`, `lib/features/tour`, the Home bindings, router, locations, and the Home/tour tests: no issues.
- `flutter test` of `test/features/home/home_screen_test.dart`, `test/features/home/home_v2_modules_test.dart`, and `test/features/home_tour_test.dart`: passed (the module and tour files also cover later phases).
- `dart run tool/check_architecture.dart`: passed.
- `dart run tool/agents/sync_agent_files.dart --check`: up to date after regenerating the features-screens copies.
- `dart format` on the touched Dart files.

A full-repository `flutter analyze` / `flutter test` was not re-run. No commit.

## Defects and carry-forward

- Low: pagination bars and the bell remain as stated above.
- View More, View All, points, and coins/+ stay unmapped.
- Phase 2 starts from this report.

## Gate

Source: PASS (read-only metadata, not a fresh design-context export)  
Visual: PASS for Dark/en/1x/compact top, middle, and end on the emulator; 2x and RTL PASS in widget tests only  
Functional: PASS  
Motion: PASS (no new motion)  
Automated checks: PASS for the scoped commands  
Overall: PASS
