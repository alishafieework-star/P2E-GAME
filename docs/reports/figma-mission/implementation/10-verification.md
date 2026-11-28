# Phase 8 — final verification

Read phase09 and status.md before further implementation. The most recent81-test targeted run passes after receipt surfaces/unit typography and Quest terminal CTA corrections. The88 distinct targeted+shell tests (across the main and final follow-up runs) are not a replacement for the full repository suite.

## Tests and checks

| Check | Result / evidence |
|---|---|
| Mission, Profile, confirmed feedback, branch motion |81 passed; repair-tests-final.log |
| Real HTTP and shell routes |7 passed; repair-http-shell-final.log; HTTP case also included above |
| Geometry and320px matrix |19 passed; repair-layout-final.log; overlaps targeted suite |
| Final Quest/HTTP follow-up |4 passed; repair-quest-http-final.log |
| Root analyze |5 findings outside this module; repair-analyze-final.log |
| DS analyze |2 infos; repair-ds-analyze-final.log |
| Viewer analyze/tests |clean/37 passed in repair-viewer-*.log |
| Architecture |8 retained baseline findings, listed verbatim in repair-architecture-final.log |
| Scoped Dart format |107 scoped files,0 changes; repair-format-scoped-final.log |
| Token generators |Mission components and Profile --check passed |
| Agent synchronization |36 generated files current |
| Full root / DS suites |782 passed,4 skip,56 fail /581 passed,11 fail. See status.md and full logs. No baseline update. |

## Android live evidence

A complete authenticated profile-mode journey passed on emulator-5554 before the final measurement restructuring. It covered Root, Games/All, active/completed Quest, Waiting, Ready claim, Apps detail/instructions/download/cancel, web app, QA/open/full, Surveys intro/question/completed, Platform/Profile/Playtime/review/gallery and Campaign Join. Screenshot evidence is in live/repair-*.png; the native web image uses ADB.

The screenshot capture mode converts the Android Flutter surface to an ImageView. SDK documentation explicitly notes its rendering cost. A delayed WebView/capture sequence initially looked stalled, but the complete journey ultimately passed in1m42s. The final driver moves web launch before conversion, separates visual captures from a second no-conversion measurement journey, and does not claim capture-mode timings as normal rendering performance. The final capture and no-conversion measurement journeys both passed in3m20s; see repair-live-final.log.

## Acceptance boundaries

Original source PNGs are retained in ../figma-live and the scoped snapshot. Geometry checks verify category/card/receipt dimensions, not every source pixel. Dynamic server amounts, question counts, card counts and media counts are inputs. Native safe-area insets and captured-system chrome must be normalized before any pixel comparison. Controls intentionally disabled by owner decisions retain disabled states.

Figma access was strictly read-only. No full-screen golden baselines or product-backend implementation were added. Final performance metrics and capture provenance follow below.

## Final motion repair found during review

The final review found that the Confetti fade function was tested numerically but had not been wired to the painted particle alpha. The renderer now applies the source900ms fade, caches the seven per-frame alpha colors instead of creating a color for every particle, and paints inside a RepaintBoundary. A widget regression checks the actual rendered field at3.7s/4.15s/4.6s, not just the standalone formula. The existing source cull margin20px is generated from the motion JSON. This does not alter particle count, motion equations, launch zones or the4.6s duration.

Original42px instruction/checklist artwork uses a16px gap to its text, as visible in the source, rather than the tear-notch8px token. The latest layout matrix and final live run cover this repair.

## Final Android result

Both journeys passed with the final fade/spacing repairs. The28 review PNGs (including the separately captured native partner page) are indexed and hashed in live/capture-manifest.json. The final raw performance data is live/repair-profile-timings.json. The capture journey performs no timing claim; the second journey does not call convertFlutterSurfaceToImage.

| Measured sequence | Frames | Build mean / p99 / worst ms | Raster mean / p99 / worst ms | Build misses | Raster misses |
|---|---:|---|---|---:|---:|
| Warm Mission scroll |207 |1.394 /6.361 /9.189 |16.245 /32.487 /46.548 |0 |93 |
| Campaign Join + Confetti |292 |1.058 /3.765 /15.294 |15.032 /23.002 /34.566 |0 |115 |

The Confetti field uses paint-only ticking, isolated repaint and seven alpha colors per frame. Its final run recorded2 young GCs versus8 in the preceding no-conversion sample, but this is not a controlled cross-device benchmark or proof of a causal speedup. No UI/build frame exceeded the reported budget.

**High-priority acceptance gap:** Raster misses remain substantial in this1080×2400 Android emulator run. Sustained60fps is not certified. This must be investigated with a GPU/frame trace and a representative physical device before signing off the owner's smoothness requirement; do not attribute it to hardware without evidence or hide it behind the passing functional journey.

**Medium acceptance gap:** Source geometry, original assets, component roles and inspected screenshots are reconciled, but this is not a full pixel-by-pixel acceptance of every frame. Missing Light references and owner-deferred destinations remain explicit deferrals. No100% visual claim is made.

The last live Figma probe returned OAuth reauthentication required. Earlier reads and exports were strictly read-only; stored source evidence was used for the final review. The final code/test work did not write to Figma.
