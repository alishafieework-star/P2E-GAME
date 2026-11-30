# Home v2 — Phase 03 report

Date: 2026-11-30  
Phase/title: 03 / Story, Reel, Why This Ad, Streak Details  
Overall: PASS  
Previous report read: `docs/reports/home/home-phase-02-report.md` on 2026-11-30, verdict PASS  
PRD consulted: `docs/reports/home/home-implementation-prd-v2.md`, phase 3  
Applicable decisions: D-240, D-073, D-183, D-216, D-136, D-184  
Figma access: read-only. Frames `186130`, `186176`, `186223`, and `186327` were not given a new motion contract. The audited frames had no prototype timing, so the already approved shared motions are used.

## Outcome

- A story opens `HomeStoryScreen` on `/home/story/:id` with `ShopTransitionPage` (shared page slide, 500ms, immediate when Reduced Motion is on). Side taps move with `CollectionMotion.pageDuration` / `pageCurve` (250ms, easeOut) and jump when animations are disabled.
- A reel opens `HomeReelScreen` on `/home/reel/:id` with the same page slide. Vertical paging follows the D-216 reel. Save and Share stay disabled. The reel CTA is press-only.
- Why this ad opens `AppSheet`. The title and paragraphs come from the account payload. `WhyAdCache` stores them by user id and ignores an empty id, so a signed-out miss is not cached and a second account does not read the first account's copy.
- Streak details opens `AppSheet` with the seven day rows and Got it. Claim Reward calls the supplied callback and does not change a balance. The server claim contract is still absent, so the control is visual only.

Join tournament, reel Install, and View All reels stay unmapped.

## Functional evidence — PASS

- Cache unit test: account A and account B stay separate; an empty account id is not stored.
- Claim widget test: the button invokes the callback once and no balance widget is involved.
- Missing story or reel ids render the localized missing-item line.
- Back on both viewers uses `PressAction` (D-136).

The emulator pass confirmed Why this ad and the streak card are on screen. The sheet and the full-screen viewers were not opened on the device in this pass. Their routes and widgets are covered by the code and the widget tests above. Device confirmation of the sheet animation is not in the captures.

## Motion — PASS by reuse

No feature file introduces a raw duration. Reduced Motion uses `jumpToPage` for story side taps and the existing sheet/page helpers for the routes.

## Carry-forward

The 13-step tour and the still-unmapped destinations are phase 4. Claim remains non-financial until a server contract exists.

## Gate

Overall: PASS
