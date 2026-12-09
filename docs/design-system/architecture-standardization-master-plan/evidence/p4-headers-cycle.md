# P4 — Page and Section Headers (FAM-16) cycle

Figma access: read-only (`get_metadata`, `get_design_context`). Master `7P9rKyX2Qketzjwwah4peT`, Dark only.

## Master facts
- Page Header `21056:26` (FIG-038): EN `19866:51565` 402x142, FA `21056:2` 402x188 (wrapping). Padding 24h/16v.
  Title 24 SemiBold, line 30, On Surface/Emphasis; optional Title Note ("·" + text) in the same style.
  Subtitle 16 Medium On Surface/Base, line EN 20 / FA 24; optional Subtitle Note and Subtitle Status ("·" + text, status ellipsizes).
  EN tracking -4%, FA tracking 0 (KalamehFaNum).
- Section Header `21031:373` (FIG-039): EN `19854:34985`, FA `21031:358`, 370x34.
  Title 18 SemiBold line 24, Title Note, Context (same style), text action 14 SemiBold `Palette/Primary` #00a6f4, padding 8, radius 10, no chevron.
  Title block padding 12h, gap 6.
- Ad Section Header `21033:135736` is a separate Master set (not handled here).

## Diff vs code
- No Page Header component existed (CR-07): title blocks are local (`ProfilePageHeading`, `GamesPageIntro`, `MissionHeading`, `AuthIntro`, `IdentityIntroTitle`, `JourneyHeader`).
- `AppSectionHeader` is a provisional detached look (legacy file key) with chevron actions and no title note/context.

## Change (additive)
- New `AppPageHeader` (L1, `components/headers/app_page_header.dart`, exported): Master geometry, typography, colors, identity (status final), registered in `design/registry/implementations-added.json`, registry rebuilt (257 implementations).
- `AppSectionHeaderPresentation.master` (+ `titleNote`, `context`): Master layout/typography/colors/identity. Default presentations are unchanged.
- Test `test/headers/headers_master_test.dart` (4 cases).

## Not changed / open
- Title/subtitle note and status are inline text spans after a "·" divider; Master uses separate flex cells so the status ellipsizes in its own cell. Use a cell layout if a screen needs the ellipsis behavior.
- Page Header FA frame wraps (188px): not forced; height follows content.
- Call-site migration (GamesPageIntro, MissionHeading, JourneyHeader, AuthIntro, IdentityIntroTitle, ProfilePageHeading) is OD-03 work for separate Before/After PRs.
- Master Light values not captured.
