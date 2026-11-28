# Shop and Mission fidelity audit

Audit date: 2026-11-16. Scope: investigation only; no product implementation, backend, token, register or golden-baseline changes.

## Result

The requested UI exists, but it does not match the references. This audit records **33 repair items**. The largest effects come from the shared text resolver, transaction card, checkout summary and payment controls, receipt presentation and paper feed, and missing Mission motion.

All **31 unique Figma nodes linked in the owner's attachment** were read and rendered from `zfeAauxjuQsZW3ymibOIFi`. These comprise 23 screen/modal/body nodes, seven transaction instances and one product-card instance. Mission appearance was additionally checked against the actual source of the current `QuestCard`: `7PGTHT5CQzbTsWZQnPIQce`, node `18457:13272` (370 × 315). See [coverage.csv](coverage.csv) for every supplied node and its repair items.

**All Figma access was read-only.** The connected session was `1d77271e-c6df-4738-90cb-e60d65775af6`. No Figma nodes, comments, variables or assets were changed.

The two motion references are `docs/Sample/Payment Machine.html` and `docs/Sample/Mission Card.html`. The owner's later clarification is controlling: **Mission appearance must follow Figma; its HTML supplies motion ideas/timing, not the final appearance.** `P2E - v1.0.html` is not the second animation reference.

## Evidence and interpretation

- Live Figma screenshots: all 31 requested nodes, plus the Mission card. Frame dimensions, selected layout values, typography, fills and gradient stops were inspected directly, rather than inferred from the older shop inventory report.
- Current Flutter widgets: 20 image captures, including History, three filters, four payment selections, OTP empty/error/success, receipt processing/printing/results and Mission. Bundled Outfit/Vazirmatn fonts were loaded. Shop captures use width 402, Dark/en, scale 1.0; checkout uses height 946 and History 874. Mission uses 370 × 315. Insets are simulated at top 54 and bottom 12 to match the design frame, not captured from a physical phone.
- Real existing screens and their normal callbacks were used for Shop captures. The 220-coin pack was selected for checkout. The Mission fixture supplied the same content and icon as the reference card; the image was decoded before capture.
- Native status/navigation-bar pixels, fake order identifiers, transaction dates and product amounts are not treated as styling defects. For example, a receipt opened from the 5 GB row legitimately contains different data from Figma's 1 GB sample. Checkout's captured payment method is Mobile Bill whereas the static final reference shows Bank Card. Compare the renderer/layout, not these fixture values.
- HTML versus Dart motion differences below are established from their actual implementations. Still screenshots are evidence of geometry and feed direction, not a claim that a video/frame-by-frame motion comparison passed.
- Zero descendant prototype reactions were found in the 23 requested screen/modal/body subtrees. This does not establish that Figma defines no motion anywhere; no transition timing was obtained from those descendant reactions. Shared page/sheet timing remains an engineering choice until sourced or explicitly approved.
- Raw tool outputs, original screenshots, text bounds, logs and the temporary capture harness are retained outside the repository in `C:/Users/alish/.codex/tmp/shop-audit-20261116/`. The harness was removed from `test/` after capture. The four comparisons below are derived report artifacts, not golden baselines.

## Visual comparisons

Left: Figma. Right: current Dart. The receipt pair has the fixture differences described above.

![History comparison](comparisons/history.png)

![Checkout comparison](comparisons/checkout.png)

![Receipt comparison](comparisons/receipt.png)

![Mission comparison](comparisons/mission.png)

## Repair list

Severity: **high** = a major part of the visible page/motion is wrong; **medium** = a localized mismatch or incomplete frontend state; **low** = traceability/diagnostic mismatch. Existing provisional decisions are identified below; an approved placeholder can still be a gap against the owner's present fidelity target.

### Shared source and text

