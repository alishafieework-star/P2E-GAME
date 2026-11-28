# Shop and Mission implementation progress

Updated 2026-11-16. This is an implementation checkpoint, not a completion certificate. Figma access was read-only throughout.

## Implemented and exercised

- Original Shop artwork is bundled under `assets/images/shop/figma/`; 22 downloaded files were verified as nonempty PNG/XML, with SHA-256 provenance. Currency, payment, history, filter and transaction artwork replace placeholders at their consuming slots.
- History reads the repository payload. Filtering uses transaction method and timestamps through the injected clock rather than fixed sample-date categories.
- Discount uses a typed repository quote. Checkout passes the accepted code and prints numeric totals from the returned receipt snapshot. The development fixture handles invalid/expired codes and discounted affordability.
- Bill verification requests a challenge, verifies manually on Continue, locks duplicate submits, distinguishes transport failure from rejection and supports repeated rejection epochs. Resend requests a new challenge.
- Receipt paper uses bundled JetBrains Mono, the source logo, rasterized noise and source cut silhouette. The paint-only feed retains ten 65/35 hold/feed cycles; the generator preserves fractional precision. Position rounding matches JavaScript for negative half-integers. Status changes implement the source 180ms transition and 120ms replacement delay. Disposed print controllers cancel their pending await.
- Source-sized Checkout CTAs, detached Summary value runs, token badge and theme-based source artwork slots are implemented. Sheet panels animate separately from the scrim and account for keyboard insets. Reduced motion avoids zero-duration AnimatedSize layout assertions.
- Mission progress, stripes, marker pop/ring, entrance and split-flap digits are implemented. Countdown updates are isolated; inactive shelf pages disable their tickers.

## Verification at this checkpoint

- Latest scoped run: **40 passed** across Shop, Mission, Shop/Mission branch transitions and the HTTP mock contract. This includes the temporary real-font screenshot capture harness, not full-screen golden baselines. Log: `C:/Users/alish/.codex/tmp/shop-scope-complete-tests.log`.
- Real PNG export is decoded in tests: width 912px, full paper height, mixed transparent/painted cut pixels. The HTML5 extraction now retains SVG case; the cut is rasterized by Chromium at 3x with its original noise/clip definitions. The prior unsupported SVG filter/clip warnings are resolved in the latest scoped run.
- Closing a bill sheet during verification ignores late success; the success-hold timer is cancelled on disposal. Status-copy replacement is tested at 120ms, settles after the source transition and accepts same-phase copy refreshes.
- Pack redemption locks duplicate requests, retains a retryable transport error in the sheet and uses the returned purchase snapshot for paper amounts/date. Checkout no longer maps a transport failure to a declined receipt.
- Mission viewport/lifecycle ticker pausing is implemented and tested. Inactive shelf pages also stop live countdown subscriptions. Shell navigation tests use an explicit reduced-motion policy and advance the startup timer: **5 passed** (`shop-shell-regression.log`). Dedicated branch-motion tests retain normal motion and cover interrupted switches/state retention.
- Viewer analysis after restoring its local dependency resolution: **no issues**. Full Viewer suite completed: **36 passed** (`shop-viewer-sequential-tests.log`).
- Agent-file synchronization: **passed**, 33 generated files current.
- Scoped analysis of Shop/Mission, receipt formatting and new tests: **no issues** (`shop-verification-analyze.log`). Root analysis has no compile errors; Auth/Game/transport warnings remain. Repeat complete analysis after the remaining implementation work.
- Design System analysis: one existing generated HTML-token unnecessary-import lint.
- Architecture: fails on debug/platform imports in Auth, splash and shared debug logging; inspect the complete output before final closure.
- Full Design System suite completed with concurrency 2: **579 passed, 4 failed** (`shop-ds-sequential-tests.log`). Failures: icon-only control press value, Navigator press motion, two Button loading tests. No golden baseline was updated.
- Full root suite completed with concurrency 2: **624 passed, 59 failed** at that snapshot (`shop-root-sequential-tests.log`). Its stale Catalog-SKU expectation was resolved by including explicit SKU identifiers in the typed catalog payload, and the HTTP contract passed in the subsequent scoped run. Other failures include Auth/bootstrap/conformance/goldens; they remain to be classified. The final full root suite must be repeated after implementation is complete.

