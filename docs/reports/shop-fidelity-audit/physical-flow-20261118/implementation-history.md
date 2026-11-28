# Physical-prize journey — implementation in progress

Source file: `6j6P4U7CuCpb2veyJfXKoW`. All Figma access was read-only.
The 18 `source/*.txt` files retain the full design contexts, not reduced text summaries.
`assets.json` records the original exported artwork URLs and SHA256 hashes; runtime assets are bundled locally.

This report does **not** certify pixel fidelity or mark the goal complete.

## 2026-11-19 Review reconciliation

Read-only Figma access initially required reauthentication, then succeeded after the owner's retry request.
`review-reference.png` is the live402x876 reference for19177:22845. Comparison identified and repaired the
Review CTA (source36px, radius10, exact three-stop gradient rather than the generic46px blue control), detail
value typography (14/18 SemiBold with zero tracking), muted currency-unit runs,4px trailing value inset,
16px section boundaries, source Address labels and16px footer inset. Values remain backend inputs.
The12-test screen/revision run passed, followed by all10 physical-screen tests after the final geometry assertions
and footer refinement (`shop-physical-review-geometry.log`). Review blocks begin at y226/386/546 and its CTA is
370x36. This is scoped evidence for Review, not certification of all18 frames or the latest native APK.

## 2026-11-19 Retry and outcome reconciliation

Rejected identity now uses an authenticated `retryIdentity` mock-server action rather than manufacturing an identity
snapshot in the screen. The server retains the same redemption reference and correction state on subsequent reads,
including app resume. API and routed lifecycle tests cover this. No production identity protocol is implied.

Read-only live screenshots for19177:21692 and19177:23644 are `verified-reference.png` and `received-reference.png`.
Reconciliation restores the30px outcome title slot, Medium subtitle weight, intrinsic secondary-button width plus
expanded primary width, source4px outcome footer inset, received-state blue Back to Shop, and trailing receipt cost
with separate muted unit. Review retains its distinct16px footer inset. At2x the footer actions stack and remain readable.
The20 API/UI tests pass (`shop-physical-outcome-final.log`): outcome primary right edge386/y812, Verified details y194,
and Received receipt y212/height162 are asserted. Changed-scope analyze has no issues. Inventory tabs were moved into
a display-only feature widget to satisfy the existing composition guard; its final11-test render/interaction rerun
passes (`shop-physical-inventory-composition.log`), and scoped analyze remains clean. Architecture returns only the
same8 existing Auth/startup/debug violations, with none in Shop.

## 2026-11-19 Remaining source comparisons and motion

Live source PNGs are now stored for identity, pending, rejected, address, support, conversation, ticket sent,
inventory, used-body, delivery, voucher, discount, how-to and insufficient points. All access was read-only.
Expanded source captures retain natural dimensions (Voucher402x1056, Discount402x1028, How-to402x970,
Delivery402x952); other accessibility cases retain the compact phone viewport.

The identity source's32px subtitle slot is preserved for up to two unscaled lines; longer/scaled copy grows.
Identity first field y196 and Submit y646, rejected help y324/370x132, conversation Reply y602, and media slots
370x200 at Voucher y692 / Discount y742 / How-to y684 are asserted. Help rows retain the16px trailing-icon gap,
email wrapping and source dividers. Conversation text uses Regular14/18 and the menu reaches its source edge.
Support context fields are filled from the server and therefore use the existing DS filled state; the source shows
empty placeholders. This intentional data-state difference is not presented as pixel equality.

Owned-tab bodies and Copy/Copied feedback now crossfade with existing motion tokens. Reduced Motion bypasses
AnimatedSize through ShopSizeTransition, avoiding Flutter's zero-duration self-layout mutation. The dedicated
motion test checks both intermediate old/new content and immediate Reduced Motion. The wider Shop run before
the final Inventory artwork/media-origin refinement passed106 tests with4 explicitly deferred Light cases
(`shop-physical-nov19-regression.log`); final targeted regression passes22 tests, including media-origin and
motion coverage (`shop-physical-nov19-final.log`).

