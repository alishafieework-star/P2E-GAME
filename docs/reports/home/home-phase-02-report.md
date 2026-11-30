# Home v2 — Phase 02 report

Date: 2026-11-30  
Phase/title: 02 / New feed modules  
Overall: PASS  
Previous report read: `docs/reports/home/home-phase-01-report.md` on 2026-11-30, verdict PASS  
PRD consulted: `docs/reports/home/home-implementation-prd-v2.md`, phase 2  
Applicable decisions: D-240, D-184, D-136  
Figma access: read-only.

## Outcome

The feed now renders Stories, an image-only Event Banner, Discover games with the AD badge, Event reels, and Daily Streak. Counts, titles, ratings, view labels, and rewards come from `FakeHomeExtrasRepository` in development and from `RemoteHomeExtrasRepository` otherwise. The remote source returns `not_configured` and does not invent a production endpoint. A slide with no destination is not a button. A swipe changes the page and does not call `onOpen`.

## Implemented changes

Level 3 widgets live under `lib/features/home/src/presentation/widgets/`. Sections live beside `home_screen.dart`. Domain types are `HomeStory`, `HomeEventSlide`, `HomeSponsoredGame`, `HomeReelItem`, `HomeStreak`, and `HomeExtras`. Sizes are `HomeTokens.v2*`.

Header actions that stay unmapped and press-only: Discover has no View More in this frame; the reels View All is press-only. Sponsored cards do not open a game route.

## Source and visual evidence — PASS with the same bounds as phase 1

The phase 1 emulator captures show these modules in Dark/en/1x/compact:

- Stories: Royale Cup, 2× Points, New game, Chess Week, and more off-screen.
- Event Banner: one image, three dots, no title, timer, or CTA.
- Discover games: AD badge, Why this ad, Chess / Chess.com / 4.9.
- Event reels: posters with a view count and View All.
- Daily Streak: seven days, +10 through +100, Streak details, Claim Reward.

The dots are the existing `AppPageIndicator`, not the Figma bars. Low severity. No new pagination component was contracted.

## Functional evidence — PASS

`test/features/home/home_v2_modules_test.dart`:

- A two-slide fling does not increment the open callback, and the indicator moves to index 1.
- A tap opens a slide that has `onOpen`.
- An empty slide list draws no `PageView`.
- The Home screen test renders the fixture's variable lists (six stories, three slides, four sponsored games, four reels, seven streak days), not a hard-coded three.

A failed extras repository shows the section retry row. `retryTransient` is used, so a business failure does not leave the retry button spinning. An empty successful list hides the section.

## Motion — PASS

Banner paging uses the platform `PageView`. Press on a linked slide uses D-136. No new duration literal was added.

## Automated checks

Same scoped analyze, architecture, format, and focused test run as phase 1. The module test file was re-run after the empty-banner case was added.

## Carry-forward

Story, reel, Why this ad, and streak details open in phase 3. View All reels, View More, and banner destinations stay unmapped.

## Gate

Overall: PASS
