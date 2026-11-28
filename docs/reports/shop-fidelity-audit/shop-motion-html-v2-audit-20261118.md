# Shop interaction and motion audit — 2026-11-18

## Scope and evidence

Read-only source comparison of `docs/Sample/P2E - v2.0.html` against the current Flutter Shop implementation. Appearance, numeric inputs, production backend, Auth and Mission are excluded. No product implementation was changed. Figma was not accessed or edited for this audit.

The HTML is a provisional behavioral reference. Its final Store definitions (roughly lines 7565–7840) override older implementations. In particular, the final printer uses `payResult` / `.mfr-*` and WAAPI, not the older CSS `rcFeed` or `rpFeed`. Do not implement an obsolete animation merely because its CSS remains in the file.

This is a source-level audit plus two focused Flutter widget tests, not a frame-by-frame runtime video comparison or a performance certification. The codebase graph has no index for this repository; scoped source reads were used after `list_projects` and `check_index_coverage` reported that limitation.

## Confirmed discrepancies to address

| ID | Severity | Interaction | HTML evidence | Current Flutter evidence and effect |
|---|---|---|---|---|
| M-01 | high | Coin Packs grid hit area | `coinCard`, 7577–7581: full card is a `div`; only its Buy Pack button invokes `fPay`. The Home shelf deliberately uses a clickable outer button. | `shop_coin_packs_screen.dart:101–102` supplies both `onCta` and `onPressed`. `shop_pack_card.dart:146–152` makes the entire card tappable. Image, value and price can navigate despite the user's explicit button-only requirement. Preserve the separate shelf behavior. |
| M-02 | high | MCI / Internet card hit area | `mciCard`, 7582–7584 and `ctaOrBar`, 7575–7576: outer card is a `div`. An affordable pack has a CTA; an unaffordable pack has a non-actionable progress bar. | `shop_mci_packages_screen.dart:247–248` wires body and CTA. `shop_internet_packages_screen.dart:133–141` wires the body even for an in-progress offer without a CTA. Body taps can open Redeem when HTML has no purchase action there. This also conflicts with the older D-172 any-card behavior; apply the owner's latest button-only direction deliberately. |
| M-03 | medium | Sheet handle physics | `fSheetUp`, 7627–7638: handle tap toggles full height; upward drag beyond 30px expands; downward drag beyond 90px shrinks a full sheet or closes a compact sheet. During downward drag the sheet follows the pointer. `.fsheet`, 3306–3309, animates height/transform/radius. | `shop_sheet.dart` renders a passive handle. `AppSheet` only implements route entrance/exit and keyboard padding, with no drag controller or compact/full state. Opening and closing already animate; interactive expansion, following the finger and snap-back do not exist. |
| M-04 | medium | Invalid discount feedback | `openPay` apply handler, 7712: invalid or previously used code triggers `shake` on `.fcode`. Shared `shake`, 284/4741, is a 350ms horizontal rejection motion. | `_applyDiscount`, `shop_buy_coins_screen.dart:497+`, sets error feedback. `shop_discount_field.dart` animates supporting-text size but has no shake or rejection epoch. Repeated rejection has no corresponding physical feedback. |
| M-05 | medium | Filter selection state change | `.fopt`, 3155–3156, defines a 200ms background transition; selected state changes its fill. | `shop_filter_chip.dart:47+` uses a plain `DecoratedBox` rebuilt on selection, so the fill changes immediately. The surrounding filter uses size animation for conditional groups; that does not animate each chip's selection fill. |

## Differences governed by existing decisions

These are real behavioral differences, but not automatic repair instructions: this HTML is not final and the current behavior has recorded approval.