Inventory now uses its original `imgPackIcon` PNG rather than the Shop-card photo. The temporary HTTP API resolves
inventory/help media URLs against its media origin; in-process fixtures retain logical asset paths. The original
bytes are recorded in both asset manifests. Delivery section boundaries and its source-colored Report button,
plus the muted Regular12/14 Inventory note, are reconciled. Final native rebuild and broad completion gates remain.
Latest Shop-scope analyze reports no issues (`shop-physical-nov19-final-analyze.log`), and95 scoped Dart files are
already formatted. All76 bundled Shop provenance entries and22 physical-flow entries retain matching SHA256 bytes.

## Required frames

| Node | Required state | Current evidence |
|---|---|---|
| 19177:19693 | Product details entry | Existing source-backed screen; purchase callbacks connected |
| 19177:20251 | Insufficient points sheet | Source-aligned sheet: title x24/y612, receipt370x134 at y654, intrinsic Earn Points and filling cash action; real-router appearance/close and2x text test pass |
| 19177:20811 | Identity form | Live reference reconciled: first field y196, submit y646; real picker/upload and routed submit pass; native Android earlier chooser proof uses a synthetic fixture |
| 19177:21179 | Identity review pending | Live reference reconciled including copy/help rows and source-colored Back to Shop; appearance matrix now includes this state; routed polling pauses under another route |
| 19177:21692 | Verified | Routed transition to address passes |
| 19177:22035 | Rejected | Live reference reconciled: help group y324/370x132, source dividers and email wrapping; routed retry/app-resume and API resubmit pass |
| 19177:22531 | Address | Live reference visually compared; source-aligned empty form and routed fill/submit pass |
| 19177:22845 | Review | Server quote/address/identity rendered; routed confirm passes |
| 19177:23644 | Received | Server reference/cost, receipt cut, Inventory and Shop actions implemented |
| 19180:19921 | Active inventory | Source header/tab/row geometry asserted: first card370x68 at y234; server counts, original glyphs and approved readable green Active text (D-191) |
| 19180:20400 | Used/expired inventory | Source body compared; three68px tickets/78px stride asserted through real routes; Active-only note omitted; server copy and approved readable status colors retained |
| 19177:23988 | Delivery | Joined source rows/plates/checks added; source geometry asserted370x264 at y226; Report a Problem passes; full-page comparison still pending |
| 19180:22160 | Owned voucher | Full1056px source compared: code/details/instructions/media/support action; media370x200 at y692 asserted; routed clipboard/help/partner pass; failure branches still need coverage |
| 19180:23359 | Owned discount | Full1028px source compared: code/expiry/instructions/media370x200 at y742; routed copy-and-Coins passes |
| 19180:20866 | Support | Live source compared; contextual fields are server-filled, using the existing filled-field DS state rather than the source empty placeholders; routed submit passes |
| 19180:21236 | Ticket sent | Routed View My Ticket passes |
| 19180:21597 | Conversation | Live source reconciled: regular14/18 message body, trailing menu slot, section spacing; first message y356 and Reply y602 asserted; routed copy/reply/resolve pass |
| 19180:22778 | Voucher how-to | Full970px source compared: source instructions/plates/groups and media370x200 at y684; routed entry passes |

## Current implementation

- Pure typed flow model/repository port: `shop_physical.dart`; codec and the existing Shop HTTP/in-process clients.
- Temporary backend: account-scoped physical records, configurable identity approval/rejection, address validation,
  idempotent point redemption, separate mock cash tender, inventory branches and ticket/reply/close results.
  It is not a production KYC/payment service and does not charge money.
- Temporary sign-in now issues a server-side opaque AuthToken cookie. The fake OTP and Shop HTTP calls share
  the existing cookie transport. The fake environment uses a process-local cookie store, matching its process-local
  server state; remote cookie persistence and activation timing remain unchanged.
- Physical routes reuse the existing 500ms Shop slide and AppSheet transitions. Physical route keys include the
  URI so distinct states of the same route template cannot retain stale page content.
- Original SVGs, generated metrics, localized English/Persian copy, directional layout and feature-owned display widgets.
- Compact price text no longer has an infinite overflow allowance. At1x the source's trailing information inset is
  available up to the card edge; at2x the amount/unit wrap. Legacy source card dimensions pass after this repair.

## Verification so far

- `shop_physical_api_test.dart`: nine tests covering authorization boundary, approval/rejection, validation,
  repeat-confirmation balance safety, cross-user references, inventory and ticket lifecycle.
