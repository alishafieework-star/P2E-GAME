# Home v2 — Phase 04 report

Date: 2026-11-30  
Phase/title: 04 / Thirteen-step tour and confirmed routes  
Overall: PASS  
Previous report read: `docs/reports/home/home-phase-03-report.md` on 2026-11-30, verdict PASS  
PRD consulted: `docs/reports/home/home-implementation-prd-v2.md`, phase 4  
Applicable decisions: D-240, D-142, D-202, D-136  
Figma access: read-only. Tour frames `184777` through `186025` replace the five HTML stops. The spotlight motion is the existing one.

## Outcome

`tourStops` is thirteen ids in Figma order: account, wallet, help, stories, events, sponsored, score, reels, featured, competition, streak, quests, navigator. A missing anchor is skipped. Skip and Got it still clear `homeTourPending` and do not mark every area viewed. Closing the tour does not scroll Home back to the top. Settings can set `homeTourPending` again; that path was already present and was not rebuilt.

Routes that already existed stay connected:

- Avatar opens Account Menu.
- Mission, Games, Social placeholder, and Store stay the shell tabs.
- Game cards still open Game Details. Quest cards still open the quest route.

The Home App Bar has no bell slot, so the bell was not added and stays unmapped.

## Skip

Skip means the same thing as D-142: clear `homeTourPending` and leave the other area tours alone. It does not record each of the thirteen steps as seen.

## Functional evidence — PASS

`test/features/home_tour_test.dart`:

- With every new slot mounted, the tour walks the visible stops and closes. Account, wallet, and help are skipped when the app-bar anchors are absent.
- Persian progress for the first mounted stop in the short fixture is step 7 of 13.
- The frame hugs the score slot, then the featured slot.
- A score slot inside a horizontal shelf does not move that shelf. The page scrolls.
- Thirteen pills wrap instead of overflowing a 320-wide tooltip. The 2x Persian progress test passes.

The emulator install already had the tour flag clear, so the overlay did not appear during the Dark/en capture. The widget tests are the tour evidence.

## Still unmapped

These controls stay pressable and open no route:

- Five header actions: Discover is the AD section; Recommended, Multiplayer, Competition, and Mission View More / View All (`184657`, `184664`, `184671`, `184679`, `184687`).
- Points and coins / +.
- Bell.
- Event Banner destinations. The fixture slides have none, so they are not buttons.
- Story CTA Join tournament.
- Reel Install, Save, Share, and View All.
- Claim Reward does not change a balance.

## Out of scope, not built

Account, Notifications inbox, Social, Wallet, tournaments, game install, and a production claim or ad-cache API.

## Gate

Overall: PASS for the four-phase Home v2 scope. No commit was made.