| ID | Severity | Component / evidence | Required correction |
|---|---|---|---|
| G01 | high | `widgets/shop_identity.dart:90`; `design/engineering/shop_components.json:116`. `shopText` defaults to `On Surface/Base` and uses `On Surface/Muted` for muted copy. | Restore the actual per-slot typography and colors. Many Figma primary labels are white, while Dart renders gray; supporting text is often too dark. The generic 14/18 body, 12/16 caption and tracking -0.4/-0.3 also replace distinct source styles. For example, Figma 14px labels use -4% (-0.56px), not -0.4px. Fix the shared resolution/contracts before adjusting page offsets around the wrong text metrics. |
| G02 | low | `widgets/shop_identity.dart:5`, `widgets/shop_history_filter.dart:132`, `widgets/shop_bill_verification.dart:139`. | Shop identities still point to `7BurKbCwclcabEGJ7cLcKz`, not the supplied copy. Coin Packs filter reports the All Transactions frame instead of `106:25637`; filled-neutral OTP reports the empty node; success is associated with the filled-neutral source despite lacking its own Figma design. Correct traceability and keep unsourced success explicitly provisional. The different file key alone does **not** prove all numeric tokens are stale. |

### History and transaction instances

| ID | Severity | Component / evidence | Required correction |
|---|---|---|---|
| H01 | high | `shop_browse_page.dart:65`; live `106:25346`. | Match the Shop header instance. The back action currently occupies the Home avatar slot, producing a lavender circular avatar treatment. The trailing History action displays Help artwork. Figma uses the dark rounded back control and clock/history glyph. Reuse App Bar with the correct instance treatment rather than inheriting Home appearance. |
| H02 | medium | `widgets/shop_history_filters.dart:64`; live `106:25353`, `106:25358`. | Replace the mismatched dismissible-chip treatment. Figma uses a 36px rounded rectangle with the close glyph **inside at the start**, 135px/91px sample widths and radius 12. Dart uses the stadium `AppFilterChip` and separate trailing close targets. Both chips' anatomy and spacing differ. |
| H03 | high | `widgets/shop_transaction_card.dart:37`; live `106:25374` and its children. | Restore the transaction layout contract: source icon plate 52 × 52, not 40 × 40; source title area starts at local x72, not x60; the right status block is 120px wide after a fixed dashed divider at local x230. Dart sizes that block intrinsically, moves the divider and paints a solid line. The two 14px edge notches around the source divider are missing. The outer 370 × 68/radius-16 geometry can remain. |
| H04 | high | `shop_history_screen.dart:177`, `widgets/shop_pack_card.dart:220`, Shop card callers. Live `106:25208`, `106:25374`–`106:25390`. | Supply the real artwork. Internet rows are blank, coin rows use one generic poker-chip glyph rather than their pack imagery, and the product card has no supplied coin image. Money/points/token glyphs also lose their source colored discs or use the wrong artwork. Reuse registry glyphs where they match and export the missing Figma artwork read-only; do not substitute Material icons. |
| H05 | high | `widgets/shop_transaction_card.dart:70`; all seven linked transaction instances. | Preserve text runs and units. Figma titles are 16px with different weights/colors for Buy, quantity and product; dates are 14px with separate day/month/time styling. Dart collapses them into single 14px and 12px strings. The price currently omits the visible `pts`/`IRR` unit, and its icon is a generic unplated glyph. |
| H06 | high | `widgets/shop_transaction_card.dart:100`; live status text `I106:25374;19004:19512` and corresponding failure. | Give the reused status badge the source green success/red failure treatment and source icon/background. The current generic filled/outlined `AppBadge` renders white success and white-outline failure. D-170's choice to reuse AppBadge is implemented, but its default appearance does not match these instances. |
| H07 | medium | `shop_history_screen.dart:40,111`; live `106:25348`, `106:25364`, `106:25373`. | Reconcile section geometry: title source x24 versus Dart x16; row gap source 10 versus Dart 8; section-label insets and title/filter-row height differ. Current first-row y272 differs from source y262 at the matched insets. Recalculate after fixing text and chip anatomy, rather than compensating with arbitrary padding. |

### History filter