- `shop_physical_screens_test.dart`: eight locale/brightness/scale render runs, dynamic help-media coverage and a routed test covering identity,
  address, redemption, active/used inventory, delivery, support submit/reply/resolve, voucher how-to and discount entry.
  The unavailable Back Light source is explicitly omitted under the owner's existing D-175 deferral; other available
  Light states are tested. These renders are screenshots, not golden baselines or visual approval.
- `shop_physical_auth_roundtrip_test.dart`: real loopback HTTP confirms sign-in token attachment and logout rejection.
- These23 related tests, including three native-picker adapter tests, passed in
  `C:/Users/alish/.codex/tmp/shop-physical-media-final.log`. Subsequent support-context refinements require a rerun.
- After the Inventory tab animation change, source geometry caught unwanted border padding affecting History and
  Inventory positions. Painting the animated stroke as a foreground decoration restores both bounds. All12 tests in
  the source capture/physical-screen rerun pass (`shop-chip-bounds-final.log`).
- Latest whole `test/features/shop` run:104 passed,4 explicitly deferred under the existing missing-Light decision,
  zero failures (`C:/Users/alish/.codex/tmp/shop-d192-regression.log`). This includes D-192's growing-card/full-copy
  assertion and the support-context changes. Scoped analyze reports no issues; agent sync check reports36 current.
- Wider Shop regression initially101 passed /3 failed /4 deferred. The compact-price and mock-storage causes were
  fixed; all4 tests in the3 affected test files passed in `shop-physical-regression-recheck.log`. A final wider rerun is due.
- Changed-scope analyze passed after the final sheet refinements (`shop-physical-analyze.log`). Scoped formatting
  checked81 files with no changes; all68 provenance asset hashes match the current bytes.
- Agent copies:36 current. Architecture check still reports the same8 pre-existing Auth/startup/debug-layer violations.

## Completion work still required

Latest refinement: source-scale standard headers now use8px vertical insets and32px minimum subtitle slots.
Delivery rows are joined66px source rows with internal painted dividers rather than added-height separators;
the trailing glyph has its42px source slot. Source geometry is asserted directly in the render test.
Conversation fixtures now actually submit/load a mock support ticket, including both messages and initials,
instead of changing an inventory payload's step enum. The copy menu is exercised through opening and closing
its AppSheet. Initial submit/reply controls retain the source's active appearance and receive validation from
the backend; Address Continue remains disabled until its required input is populated.

Original delivery checks, completion glyph, purple bag/link, gift and timer instruction glyphs are added to
the asset manifest. This does not certify the remaining glyphs or complete-page pixel alignment.

1. Compare every source frame with the actual rendered state at native source geometry; fix remaining appearance
   differences, especially inventory tickets/statuses, tab geometry, source subtitles, conversation spacing and
   receipt/sheet geometry. Joined rows, colored icon plates and avatar/menu implementations now exist, but final
   page comparison is still required. Accessibility passing is insufficient evidence.
2. Attachment implementation is now present (D-190 / PE-007): the source field opens a real JPEG/PNG chooser, sends
   selected bytes through the authenticated Shop transport and stores the server reference. Cancellation, size limits,
   malformed image signatures and cross-redemption references are tested. Twenty related tests pass in
   `C:/Users/alish/.codex/tmp/shop-physical-photo-final.log`. Native Android chooser/acknowledgment evidence is
   `native-identity-photo-selected.png` / `native-photo-proof.json`; it uses a synthetic image, not a document.
   Native iOS is not executed here. The final APK must be rebuilt after later lifecycle/semantics refinements.
3. Verify all failed/offline/retry, rejected-identity, cash-tender, copy/open-partner, back navigation, modal close and
   Reduced Motion branches. Media configuration must remain backend-owned; actual video playback remains deferred.
4. Ensure app-resume/re-entry restores the authoritative state without duplicate submissions, and that server-provided
   inventory/identity/order status drives the visible result. Do not interpret a mock cash confirmation as a real payment.
5. Verify long price bounds against Figma. E-131 concerns the separate6,000 Coins/Bonus label: the owner resolved it
   in D-192 by retaining full copy and source font sizes, allowing wrapping and taller cards. This is implemented with
   content-driven wrapping, not a sample-specific exception. Do not misrepresent it as the cash-price fix.
6. Re-run required root/package/viewer checks as appropriate, native emulator inspection, source asset hashes and
   final requirement-by-requirement completion audit. Keep the goal active until this evidence exists.