| ID | Difference | Existing decision / resolution |
|---|---|---|
| M-06 | HTML subpages fade and translate 28px inward; outgoing content translates 30px and scales to .985 (`291–302`, `2398–2403`). Flutter Shop drill-downs use a full-page Cupertino slide for 500ms each way (`lib/app/router/shop_transition.dart`). | D-183 explicitly approves the existing Shop slide. Keep it unless the owner chooses the HTML movement instead. Both directions already animate. |
| M-07 | HTML Coin checkout is a sheet (`fPay` / `openPay`, 7625/7640); final payment result also opens a sheet (`payResult`, 7768). Flutter Buy Coins is a routed page and checkout receipt is a full-page route (`shop_receipt_machine.dart:63+`). | D-169/D-174 define the existing flow. Treat modal-vs-page replacement as a flow decision, not a missing animation or a styling fix. |
| M-08 | HTML History calls `payResult({static:true...})` (`7833–7835`), skipping processing/feed (`7774`). Flutter History uses the same machine and `_play()` again (`shop_history_screen.dart:266+`, `shop_receipt_machine.dart:172/185`). | D-168/D-174 explicitly cover animated History printer states. Do not silently replace approved replay behavior with a static receipt. |

## Buy Pack press: verified, with an open runtime symptom

`ShopGradientButton` uses `PressAction` (`shop_marks.dart:74+`). It animates to `.97` over 160ms and returns over 160ms using the shared curve; HTML `.fbtn` (`2962–2963`) uses `.97` over 150ms with CSS's default `ease`. Thus the current implementation has press feedback, with a small timing/easing mismatch; its absence cannot be inferred from a still image.

`test/features/shop/shop_press_motion_audit_test.dart` verifies the real gradient button reaches `.97` during a held press, invokes its callback only on release, and returns to 1. It also verifies Reduced Motion suppresses the transform while preserving activation. Both tests pass. This isolated test does not reproduce the complete Coin Packs route or prove the press is sufficiently perceptible during a fast tap on the emulator. Record the owner's observed symptom as open until a touch-down/hold/quick-release capture is checked on that route; do not claim it was fixed.

## Already present / not confirmed defects

- Final printer feed matches the source algorithm: 1100ms processing, ten 1750ms linear feed cycles, each holding for 65% then moving for 35%, with rounded paper-height positions. Compare `7773–7779` with `widgets/receipt_feed.dart` and `shop_receipt_machine.dart`. The older `rpFeed`'s nonuniform percentages are superseded and must not replace this algorithm.
- Sheets already have animated entrance and reverse exit through `AppSheet`; they are not instantaneous overlays. The missing part is interactive handle physics.
- MCI category buttons, promo actions and gradient CTAs already use `PressAction`; do not report all Shop controls as lacking feedback.
- Final History rows use `.ftx`, not `.tx`. The `.tx[data-act]:active` scale rule at 2126 does not apply to those final rows. Missing History press scale is a potential improvement under the owner's general motion preference, not a confirmed mismatch with the effective HTML.
- Save Receipt opacity reveal already exists. Source text/status swaps and receipt geometry retention are implemented; this audit does not certify exact confetti trajectories, frame pacing, or dynamic header equivalence.
- The old `.pk-grid` stagger rule does not apply to the final `.fgrid3` Coin Packs implementation. Do not invent a missing card stagger based on that obsolete rule.

## Recommended repair order

1. Correct Coin/MCI/Internet hit areas, preserving clickable Home coin shelves and disabling purchase on progress-only cards. Add route-level body-vs-CTA regression tests.
2. Capture real Buy Pack pointer-down, held press, quick release and cancellation. Fix its perceptibility only after identifying the runtime cause; keep layout and untransformed hit bounds stable.
3. Add Shop-scoped sheet handle states and drag/snap physics; test scrim, Cancel, Android Back, keyboard, short drag cancellation and background scroll locking.
4. Add repeatable invalid-discount shake and animated filter selection fills using shared motion tokens and Reduced Motion support.
5. Record native video of checkout, DCB rejection/success, Redeem-to-receipt and History; compare the effective final HTML phases. Keep D-183 navigation and approved receipt replay unless explicitly superseded.

No fabricated request delays are required merely to copy HTML's simulated backend waits. Loading feedback should remain visible while actual development requests are pending. A later motion repair must not change sample amounts, Figma appearance, catalog sources, or backend contracts.