| ID | Severity | Component / evidence | Required correction |
|---|---|---|---|
| F01 | medium | DS `components/sheets/app_sheet.dart:27,91,116`; live `106:25403`, `106:25879`, `106:28410`. | The generic sheet supplies a 55% dark scrim and 20px horizontal content padding. Source modal overlays are black at 80%; controls generally span x16–386, with separate header padding/32px handle strip. This changes sheet height, title position and chip wrapping in all three filters and OTP. Introduce the measured Shop composition through an appropriate sheet contract; do not globally restyle every existing sheet. |
| F02 | medium | `widgets/shop_history_filter.dart:217,283`; `widgets/shop_history_filters.dart:46`. | Filter, Clear Filter and the History Filter trigger lack their funnel artwork. Section labels use the generic medium body instead of source semibold. Cash and Coins share `_TenderMark`, although the source symbols differ. Preserve the existing three filter layouts but correct their slot styling/artwork. |
| F03 | medium | `shop_history_screen.dart:128`. | Filter selections are partly cosmetic: Wallet, Bank and Bill all mean the same cash-only predicate; no method is stored on each entry. Today/yesterday are always empty, year is identical to all, and week/month use fixed enum values. This is the known D-173 sample approximation. Frontend data/query binding is needed before those states can be accepted as complete; this audit does not request a real backend. |

### Buy Coins: four payment selections

| ID | Severity | Component / evidence | Required correction |
|---|---|---|---|
| P01 | high | `shop_buy_coins_screen.dart:120`; `widgets/shop_receipt.dart:83`; live `106:27648`, `106:27654`. | Split the product title/header from the summary card. Figma has an 80px header with a 48px product plate, followed by a separate 370 × 160 summary. Dart puts the title and a generic poker-chip inside the summary surface. Token reward and total-price rows also need the original discs, mixed styles and divider/notch positions. All four payment frames inherit this error. |
| P02 | high | `widgets/shop_payment_method_row.dart:54,164`; `widgets/shop_marks.dart:165`; live `106:27736`–`106:27794`. | Match payment tiles: 48px filled icon plates with 24px glyphs, source radio geometry and correct unselected surfaces. Dart has missing Wallet/Bank icons, oversized/unplated other glyphs and outlines around unselected rows. The selected border omits the purple stop: source is purple → blue at 0.4968884289264679 → teal; Dart uses blue → teal. The mobile-limit strip also loses the source middle blue stop, typography and separated lower panel. |
| P03 | high | `shop_buy_coins_screen.dart:251`; `widgets/shop_marks.dart:33,87`; live `106:27825`, `106:27826` and corresponding frames. | Use the actual source CTA components/widths: Cancel 92 × 46 and Continue 266 × 46, gap 12, radius 12. Current equal Expanded children produce two 179px slots; Continue has a blue/teal gradient, smaller medium-weight gray text and wraps to two lines. Figma Continue is a solid blue, single-line AppButton. The label remains “Continue with Game Wallet” across all four source frames; that repeated label is not an audit error. |
| P04 | medium | `widgets/shop_discount_field.dart:52,87`; `shop_buy_coins_screen.dart:156`; live `106:27705`. | Match the existing field contract rather than the ad hoc raw TextField treatment: discount icon, outlined surface, type style and separate Apply dimensions/state differ. Apply is always wired to an empty callback, so the apparent action has no effect or feedback. Reuse/configure the existing Text Field and Button components without importing their defaults unchanged. |
| P05 | medium | `shop_buy_coins_screen.dart:272`; `shop_pack_checkout.dart:46`. | Add a defined frontend pending/error state around checkout. There is no busy lock while awaiting the fake response, so Continue can submit repeatedly. Network/server failure is immediately converted into an ordinary payment-failed receipt with a fallback order id. Distinguish response failure from transport failure and prevent duplicate submissions. This is frontend state handling, not backend implementation. |

### Mobile Bill OTP

| ID | Severity | Component / evidence | Required correction |
|---|---|---|---|
| O01 | medium | `widgets/shop_bill_verification.dart:139,171`; live `106:28406`, `106:28618`, `106:28830`. | The existing OTP field is reused, but its instance styling does not match the Shop cells: source neutral cells have filled gray backgrounds and their source borders/focus appearance; current cells are mostly hollow on the sheet. Primary text is too dim (G01), and generic sheet geometry alters spacing (F01). Error currently adds red borders and a supporting error line absent from the Figma error frame, moving the whole sheet upward. D-069 deliberately authorized status feedback; this intentional discrepancy needs reconciling, not silent removal of approved feedback. |
| O02 | medium | `widgets/shop_bill_verification.dart:187`. | A neutral fully entered code state is not retained: `onCompleted` calls `_submit` immediately. The sixth character becomes error or success without waiting for Continue, whereas `106:28618` depicts entered code with the normal action. Decide the submission trigger explicitly and ensure the intended filled state can be exercised. |
| O03 | medium | `widgets/shop_bill_verification.dart:111,127`; DS `components/fields/app_otp_field.dart:305`. | Error shake runs only on a transition from non-error to error. Retrying the same wrong full code leaves feedback already in error, so it does not shake again; replacing a full code without shortening it has the same limitation. Success dismisses after 150ms while the status color transition is 250ms, so the green transition cannot fully finish before dismissal. Preserve the requested green success and implement a repeatable rejection event/explicit success hold. |