Current logs and captures are in `C:/Users/alish/.codex/tmp/`, with screenshots under `shop-implementation-20261116`. Live source responses are in `live-20261116/` beside this report. Temporary source asset URLs in those evidence files are not runtime references.

## Required before completion

- Finish measured per-slot appearance and all 31 node captures plus Mission, and attach before/after evidence against every one of the 33 findings. Do not close findings merely because code changed.
- Verify full Light/Dark, en/fa, 1x/2x, long-text/receipt and keyboard matrices.
- Complete DS Gallery/Inspector coverage for detached TextField/App Bar and new Sheet options; update source/provisional identities accurately.
- Finish rapid modal changes and native export-cancellation coverage. Extend receipt geometry tests to the complete locale/scale/long-paper matrix.
- Extend viewport/lifecycle checks to countdown wall-clock resynchronization and renderer updates while hidden.
- Compare HTML and Flutter motion at matching timestamps with deterministic confetti; deliver before/after video.
- Profile the development host with Inspector disabled and report UI/raster P95 and slow-frame rate separately. No physical-device performance claim is authorized by the current evidence.
- Run all required format/analyze/test/architecture/sync gates to completion and report remaining out-of-scope failures separately.

The full user-approved goal remains active.

## Subsequent accessibility and motion pass

- Owner decision D-175 explicitly defers Checkout Light / missing Back App Bar until the designer supplies it. No Light fallback was created. The overall goal is active; this is a scoped owner deferral.
- Added the Checkout/History accessibility matrix: **12 passed, 4 explicitly skipped**. Dark Checkout and both existing History themes scroll correctly in en/fa at 1x and 2x. Two real 2x overflows (Summary totals, bill-limit line) were fixed by wrapping rather than text shrinking.
- Mission Continue now uses the source surface from the versioned Home snapshot, and card entrances include the HTML's 70ms stagger. Toggling reduced motion off does not replay an already-visible entrance. The generated Home token semantic diff is one new paired source role.
- Combined Shop/Mission, accessibility, branch-motion and Shell run: **54 passed, 4 skipped** (`shop-matrix-and-motion-tests.log`). No full-screen golden baseline was created.
- A development-only profile entrypoint is at `dev_tools/inspector/hosts/product_host/lib/shop_motion_profile.dart`. It mounts neither Inspector nor backend and records raw UI/raster FrameTiming separately. Windows profile build/run was started; no performance result is claimed until its JSON is produced and inspected.

## Profile evidence and current limit

Four Windows Profile runs completed with Inspector absent. Raw FrameTiming data, summaries and reproduction instructions are in [performance/README.md](performance/README.md). At 144Hz, all warm runs still exceed the strict less-than-1% slow-frame target. The narrow paint-isolated run had UI/Raster P95 of 0.705/5.346ms for receipt and 1.077/4.659ms for Mission, but slow-frame rates were 1.39% and 1.84%. This is a measured **non-pass**, not a finished optimization claim. The corresponding narrow run without extra isolation was worse, so the isolated implementation was retained. Viewport and classification limits are documented in the report.

After selecting that implementation, the scoped regression suite again completed with **54 passed, 4 owner-deferred cases skipped** (`shop-post-profile-tests.log`). Further profiling/tail-latency work, full visual closure and video evidence remain required.

Twenty current Flutter renders and nineteen available Figma reference renders are preserved in `implementation-captures/manifest.json`, with pixel dimensions and hashes. Checkout receipt captures now use the 402×874 reference viewport; Buy Coins/OTP retain their own reference height. This is captured evidence, not automatic closure of the 33 findings. Scoped Analyze and agent synchronization pass after this checkpoint.


