# Shop copy revision — 2026-11-18

Figma access was strictly read-only. File: `6j6P4U7CuCpb2veyJfXKoW`.

| Requested reference | Result |
|---|---|
| [Shop expand](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19200-25334) | Revised coin CTA/inline-value variant, optional MCI cash row, original banner artwork, Physical Prizes routes and points-only voucher shelf. Page module order comes from the development catalog. |
| [Coin Packs](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19200-25535) | Two responsive compact columns,10px gap,16px inset; body does not purchase; Buy Pack remains the action. |
| [Coin card](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19200-25547) |180px width,100px art plate,80px coin, inline amount/bonus and original divider;278px with fitting1x copy. Legacy stacked variant remains explicit. |
| [Physical Prizes](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19177-19442) | Two-column list reached from Shop View All and prize banner. Four sample products have distinct server SKUs and dynamic copy/images/prices. Both body and View Pack open the selected product. |
| [Prize Details](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19177-19693) | Selected product's hero, model/delivery/identity requirements, balance/price, source instruction SVGs and backend-driven image/video preview contract. Image lists page manually; development example supplies two images. D-183 applies to entrance and return. |

## Verification

- `tests.log`:95 related Shop/routing/HTTP tests passed;4 previously deferred Light Checkout cases remain skipped.
  Includes actual product router push/pop, two columns at402/360px,180x278 fitting coin geometry, button-only coin activation,
  typed codec round trip, module order, server media pagination, RTL/2x and provisional Light layout for the new prize pages.
- `analyze.log`: no issues in the changed feature/router/test scope. Scoped formatter check reports zero changes;36 generated
  agent files are synchronized.
- `catalog-http.json`: actual development HTTP response, including module order, inline variant, four stable product SKUs
  and media data. `media-http-proof.json`: all11 unique image URLs returned200 and matched the original local bytes.
  `catalog-android-http.json` confirms the newly built Android app's own temporary API serves the revised catalog after
  emulator restart. The final debug APK built/installed successfully and the app was observed open on Auth Entry.
- `assets.json`:12 nonempty original asset exports, preserved without SVG path edits, with source node/variable/SHA256.
  New code contexts and sparse parent inventory are retained under `source/`; full parent context was obtained through
  the visible child nodes. The scoped evidence does not replace the full Design System snapshot.
- `*-reference.png` and `*-flutter.png`: native-size source and Flutter comparison evidence. Flutter captures exclude the
  native system-bar artwork; product values/avatar/media remain inputs. No product golden baselines were created or updated.

Broader repository checks are not green: the full root run reported698 passes,54 failures and4 deferred cases. Its one
in-scope failure was the old two-prize fixture assertion; it was updated for the supplied four-product cast and passed in
the final95-test suite. Other failures were in Auth/goldens and `test/tool/game_catalog_test.dart`; no unrelated fixes were made.
Root Analyze reports5 unrelated diagnostics. Architecture reports the existing8 startup/Auth/debug-layer violations.
Design System tests reported578 passes/11 failures (existing navigation/Button/icon baselines), with one existing generated
import Analyze diagnostic. Viewer tests passed37/37 and Viewer Analyze passed. No baseline approvals were inferred.

## Open boundaries

- E-130 / D-187: owner explicitly accepts the voucher shelf's iPhone/PS5 placeholder copy as temporary backend data;
  voucher destinations remain disabled.
- E-131: the source6,000-coin row clips the end of Bonus. Current rendering keeps the complete text and grows that card
  to296px at1x. The owner was shown the exact source card `19200:25552`; single-line versus wrapping is still unresolved.
  Source fitting cards keep278px;2x content grows rather than clipping.
- R-111: Buy with IRR and prize-points redemption have no supplied destination/API flow. Controls are disabled; no coin
  checkout redirect or fabricated successful purchase is introduced.
- D-187: typed video metadata/optional poster can render a preview. Actual video playback is deferred; no playable video
  or payment capability is claimed by this mock frontend task.
- R-112: source comparison is Dark. Missing Light twins are not certified as designer-approved appearances.

The new routes use the existing catalog repository/transport; this task introduces no production authentication protocol,
new financial backend or full generic server-driven renderer for the rest of the app.