### Shared receipt printer

| ID | Severity | Component / evidence | Required correction |
|---|---|---|---|
| R01 | high | `widgets/shop_receipt_machine.dart:127,350`; live receipt frame groups. | Share the printer renderer, but support the distinct presentations. History goods use a 640px sheet with a 530px receipt body and no result header; History coins use a 680px sheet with a 570px body and no result header. Checkout is a full page without App Bar, with a 140px result header and 570px body. Current code always opens AppSheet, always reserves/shows `_header`, and always uses `receiptBody = 530`. It adds a header to History, leaves a large blank area while printing and constrains the checkout result inside a sheet. |
| R02 | high | `widgets/shop_receipt_machine.dart:227,664`; HTML `Payment Machine.html:59,380`. | Reimplement the feed geometry and keyframes. HTML translates the whole paper from `-paperHeight` to zero through a fixed exit window; the lower receipt/reference/tear emerges first. Dart reveals a stationary paper from the top with `Align(heightFactor: _feed)`. It also uses pure floor steps rather than the source hold-and-feed interpolation. This is the main reason the printer does not resemble the HTML motion. |
| R03 | high | `widgets/shop_receipt_machine.dart:443,664`; live `106:29363`; token `receiptBody`. | Restore printer/body geometry and surfaces: source chassis width 370, height 164, screen inner radius 10 and a solid internal divider. Generic sheet padding reduces the current width to 362, screen layout/vertical metrics differ, and the divider is dashed. Match the fixed slot/window exit mask and body dimensions per presentation instead of painting a dark overlay over an expanding paper. |
| R04 | high | `widgets/shop_receipt_machine.dart:710,736,826,930`; live `106:26454`, `106:27198`, `106:29346`; HTML `:62`–`:83`. | Restore the printed slip: real blue My Game logo instead of “MY GAME”, bundled JetBrains Mono instead of Outfit, paper texture, source 12px body/10px metadata hierarchy, mixed value/unit emphasis, exact dashed rules and section gaps. The paper currently has a flat bottom because `_Tear` paints white triangles inside the white paper; the source has a separate full-width cut edge. D-168/R-110 record the old placeholders, not visual equivalence. |
| R05 | medium | `widgets/shop_receipt_machine.dart:577`; HTML `:50,55,357`. | Replace default CircularProgressIndicator behavior with the source 700ms rigid spinner, and port the status swap: 180ms opacity/4px shift and text replacement after 120ms. Current phase text changes immediately. The generated 700ms value is not used by the spinner. |
| R06 | medium | `widgets/shop_receipt_machine.dart:379,422`; live `106:29352`–`106:29361`, `106:29498`; HTML `:89,90`. | Use the actual success/failure seal artwork and header typography. Current seal is a round disc plus generic check/close rather than the source verified/failure shape. Header is 20/26 instead of 22/28, and its opacity follows a 500ms controller instead of the HTML 300ms fade alongside the 500ms seal pop. History should not acquire this header at all (R01). |
| R07 | medium | `widgets/shop_receipt_machine.dart:213,233,270`; HTML `:358`–`:387`. | Port the complete burst behavior: 160 particles, eight colors, source size/distribution, sway and rotateX projection, and lifetime until particles leave the frame. Dart uses 80 particles, six paints, different widths, no sway/rotateX and a fixed 1800ms cutoff. It starts after awaiting the 500ms seal pop plus 150ms; HTML starts 150ms after pop begins. Thus Dart is 500ms late and visibly sparser. |
| R08 | medium | `widgets/shop_receipt_machine.dart:889`. | Save Receipt is an empty method. The visual enabled state is implemented, but saving/exporting is not. This is an explicitly deferred D-168 behavior, not a regression or a backend task. Keep it in the completion backlog rather than treating an enabled no-op button as a completed frontend action. |