## Measured layout and complete static inventory checkpoint

- D-175 remains in force: Checkout Light is deferred until its missing source is designed. No Light Back App Bar fallback was introduced.
- Summary now follows the measured outer/info padding, 10px row gaps, zero-layout-height dashed divider and cutouts. Its footer occupies the available width and centers within the source 24px row; a geometry regression checks the trailing total at x366 and label at x36. The 2x footer still wraps rather than shrinking text.
- Payment rows now use the source minimum title/subtitle rows, 10px gaps, separate bill-limit footer and separator, full-width limit line and source track role. Balance numeric emphasis and method-badge typography were corrected. The source limit artwork and sample numeric ratio remain inconsistent; no arbitrary numeric fixture change was made.
- History heading, chip spacing, label insets, dismissible-chip stroke and text role were corrected. Transaction status uses the measured 20px badge, 14px artwork, 2px gap, 6px radius, original success background and failure alpha.
- Original coin rasters and currency discs are now supplied to both Shop shelf and Coin Packs grid. The detached capture exposes remaining coin-card anatomy/typography differences; **this finding is not closed**. The card still needs the source 100px image plate, reward anatomy, separated bonus rows, measured information spacing and numeric/unit runs.
- Capture harness now exercises History coin processing/printing/success, goods failure, Checkout failure and all seven transaction instances. Failure fixtures modify only the existing development response contract. Isolated renders use a Material ancestor to preserve product text decoration.
- `implementation-captures/manifest.json` now contains **33 Flutter renders and 32 reference renders**: every one of the original 31 nodes, Mission and the additional engineering OTP success state. All original coverage entries have a corresponding capture. This is inventory coverage only; pixel/timestamp fidelity and all 33 finding closures remain pending. Source and implementation hashes are recorded.
- Scoped regression after the layout/artwork changes: **54 passed, 4 owner-deferred Light cases skipped** (`shop-measured-layout-full-tests.log`). Expanded final capture harness: **2 passed** (`shop-complete-frame-captures.log`). Dedicated full-width Summary geometry and accessibility matrix: **12 passed, 4 deferred** (`shop-measured-layout-geometry.log`). Shop/Mission and changed capture/matrix Analyze: no issues (`shop-measured-layout-analyze.log`).
- Architecture still reports the same eight Auth/startup/shared-debug import violations; no Shop/Mission violations were reported. Agent synchronization passes with 33 generated files current. Complete final root/DS/Viewer gates and motion/video/performance acceptance remain open.


## Coin Pack anatomy repair checkpoint

- The shared `ShopPackCard.coin` now renders the source 100px image plate / 80px artwork, 24px blurred reward badge, 10px information padding, independent value/addition/bonus rows and 24px price rows. The no-CTA reference measures **116x276**, with caption text tops at y111 and y205. The optional CTA uses its typed 32px compact presentation with source padding/radius. The data-pack presentation retains its existing layout.
- Numeric runs and units are display-ready `ShopCoinCardText`, composed by both product consumers. Addition and Bonus-unit copy comes from ARB; localization was regenerated. There is no numeric parsing in the widget. Values and bonus retain complete semantic labels while their typography/layout is separated.
- The original monochrome divider SVG was downloaded read-only from the cached Figma asset response, retained unchanged and added to provenance (23 tracked source artwork files). Source price glyphs now use the actual Figma SVGs at 12px within 16px plates; the card reward glyph uses its measured 14px presentation. HTML receipt artwork routing remains separate.
- The isolated capture harness now uses the actual Shop canvas role rather than Material's unrelated default scaffold paint. The checkpoint before the anatomy repair is preserved under `implementation-captures/before/`; `coin-card-comparison.json` records hashes, exact geometry and raw pixel difference. Mean RGB channel difference fell from about 27/255 to about 3/255. This is evidence of improvement, **not a pixel-identity pass**.
- Discount Apply now uses the measured 14px horizontal inset, minimum width56, radius16 and label weight. The shared detached input still needs its remaining source typography/stroke inspection; this checkpoint does not close all P findings.
- Added a 2x Coin Pack test across Light/Dark and LTR/RTL: numbers, localized units and CTA remain scrollable without overflow. Complete scoped regression: **55 passed, 4 D-175 deferred cases** (`shop-coin-card-full-tests.log`). The final capture rerun after correcting its canvas: **2 passed** (`shop-coin-card-captures.log`). Shop/Mission and Shop tests Analyze: **no issues** (`shop-coin-card-analyze.log`).
- Architecture still has the eight previously reported Auth/startup/debug import violations; Shop/Mission do not add violations. Agent synchronization remains current. No full-screen golden baseline was added.

