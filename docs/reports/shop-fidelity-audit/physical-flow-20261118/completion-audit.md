# Physical-prize journey — delivery audit,2026-11-19

The objective file is c77dca53-96eb-4f5d-ad70-06c857d1a9a7/goal-objective.md. Scope is the price containment repair and all18 supplied physical-prize/owned-item/support frames. All Figma access was read-only. Production KYC, real charging and video playback are outside this frontend/mock delivery. No product golden baselines or commits were created.

## Requirement evidence

| Source frame | State | Verified evidence |
|---|---|---|
| [19177:19693](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19177-19693) | Product details | Original product assets;14/18 number runs, muted balance unit; actual detail route, media swipe and actions tested |
| [19177:20251](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19177-20251) | Insufficient points | Title x24/y612; receipt370x134 at y654; source CTA widths; real router, dismiss and2x checks |
| [19177:20811](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19177-20811) | Identity form | First field y196 / submit y646; native JPEG/PNG picker/upload, cancellation/validation and scoped references |
| [19177:21179](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19177-21179) | Pending review | Source subtitle/help rows;2s mounted-route polling; authenticated backend status |
| [19177:21692](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19177-21692) | Verified | 52px original glyph; details y194; primary fills remaining width and starts y812 |
| [19177:22035](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19177-22035) | Rejected | Help370x132 at y324; authenticated retryIdentity preserves correction state across resume |
| [19177:22531](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19177-22531) | Address | Source empty form and disabled Continue; required input and backend postal validation; native submission |
| [19177:22845](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19177-22845) | Review | Blocks y226/386/546; source36px gradient CTA; server quote/address and idempotent confirmation |
| [19177:23644](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19177-23644) | Request received | Receipt y212 /162px high; trailing cost and muted unit; source actions; native mock cash confirmation |
| [19180:19921](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19180-19921) | Active inventory | First370x68 card y234; original phone PNG; server counts; approved green Active status |
| [19180:20400](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19180-20400) | Used and expired | Source is a body without118px phone/header chrome;3x68px rows,78px stride and no Active-only note |
| [19177:23988](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19177-23988) | Delivery | Status370x264 at y226; original glyphs/plates; grouped dividers, address, media and Report action |
| [19180:22160](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19180-22160) | Owned voucher | Full402x1056 source;200px media at y692; copy, help, HTTPS partner and error recovery |
| [19180:23359](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19180-23359) | Owned discount | Full402x1028 source; expiry/code/instructions; media y742; copy then Coins route |
| [19180:20866](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19180-20866) | Support | Context fields are filled/read-only from backend;source only shows empty placeholders; native ticket creation |
| [19180:21236](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19180-21236) | Ticket sent | Source summary typography/Related label, expanded primary; server reference and View My Ticket |
| [19180:21597](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19180-21597) | Conversation | First message y356, Reply y602;Regular14/18 body; menu sheet, copy, reply and resolve |
| [19180:22778](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19180-22778) | How to use | Full402x970 source; original instruction assets;200px media y684; support/partner navigation |

## Price containment and accepted deviations

Coin cash prices remain inside their card bounds. Native evidence is native-long-coin-final.png; source-scale and2x tests cover the legacy/revised cards. D-192 keeps6,000 Coins +2,000 Bonus fully visible at source font sizes by wrapping and growing the card; it does not shrink or clip the text. D-191 makes Active status readable green. Backend numbers, reference IDs, dates and filled form values differ from static Figma examples intentionally. Source status-bar/home-indicator artwork is OS chrome, not copied into app content.

## Actions, motion and data

Production router wires physical/:step with ShopTransitionPage; push/pop share500ms slide on both platforms. Independent transition tests inspect intermediate LTR/RTL positions and immediate Reduced Motion. Sheets use AppSheet motion; the insufficient sheet and message actions open/close through real routes. Owned-tab content and Copy/Copied crossfade; Reduced Motion bypasses zero-duration AnimatedSize. Press feedback uses shared PressAction/AppButton contracts.

The temporary API owns approval/rejection, values, inventory, uploaded-image references and ticket results. Authenticated HTTP roundtrip proves server-issued token attachment, image upload/submit and logout rejection. Account/reference isolation and idempotent points/cash confirmation are tested. Cash confirmation does not charge money or subtract points. Native flow used a synthetic PNG, synthetic identity/address and temporary tickets only. Help media accepts0/1/5 backend images; empty sections hide and no UI slide count is fixed.

## Validation

- Final Shop suite:108 passed,4 explicitly deferred Light cases,zero failures (shop-delivery-final-tests.log).
- Final recovery/auth/native-picker/page-motion group:19 passed (shop-final-recovery-and-motion.log). Includes server failure/retry, rejected/resume, clipboard failure/retry, HTTPS failure/retry, route flow, locale/theme/scale matrix, real HTTP authentication and Reduced Motion.
- Final expanded Shop/auth-roundtrip/picker/transition analyze clean (shop-delivery-final-analyze.log). Scoped95 Dart files formatted;36 generated agent files current.
- Root checks were executed: analyze5 existing issues in transport/Auth/Games; architecture8 existing Auth/startup/debug violations,none Shop. Repository format check reports one unrelated Auth controller formatting difference; it was not modified by the check.
- Full root test run:731 passed,4 deferred,55 failures.54 match the earlier failure set; one Shop failure used code compiled before the Active-only note removal while its assertion had already changed. The frozen Shop suite then passed twice. Do not call the whole repository green.
- Design System:578 passed /11 existing failures (7 AppIcon goldens,1 navigation motion,1 icon control,2 button-loading checks); all11 match prior logs. Analyze has one generated HTML-token unnecessary import. Viewer:37 passed and analyze clean. Baselines were not regenerated.
- All76 bundled Shop asset hashes and22 physical-flow asset hashes matched. Original files remain unchanged. implementation-final.json records19 source-sized Flutter captures.

## Native evidence and limits

Final APK build/install succeeded; installed SHA256 matches the built APK. latest-apk-proof.json records the exact hash,source hashes and16 native PNGs. Native Android exercised OTP,Store,prizes,detail,insufficient sheet,real document picker/upload,approval,address,review,mock cash confirmation,inventory/used/delivery,support ticket/reply/close,voucher copy/how-to and discount-to-Coins. Full native journey preceded final narrowly scoped number-tracking/receipt-unit/semantics refinements; those were rebuilt,tested and installed,then launch inspected.

The initial emulator session had an Android graphics/input ANR; trace waits in HardwareRenderer.syncAndDrawFrame with heavy host pressure. Cold boot of the same AVD with software GPU made the workflow usable. This is functional native evidence,not a hardware frame-time benchmark. iOS native execution was unavailable on this Windows host; shared Flutter behavior is covered by tests. Missing Back Light source remains owner-deferred under D-175. Video playback remains owner-deferred under D-187; backend images are working.

No known unaddressed difference from the supplied in-scope component geometry remains in the reviewed captures. This is a source comparison and measured-layout result,not a claim of identical rasterization between Figma,Windows Flutter and Android. The remaining repository failures and platform/performance limits above are explicitly disclosed.
