# Home v2 — visual fidelity

Date: 2026-11-30
Scope: the gaps named after the first Home v2 pass
Overall: partial visual match, Event Banner unchanged
Figma access: read-only (`fIJ70UuEUkL93YMFsNeket`)

## Outcome

Stories, Discover cards, reel overlays, header chevrons, the Play Now fill, the Daily Streak card, and the shared quest action fill now follow the cited v2 frames. The Event Banner stays image-only (D-240). The App Bar bell stays unmapped.

## What changed

- Stories (`23168:184707`): the hit target no longer adds TextButton padding. Each tile draws a `Rose/500` ring. Segment count comes from `HomeStory.ringSegments`. `liveLabel` paints the LIVE tag.
- Discover (`23168:184726`): card surface is `Surface Container/Base`, image is 80, the Sponsored badge is `AppBadge`, and publisher, rating and star sit on one line.
- Reels (`23168:184740`): shade, top-start view pill, caption and game row. Width stays 140.
- Why this ad, View More, View All and View All Missions set `actionChevron: false`. The Design System default stays true.
- Games Expand Card Play Now uses `Surface Container/Low` with `On Surface/Emphasis`. The card surface was already `Surface Container/Base`, which is the v2 fill (`#171717`).
- Daily Streak (`23168:184759`): card, weekday row, status glyphs, bars and a single CTA row. Reward amounts stay on the details sheet. Claim still does not change a balance.
- Mission card outer fill was already `Surface Container/Base` and the inner panel already `Surface Container/High`. The shared quest button moved from `Surface Container/Low` (October snapshot) to `Surface Container/High` (this v2 instance). Mission tab uses the same row, so its button fill changes with Home.

## Still different

- Quest frame height in tests remains 370×315. The v2 card frame is 370×324. No padding was changed, so the 9px gap is still there. Severity: low.
- Story rings are equal arcs in `Rose/500`. The source segments are separate SVG arcs. Severity: low.
- The Sponsored badge uses the existing small `AppBadge`. On the device it reads as the white pill from the v2 card.
- Light is still not built. 2× and RTL were checked in widget tests, not on the device.

## Checks

`dart analyze` on the Home scope: no issues.
`flutter test` for `test/features/home/home_screen_test.dart`, `home_v2_modules_test.dart`, `home_tour_test.dart` and `test/shared/widgets/home_rows_test.dart`: passed.
`dart run tool/check_architecture.dart`: passed.

Device check on `emulator-5554` after sign-in: stories show the ring and LIVE, Discover has the card surface and one meta line, reel cards show the view pill, caption and game, View More / View All have no chevron, Play Now is `Surface Container/Low`, Claim Reward is `Action/Accent`, and the quest card surface is visibly separate from the page. Captures: `docs/reports/home/evidence/home-fidelity-top.png`, `home-fidelity-mid.png`, `home-fidelity-play.png`, `home-fidelity-streak.png`.