Next required work remains the per-slot residual comparison (including detached field and History filter action), complete motion timestamp/video proof, DS Gallery/Inspector coverage, long receipt/keyboard/cancellation matrices, performance acceptance and full final gates. D-175 remains an owner-authorized Checkout Light deferral. The full goal is active.


## Detached field, Filter action and History row follow-up

- Detached `AppTextField` now uses source Regular16/20, tracking-0.64 and a1.5px outline. It preserves the script-specific font family and the native controller/focus lease. Its runtime metadata reports actual input/hint typography, paints, geometry and artwork identity; unrendered feature-owned labels/helpers are not reported as rendered. Unsupported Password+detached is rejected by debug assert.
- Viewer Live presentation offers Source and detached Shop without altering source reference counts. It retains entered content across selection and labels its representative registry artwork. Inspector uses detached resolved geometry and colors, keeps global DS data as basis metadata and omits a source-size claim. Metadata privacy and controller retention are verified. Scale2.0 is available in the Viewer control.
- The History Filter instance now has its observed76x34 visual frame,20px artwork,4px gap and48px Material hit envelope. It uses shared `PressAction` without changing global DS Button source geometry. The real-font capture asserts the visual size and y126 position. Its feature contract is [feature-component-contracts.md](feature-component-contracts.md).
- Payment selection uses the approved200ms engineering transition for its gradient and radio fill, including reverse selection. A normal-motion test checks an intermediate opacity at100ms; Reduced Motion reaches the final state directly.
- Removed the trailing10px gap after the last Recent row. The first All Transactions row now begins at y532, matching the reference; this is checked in the capture harness. Restored source26px title,20px description and24px price row frames, SemiBold section headings and numeric runs with zero tracking. Internet units no longer inherit numeric emphasis.
- Latest scoped Shop/Mission/branch/Shell regression: **56 passed,4 D-175 deferred cases** (`shop-detached-full-scope-tests.log`). DS fields: **19 passed** (`shop-detached-ds-tests.log`). Existing TextField Windows golden references: **7 passed, no baseline updates** (`shop-detached-existing-goldens.log`). Full Viewer: **37 passed** (`shop-detached-viewer-full-tests.log`); subsequent field metadata tests also pass (`shop-detached-metadata-viewer-tests.log`).
- Root scoped Analyze and Viewer Analyze have no issues. DS Analyze retains the already-reported unnecessary import in generated HTML journey tokens; no compile errors. Architecture retains the same eight unrelated Auth/startup/shared-debug import violations. Agent synchronization passes with33 generated files current; scoped formatting passes.
- Current33 captures were refreshed with source/implementation hashes; pre-change History and Buy Coins evidence is preserved in `implementation-captures/before/`. This checkpoint does not close every remaining finding or certify pixel identity.

Outstanding acceptance remains: remaining per-slot source differences, long-hint/keyboard and long-receipt matrices, rapid/cancelled modal and native-share behavior, DS coverage for the other new Sheet/App Bar options, matched HTML/Dart motion/video evidence, performance target and final full gates. Checkout Light remains deferred by D-175. The full goal remains active.
