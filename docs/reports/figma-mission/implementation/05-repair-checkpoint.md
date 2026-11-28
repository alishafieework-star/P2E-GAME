# Repair checkpoint — 2026-11-21

Read `04-shared-and-data-repair.md`, the manifest and decisions D-193–D-200 first. This checkpoint is not final acceptance.

## Evidence already obtained

- A targeted run passed82 tests, including Mission, Profile, shell routing and confirmed feedback. Later changes below require another run.
- The320px screen matrix covers main lists/details, active/completed/screened-out surveys, EN/RTL,1x/2x and both themes. Campaign Light is excluded because the Back/Help twin is explicitly unavailable. A real RTL2x survey-footer overflow and Reduced Motion carousel resize assertion were found and corrected.
- The profile-mode Android journey passed before the latest repairs. Its screenshots and timings are retained in `live` and `repair-live-profile.log`; they must not be represented as final evidence for later edits.
- Full root run:782 passed,4 skipped,56 failed. Failures include obsolete shell placeholder expectations (now corrected), Auth geometry/keyboard/goldens, and a missing game-catalog media file. No golden baseline was updated.
- Design System run:581 passed,11 failed in AppIcon goldens. Viewer:37 passed, analyze clean. Architecture returned to the original eight findings before the latest additions; none was silently waived.

## Source reconciliation in progress

- Root/category geometry, original artwork, manual payload-count carousels, independent Games tabs/scroll, progress/claim orchestration, server wallet revisions and transport/account guards have been repaired.
- Read-only Figma confirms page headings24/30; category group headings18/24; detail section headings14/18; terminal headings22/28. These roles must not be interchanged.
- Completed Quest `19167:23152` is a terminal receipt, not the active quest card. The new branch hides player chrome, uses the original52px mark and separates View Quests/Claim. Receipt rows/footer have been reconciled to the190px four-row source. Verification is pending.
- Active Quest `19167:22711` uses checklist completion counts, the named-game CTA and a Steps heading. Row dividers paint within the66px row.
- Profile is the effective HTML You page (D-200), with authenticated mock composition/review, original wing variants, source achievement art/rarity, playtime sheet and API media gallery. The original HTML ev1 image was extracted without modifying it.
- A separate partner web stage now avoids the game score bridge, touch suppression and HUD. Its temporary public documents carry no user information. Native/HTML5/web dispatch, duplicate launch and account-change guards require validation.

## Required next work

1. Finish Apps source data/variants and the illustrated detail sections. Add the new web fixture ids before exercising their resolver. Apps and QA detail sections still need source instruction rows and QA guaranteed-max receipts.
2. Finish source heading roles and original app/instruction artwork. Keep QA downstream actions and other manifest deferrals disabled.
3. Run the revised targeted tests, source measurements and architecture check; then the final profile-mode live journey, including completed Quest, app download/cancel and the partner web stage.
4. Inspect final live captures against the stored source frames; record performance honestly. The prior root scroll run had no build-budget misses but raster misses, so60fps is not signed off.
5. Update manifest/route ledger/status and per-phase reports, generate an asset provenance manifest, and finish analyzer/token/agent-sync checks. Existing “not started/not implemented” headers are stale and must be superseded.

Figma access throughout this repair was strictly read-only. Production remains disconnected from `/v1/missions/*`; this is not a production backend implementation.