### Mission card: Figma appearance, HTML motion

| ID | Severity | Component / evidence | Required correction |
|---|---|---|---|
| M01 | high | `missions/.../widgets/quest_progress.dart:114`; `Mission Card.html:49,50,132,134`. | Completed track segments are static ColoredBoxes. Add the 620ms fill curve `(0.65,0,0.35,1)`, source segment sequencing (HTML delays 150ms and 900ms) and 14px stripe travel every 900ms. Keep Figma's line dimensions, colors, markers and static endpoint; do not copy the HTML card layout. |
| M02 | high | `quest_progress.dart:_Marker`; HTML `:52,53,96,101`. | Completed marker glyphs are static. Add the 420ms spring pop and 600ms expanding/fading ring, synchronized after each segment. Preserve the real Figma SVGs and their existing geometry rather than the hand-authored HTML icon paths. |
| M03 | high | `missions/.../widgets/countdown.dart:15,71`; HTML `:63`–`:72,145`–`:155`. | Countdown digits are ordinary Text, replaced once per second by the caller. Implement a per-changed-digit split-flap: old top 240ms to -90 degrees, new bottom 300ms from +90 degrees after that, correct perspective/shading/backface behavior. Unchanged digits must stay still. Preserve Figma's 28 × 32 cells, unit labels, spacing and source appearance. |
| M04 | medium | `quest_card.dart`, `quest_home_section.dart`; HTML `:76,113`. | The HTML entrance is a 550ms opacity/rise from 12px, delayed 100ms plus 70ms per card. Current Mission composition has no equivalent entrance. Add it only as an explicitly scoped motion behavior, retain the Figma resting layout, and keep reduced-motion final states. Replay is a prototype aid and should not ship. |
| M05 | medium | `quest_progress.dart:75`; `shared/widgets/game_info_row.dart:132`; live `18457:13283`, `18457:13303`. | Correct the remaining static component gaps before adding motion. The second +500 reward is about 17px too far toward the start: the width-based centering box is clamped by the track, so the badge does not center above marker two. The Continue button lacks the source dark `Surface/Base` capsule (77 × 36); the generic tonal button blends into the card. Badge/total typography and widths also differ slightly. Reuse QuestCard/GameInfoRow/RewardBadge/Countdown; a second HTML-looking card would create duplicate implementations. |

## Receipt timing contract extracted from HTML

| Event | HTML reference | Current Dart |
|---|---|---|
| Processing hold | 1100ms | 1100ms; matches |
| Feed duration | 1750ms | 1750ms; matches total only |
| One of ten feed cycles | Hold for 65% of 175ms, then translate during the remaining 35%; integer-rounded pixel positions | Hold for 175ms, then jump to the next 10% reveal |
| Paper travel | `translateY(-H)` through `translateY(0)` in fixed window | Stationary paper with growing heightFactor |
| Result header/seal | Header fade 300ms; seal scale .4/rotation -30 degrees → rest in 500ms with overshoot curve | Header fade tied to the 500ms pop controller; different seal shape |
| Burst start, measured from print start | 1750 + 150 = 1900ms | 1750 + 500 + 150 = 2400ms |
| Burst count/lifetime | 160, until all particles leave | 80, forcibly cleared at 1800ms |

The HTML defines a 320px slot, 304px paper/window and 460px fixed window height. Those widths partly exist in Dart, but width equality alone does not establish the correct animation.

## Source conflicts and accepted placeholders

These are review decisions for the later repair phase, not silently resolved in this audit:

- Checkout Figma processing/printing frames already display the result header. HTML hides it during processing/printing and reveals it at completion. The owner asked for Figma appearance plus the exact HTML printer motion; confirm the intended header timeline while preserving the correct full-page container. History frames have no result header in any of the supplied phases.
- D-168 explicitly allowed Outfit/wordmark and D-170 reused generic badges. Those choices explain R04/H06 but do not meet the new visual fidelity target. D-069/R-015 intentionally introduced red/green OTP feedback beyond the source. Green success remains expressly required by the owner; error anatomy and repeated shake need an explicit final contract.
- D-167/D-173 allow sample filter approximations. Catalog/history are still static frontend samples (`shopCatalogProvider` and `shopHistorySample`); the repository contract exposes checkout only even though the development server exposes catalog/history routes. Binding varied fake payloads remains a frontend completion item, not a request to implement production services.
- Bank Card goes straight to fake checkout; no real IPG is launched (D-169). This audit did not contact a payment gateway or change backend behavior. Mobile Bill availability remains a later concern as the owner stated.
- E-126's `1.500` → `1,500` correction is retained; the separator difference is not reported as a defect. Data-specific receipt dates, amounts, reward values and methods must remain supplied by the selected transaction/purchase, rather than copied indiscriminately from Figma samples.
- Normal page slide and AppSheet entrance exist. Their exact equivalence to unspecified Figma transition timing cannot be claimed from static frames. No arbitrary new transition timings were chosen here.

## Reuse and behavior verified as present

- One Buy Coins implementation handles the four payment selections; the visual variants are not four duplicate pages.
- One ShopReceiptMachine handles goods/coins/history/checkout and success/failure data. Preserve this reuse while separating the outer presentations and paper contracts.
- History contains all nine source rows, including the two bottom rows not separately linked by the owner. It is not a missing-list implementation.
- All Transactions/Coin Packs/MCI Packages filter variants exist. MCI adds package choices, restricts Payment With to Points and removes Payment Method.
- DCB uses the existing AppOtpField. Wrong-code and green-success feedback are present; the timing/retry/appearance gaps are O01–O03.
- Receipt processing, printing, success/failure, disabled-before-completion Save appearance and Close navigation are present. Reduced motion skips the receipt animation to its final state.
- Shop widgets correctly remain feature-owned under D-163/D-067; they do not all need to move into the Design System. Repair their contracts and source instances; promote only with a second feature consumer.
- Existing English localization and reusable Figma icon pipeline are in use. Missing artwork should be supplied through that pipeline/feature asset slots rather than invented replacements.

## Validation and limits

- `flutter test test/features/shop test/features/missions --reporter expanded`: **20 passed**, Flutter 3.47.7 / Dart 3.13.5 on Windows.
- Temporary capture tests: **2 passed**; one additional Mission recapture passed after explicitly decoding the fixture image. No golden files were created or updated.
- Existing Shop navigation test sets `disableAnimations: true`; its passing result does not cover normal printer motion. It verifies important route/state wiring, not pixel parity.
- `dart run tool/check_architecture.dart`: **failed** in current files outside this audit: `lib/app/startup/splash_overlay.dart`, Auth imports of `app/platform/agent_debug_log.dart`, and `lib/shared/widgets/scroll_debug_log.dart`. They were not modified or repaired by this audit. Do not describe repository-wide checks as clean.
- The current codebase-memory service has no index for this workspace; its project/coverage checks returned project-not-indexed. Structural conclusions here use direct source reads and searches, not a claimed complete graph.
- No physical Android/iOS run, native keyboard overlay, device performance profile, Light/RTL/2.0 screen-wide visual comparison, exhaustive per-frame video diff or owner visual approval is claimed. The supplied Shop designs are Dark/en. These limits do not hide an uninspected supplied node: [coverage.csv](coverage.csv) accounts for all 31.
- No production Dart, backend, design token, architecture instruction, register, localization or Figma changes were made by the audit. Only this report and its derived comparisons remain in the repository.

## Suggested repair order for the next phase

1. Lock source mapping and per-slot text/artwork contracts; resolve the explicit source/behavior conflicts above.
2. Repair the shared printer: fixed-window translation and feed keyframes first, then presentation-specific containers, paper, status/seal and burst. This benefits every receipt route.
3. Repair transaction card/header/chips, the checkout summary, payment tile and CTA using existing components and accurate instance treatment.
4. Repair filter/OTP geometry and frontend states, preserving the approved success feedback.
5. Add Mission motion to the Figma-based components, then verify intermediate/final frames and reduced motion.

This is an audit backlog, not authorization already exercised to implement those changes.
