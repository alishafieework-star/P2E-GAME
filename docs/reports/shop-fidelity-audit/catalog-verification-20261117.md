# OTP and Shop verification — 2026-11-17

## Follow-up: View All motion (D-183)

Coin Packs, MCI, Internet, History and Buy Coins now use `ShopTransitionPage`:
the shared Cupertino slide, 500ms forward/reverse, mirrored for RTL, immediate
under Reduced Motion. They no longer inherit the HTML Auth body fade. The
root Navigator still preserves the Store scroll position on return.

Nine motion/router tests pass, including intermediate push/pop positions in
both text directions, Reduced Motion and all three actual View All routes.
Scoped Analyze and formatting pass; the Debug APK builds. Architecture retains
the same eight unrelated violations. The running Android app received the change
by hot reload; a separate native recording is `catalog-source/shop-view-all-motion.mp4`.
See `verification-20261117/view-all-motion-tests.log` and the matching Analyze log.

This report supersedes the remaining-work list in `catalog-source/README.md`.
Figma access was strictly read-only. Receipt/Mission motion is separate backlog;
this report does not certify those animations or physical-device performance.

## Implemented scope

| Screen | Live Figma nodes | Evidence |
|---|---|---|
| Store / full scroll | [106:25002](https://www.figma.com/design/zfeAauxjuQsZW3ymibOIFi?node-id=106-25002), [106:25172](https://www.figma.com/design/zfeAauxjuQsZW3ymibOIFi?node-id=106-25172) | `catalog-source/shop-expand-current.png`, `shop-final-android.png`, `shop-bottom-final-android.png` |
| Coin Packs | [106:27580](https://www.figma.com/design/zfeAauxjuQsZW3ymibOIFi?node-id=106-27580), [106:27611](https://www.figma.com/design/zfeAauxjuQsZW3ymibOIFi?node-id=106-27611) | `catalog-source/coin-packs-expand-current.png`, `coins-final-android.png` |
| MCI Packages | [106:29652](https://www.figma.com/design/zfeAauxjuQsZW3ymibOIFi?node-id=106-29652), [106:29787](https://www.figma.com/design/zfeAauxjuQsZW3ymibOIFi?node-id=106-29787) | `catalog-source/mci-packs-expand-current.png`, `mci-final-android.png` |
| Internet Packages | [106:29922](https://www.figma.com/design/zfeAauxjuQsZW3ymibOIFi?node-id=106-29922) | `catalog-source/internet-packs-current.png`, `internet-final-android.png` |

Screens compose existing DS primitives and feature-owned components. Source-sized
captures use real fonts, 402px width, 54/12 simulated safe insets, Dark/en/1x;
they omit native status/home-bar artwork and are not product golden baselines.
Android evidence uses the emulator's actual native insets and selected profile.

- Coin cards: 116×276 in Store, 116×314 in View All. Original 1300-coin
  artwork corrected, large IRR price no longer enlarges the entire shelf.
- Data cards: 180×232, original 32px glyphs, source divider, compact 32px CTA.
- MCI: original inventory image-fill crop, all four category SVGs, 10px Ready
  shelf, source Rewards Pass and reduced-motion handling. Source geometry:
  inventory (16,212,370,68), first Ready card (16,500,180,232), Rewards
  (16,764,370,282) in the 402×1074 expanded capture.
- Internet: original H/H+/4G/4G+/5G/Unlimited SVGs selected by server technology
  enum, 32px heading row, centered 10px grid. Card origins are (16,178),
  (206,178), (16,420), (206,420), (16,662), (206,662) at 402×922.
- Source prize rasters use 80×80 phone and 48×80 console slots. Both promo
  backgrounds are original; native text/actions remain accessible widgets.
- Shared Navigator uses Social / Store and the complete original medal pair
  (D-179). Original 104-icon snapshot remains immutable; the scoped supplement
  adds one validated pair, yielding 105 concepts / 210 SVGs. Store badge is
  catalog data (D-181), not a UI constant.
- Internet progress widths reflect actual server percentages, per owner-approved
  D-182 / E-129. Source sample lengths intentionally differ.

## Data and native interaction proof

`catalog-source/shop-final-journey.mp4` is a 54.56-second Android recording:
manual banner paging, Coin View All/scroll/Back, MCI View All, Internet and Back.
The recording reaches Internet at its end; Internet Back and return to Store
were observed after the recording, and are also covered by router tests.
The actual product router is used. Widget integration also verifies return scroll
restoration, final shelf items, and banner counts 2→5→1→0→5 without autoplay.

`catalog-source/android-http-catalog.json` is the installed application's actual
HTTP catalog response. `android-media-proof.json` verifies all 12 emitted image
URLs through the emulator's media server: HTTP 200 and exact original SHA-256.
The separate HTTP Retry test receives 503, retries, then renders the original PNG
without changing the image slot. Temporary Figma URLs are absent from runtime.

Native lowercase `p12345` was copied using Android's Cut menu, pasted through
Gboard's Clipboard suggestion, displayed as `P12345`, and verified successfully.
See `catalog-source/otp-native-lowercase-paste.png`. Earlier native typing and
formatter tests cover typing, replacement, cursor/composition, deletion and real
segmented/prefixed codes. Development SMS parser also uppercases before assigning
the controller, because programmatic SMS assignments bypass input formatters.
The production Auth API/wire prefix is unchanged.

## Verification and explicit limits

- Related Product/Shop/HTTP/OTP suite: 74 passed, 4 D-175 Light skips.
- Four catalog screens × en/fa × 1x/2x: all 16 cases pass without overflow;
  source geometry and API roundtrip checks pass (22-test run).
- Scoped Analyze after removing unused imports: no issues.
- Viewer: 37 tests pass; Analyze has no issues.
- Full DS: 578 passed, 11 failed. Four failures are the previously observed
  Crown/nav press and Button-loading tests. Seven AppIcon golden sheets change
  because the original medal pair expands the icon catalog. Their baselines were
  not silently regenerated; visual review remains outstanding.
- DS Analyze retains the existing generated HTML-token import info. Full Product
  Analyze reports 8 entries across 5 distinct existing transport/Auth/Game Details
  locations (some duplicate diagnostics); scoped changed code passes.
- Architecture retains 8 Auth/startup/debug-layer violations. Agent sync passes
  all 33 generated files. No commit or unrelated broad cleanup was performed.
- Final OTP parser/formatter/player-code/screen integration: 18 passed. The
  screen fixture now explicitly represents registration (D-139), rather than
  expecting OTP verification to sign the player directly into Home; pending
  instrumentation tasks are drained after disposing the test screen.
- Full Product run: 677 passed, 58 failed, 4 deferred Light skips. Four OTP
  failures from that run were then corrected and independently reverified in
  the 18-test OTP suite. Remaining failures include Auth geometry/goldens,
  bootstrap, keyboard and journey tests outside this catalog scope; this is
  not a green full-repository result or a claim all failures predate this work.
- Final Debug APK build succeeds with `BACKEND_MODE=fake`. The Android recording
  predates only the final development-SMS-parser uppercase fix and generator
  formatting; those were reverified by the 18-test suite and a fresh APK build.
- Final scoped format check: 81 files, zero changes. Repository format also
  found an existing Auth controller difference; it was not rewritten. The Shop
  token generator now formats its own output through the installed Dart SDK.

Calls, Message, Combo and prize destinations without source frames remain
disabled/deferred under D-176. Checkout Light / missing Back Light remains
deferred under D-175. Product-wide pixel parity, those missing designs, receipt
motion and Mission motion are not certified by this catalog implementation.
