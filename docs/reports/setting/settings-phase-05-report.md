# Settings v2 — Phase05 implementation report

Started: 2026-12-01
Last updated: 2026-12-03

Overall: IN_PROGRESS. D-249 starts this phase alongside Phase04. D-268 prioritizes concurrent Phases06/07; this phase remains lower-priority work, not PASS. Read the [Phase04 kickoff](settings-phase-04-report.md), [Phase03 report](settings-phase-03-report.md), [implementation PRD](settings-implementation-prd-v2.md) and [navigation audit](settings-wireframe-navigation-audit-v2.md).

Current checkpoint: the Dark account-password branch, Devices and Two-step source compositions are implemented with original artwork. Password recovery includes authenticated current-password verification, Email/Phone codes, native Android SMS consent/autofill, new password and the Security-host success toast. D-292 now enables Devices inactivity-policy editing from server-supplied options, with draft Cancel/Back, confirmed Save/readback, Retry and account guards; actual Android/HTTP verification passes. Its selector is explicitly provisional under R-125. Devices and Two-step retain their native evidence; D-261 account password remains independent from D-254 Two-step. Root1,836/10 skips, DS625 and Viewer38 pass. The phase remains IN_PROGRESS: final visual/adaptive acceptance, QR computer sign-in, unsupported auxiliary continuations and iOS execution are not certified. The product remains English/Dark; new Light and Persian release are not inferred.

Current QR-source finding (R-127): live read-only context for Devices228259 and a recursive reaction read of228259/228297/card228267 supplies the existing Sign in on a computer/Scan QR card, without a discovered reaction destination in these inspected subtrees. Scanner, explicit account-link confirmation and supported handshake remain unprovided. The source card/artwork stay present and inactive; no guessed authentication flow or credential transfer is introduced. This is a bounded source check, not a whole-file absence claim. [Read-only receipt](evidence/phase-05/source/phase05-devices-qr-reactions-2026-12-03.json).

## Source

Read-only EN/Dark Password & security `23168:226183` was acquired. It uses the 64 px Back bar and an 82 px title/subtitle heading. The existing `/account/security` route owns this screen. The navigation audit distinguishes this route's account-password flow from the independent two-step password flow. [Source](evidence/phase-05/source/226183.png).

## Visual

The live Dark Password & security route renders the 64 px source Back bar and the 82 px title/subtitle box beginning at y118. The EN heading and subtitle use the existing source styles. The original unread marker and text raster review remain open. Subsequent sections record the Devices, Two-step and password-recovery implementations; remaining visual differences and final acceptance stay open. [Figma header](evidence/phase-05/runtime/phase05-security-header-figma.png) · [Flutter header](evidence/phase-05/runtime/phase05-security-header-flutter.png).

## Functional

The actual Settings entry and Back return are verified on the live router. Account password and two-step password need separate server-confirmed outcomes. Devices use the shared planned destination from both Settings and Security. OPEN-15 and OPEN-19 remain in scope.

## Motion and accessibility

D-230 and D-231 govern the initial increment. Use the existing Account route transitions and source-based EN/Dark heading.

## Automated checks

The parallel kickoff regression passed 138 tests including the real Settings-to-Security route and existing Light/RTL/2× regressions. Scoped analysis, format, architecture and agent sync passed. [Tests](evidence/phase-04/phase04-05-header-regression.log) · [Analysis](evidence/phase-04/phase04-05-analyze.log).

## Integration and platform

P-06 requires the existing SMS consent boundary for the Phone path. Email verification follows its own channel.

## Password & security body implementation

The Dark route now renders Password, Protection and Sessions from the account payload using the same layer 2 `SettingsGroup` and `SettingsRow` as Settings. The layer 3 body maps the allowed rows to source instance IDs and localized labels. The shared active-device count comes from the mock server in both views. A password-change date is shown only when the server supplies its timestamp, using the app date formatter.

The Change password row opens the existing change-password operation while the new recovery flow remains in scope. The Sign-in alerts switch uses the server-confirmed state and writes through the existing authenticated gateway. It disables repeat submission while the request is pending and reloads the account menus after the server confirms the requested value. Original leading SVGs, the unread marker, text raster and the password-change date representation remain open in the visual comparison. [Figma](evidence/phase-05/source/226183.png) · [Flutter viewport](evidence/phase-05/runtime/phase05-security-body.png).

The focused regression passed 119 tests. It verified the Security section order, shared device count, authenticated mock write and confirmed readback for Sign-in alerts, and return to the previous Settings scroll. Runtime verification covered both EN/Dark at 402 px and layout resilience at 320 px with Persian RTL and 2× text. Password recovery, SMS/Email and individual session revocation remain part of the Phase05 gate. [Regression](evidence/phase-04/phase04-05-body-regression.log) · [Scoped analysis](evidence/phase-04/phase04-05-body-analysis.log).

## Devices instance contract

EN/Dark Devices uses viewport `23168:228297`, full scroll `23168:228259` and per-session bottom sheet `23168:228335`. The page reuses Settings group and row geometry. The server owns the opaque session ID, row presentation, label, details, current-session marker and the confirmed mutation. The confirmation uses the shared AppSheet motion, source 70% scrim and source app button stack. Its caller retains scroll across dismissal and true scoped completion.

Settings and Security both open `/account/devices`. Selecting an existing other session presents the source confirmation over the live Devices page. Cancel keeps the list and scroll. Retry sends the same scoped session ID. Confirmed revocation updates the list and the shared count on reload. The development API rejects attempting to revoke the current device through the other-device action or presenting an ID from another account. Replaying a confirmed other-device removal is idempotent. D-252 routes the current row through shared Log Out. The separate all-other-devices action keeps its existing authenticated confirmation. The QR sign-in flow, editing the inactivity policy and missing original SVGs remain open. [Devices Figma](evidence/phase-05/source/228297.png) · [Expand Figma](evidence/phase-05/source/228259.png) · [Sheet Figma](evidence/phase-05/source/228335.png).

The shared increment passed 133 focused tests with the real router and the in-process authenticated development API. Visual evidence covers the viewport, lower groups and the confirmation. Native and production-backend verification remain open. [Viewport](evidence/phase-05/runtime/phase05-devices.png) · [Lower groups](evidence/phase-05/runtime/phase05-devices-scrolled.png) · [Confirmation](evidence/phase-05/runtime/phase05-devices-sign-out-session.png) · [Regression](evidence/phase-05/phase04-05-language-devices-regression.log) · [Analysis](evidence/phase-05/phase04-05-language-devices-analysis.log).

## Two-step verification

Settings and Security open `/account/two-step`. The page shows the development server's confirmed protection state, masked recovery email and hint status. The Turn off confirmation reuses the source 70% scrim and existing modal transition. Keep it on preserves protection. A rejected request keeps the sheet and Retry sends the same operation. A confirmed change refreshes both hubs, shows Off on the existing page and hides the password-dependent actions under D-254. The mock operation is authenticated, account-scoped and idempotent.

The Change password sheet uses the existing AppPasswordField and modal slider artwork. The test enters an obscured value and verifies that its focus and draft survive the keyboard viewport change. Keyboard evidence uses simulated bottom insets. D-254 keeps Continue and Forgot your password inactive. Two-step setup, recovery email editing, hint editing and the separate account password recovery flow remain open. The resting password-field paint, unread marker and original action/status icons remain visual differences. Direct asset delivery fails DNS. The read-only packed icon export was also unavailable because the Figma tool requires approval and the session policy is never. [Figma hub](evidence/phase-05/source/228387.png) · [Figma Turn off](evidence/phase-05/source/228419.png) · [Figma password](evidence/phase-05/source/228464.png) · [Figma keyboard](evidence/phase-05/source/228515.png).

The shared increment passed 145 focused tests. [Flutter hub](evidence/phase-05/runtime/phase05-two-step.png) · [Turn off](evidence/phase-05/runtime/phase05-two-step-turn-off.png) · [Password](evidence/phase-05/runtime/phase05-two-step-password.png) · [Keyboard geometry](evidence/phase-05/runtime/phase05-two-step-password-keyboard.png) · [Regression](evidence/phase-05/phase04-05-appearance-two-step-regression.log) · [Analysis](evidence/phase-05/phase04-05-appearance-two-step-analysis.log).

The shared Back bar now uses the original unread Figma artwork when the server supplies an unread state. Phase03 recovered it through a read-only export. The remaining Phase05 leading and action artwork is still open. [Source and shared regression](settings-phase-03-report.md#restored-figma-and-android-access)

## Account password recovery source

The seven account-password frames were exported read-only at their native 402 × 874 dimensions. They include the current-password modal in resting and keyboard states, the reset-channel modal, the Email and Phone verification pages, Set New Password and the success toast on Password & security. This source acquisition covers the account-password branch. Its route migration and Android P-06 consent/autofill are now verified as recorded below; final phase acceptance remains open. [Current password](evidence/phase-05/source/229543.png) · [Keyboard](evidence/phase-05/source/229592.png) · [Reset channel](evidence/phase-05/source/229642.png) · [Verify Email](evidence/phase-05/source/229685.png) · [Verify Phone](evidence/phase-05/source/229711.png) · [Set New Password](evidence/phase-05/source/229737.png) · [Success toast](evidence/phase-05/source/229791.png)

The current-password, channel-selection and new-password frames have high-fidelity design-context evidence. Their source uses an 80% modal scrim, while the earlier Two-step sheet uses its own independently scoped source treatment. Do not reuse the Two-step continuation policy for account-password recovery. The source current-password sheet has one field, Continue and Forgot your password; this now replaces the legacy three-field sheet in Dark. The reset-channel options use server-owned masked contacts. [Current-password context](evidence/phase-05/source/229543-design-context.txt) · [Channel context](evidence/phase-05/source/229642-design-context.txt) · [New-password context](evidence/phase-05/source/229737-design-context.txt)

## Account-password implementation — 2026-12-02

The actual Security Change password row opens the source modal. Cancel, Back and dismissal discard the draft and preserve the host. Continue validates the current credential on the authenticated development server before navigating to Set a New Password. Forgot your password opens the source channel modal; Send Code chooses an available server contact. Email and Phone use independent verification destinations and share the source six-cell composition. Correct verification opens the new-password page; only a confirmed commit returns to Security with Password changed. No success page or local success timer is used.

The layer 3 flow/controller owns localization, request lifetime and routing. Layer 2 `SettingsPasswordField`, `SettingsPasswordSheetSurface`, `SettingsRecoveryOption`, `SettingsPasswordOtp`, text links, strength and toast compose existing source typography, shared controls and native editors. OTP reuses the existing DS cells with equal-width source slots. The native editor keeps its prefixed code LTR, preserves ordinary caret edits and starts digit entry after the fixed prefix. Page and modal navigation reuse D-230 Account/AppSheet transitions. [Instance contract](../../design-system/contracts/settings_password_recovery_instances.md)

Fourteen original SVG exports were downloaded and retained without rewriting their bytes: password visibility states, keyboard handle, Email/Phone icons, OTP divider, strength segment, rule marker, toast icons and the four Security-row glyphs. Their SHA-256 and source IDs are in [the manifest](../../../design/figma/2026-12-01_settings-password-instances/artwork.json). The combined generator verifies 66 original Account-instance artworks. Live read-only metadata confirms the new-password fields and both verification instances. [New password](evidence/phase-05/source/229737-metadata.xml) · [Email](evidence/phase-05/source/229685-metadata.xml) · [Phone](evidence/phase-05/source/229711-metadata.xml)

## Server and lifecycle evidence

D-261 defines the temporary `/auth/account/password/*` mock contract. The existing cookie transport authenticates every account operation. Current-password validation, code attempts, expiry and final mutation belong to the server. The same password store backs development sign-in, so a confirmed change rejects the old password and accepts the new one. Current sessions are preserved. The new authenticated flow never mints an authentication session from a challenge or ticket. The separate remote Users policy and production endpoints were not replaced or inferred.

Challenges and tickets stay in memory and are bound to the authenticated session. Account/signed-in-state changes, Cancel and disposal abort pending transport and stop SMS capture. A late consent result cannot restart a cancelled flow. Code requests retain an operation ID across a lost response. Successful code-verification retries return the same still-valid ticket, and commit retries accept only the same password for that ticket. A different session, expired code, exhausted attempts, reused password or a second distinct commit is rejected. The final error text and unsupported states are provisional under D-261. E-145 records the source's numeric-code wording and the independent password-policy mismatch.

The focused regression passes 14 tests: six server/cookie/lifecycle tests and eight actual-router tests. It covers wrong credentials/code, cross-session tickets, expiry, attempt limits, resend throttling, old-code invalidation, actual changed sign-in credentials, lost verification and commit responses, cancellation, native-stream failure, manual editing/caret position, Phone autofill, late events after switching to Email and compact 2× EN/RTL layouts. A final route regression clicks the actual Security row rather than starting only at the destination. [Focused tests](evidence/phase-05/phase05-password-focused.log) · [Route regression](evidence/phase-05/phase05-password-final-routes.log)

## Visual evidence and remaining differences

Seven runtime representations are captured at 402 × 874. Paired comparisons exclude app-external status/home chrome and, where relevant, the operating-system keyboard. The keyboard fixture uses a 331 px bottom inset; it does not draw an iOS keyboard into Flutter. Source contacts and source historical dates are sample data; the runtime uses the authenticated mock account. Resend starts disabled during the server's 60-second cooldown, while the source image depicts its available state.

The modal top, keyboard insets, source row geometry, new-password form spacing, strength panel and original artwork are implemented from the source. Residual text raster and native password-mask glyph differences remain low visual findings; D-236 is not applied to these new frames. Initial historical-date omission changes the live Security underlay's row height, while a confirmed change shows its real server timestamp. These captures are implementation evidence, not accepted product goldens. Final native keyboard/large-text/adaptive review and whole-phase visual acceptance remain open. [Comparison index](evidence/phase-05/phase05-password-comparisons.json) · [Current password](evidence/phase-05/runtime/phase05-password-current-comparison.png) · [Keyboard state](evidence/phase-05/runtime/phase05-password-current-keyboard-comparison.png) · [Channels](evidence/phase-05/runtime/phase05-password-reset-comparison.png) · [Email](evidence/phase-05/runtime/phase05-password-email-comparison.png) · [Phone](evidence/phase-05/runtime/phase05-password-phone-comparison.png) · [New password](evidence/phase-05/runtime/phase05-password-new-comparison.png) · [Success toast](evidence/phase-05/runtime/phase05-password-changed-comparison.png)

## Android P-06 evidence

The Android 16 emulator integration uses the real loopback HTTP server and actual cookie transport. It completed the current-password branch, rejected the old sign-in credential, then completed Phone recovery. A development-only SMS was injected into the emulator from the approved sender. The real Google Play Services one-message consent appeared; Allow delivered `OneTimeCodeMessage`, the field autofilled, and sign-in with the recovered password succeeded. No `READ_SMS` or `RECEIVE_SMS` permission was added. Email never starts SMS capture. Widget tests separately verify denial, stream failure and manual fallback. iOS retains the existing oneTimeCode suggestion contract; iOS execution is not claimed. [Final native test](evidence/phase-05/phase05-password-native-final.log) · [Probe](evidence/phase-05/phase05-password-native-sms-probe.log) · [Real consent screenshot](evidence/phase-05/runtime/android/phase05-sms-consent.png)

The first native run exposed missing explicit Loading accessibility labels despite successful server operations. Those labels were fixed before the final passing native run. Later focused tests also reproduced and fixed code-verification retry after a lost response and prefix/caret editing. No operating-system prompt was simulated by the product UI.

## Checkpoint checks

Independent analysis and complete tests passed in root (1,649 passed, 10 skipped), Design System (625 passed) and Viewer (38 passed). The final focused tests also pass after the OTP editing fix. Architecture and generated-agent consistency passed, and source token/artwork generator checks passed. No golden baseline was changed. Navigation audit v2 remains unchanged at SHA-256 `310D51040588116715FD9B3D2E95F0F624BE9BA914FABFFC5EB6977BF0C5D262`. [Root analysis](evidence/phase-05/phase05-password-root-analysis.log) · [Root tests](evidence/phase-05/phase05-password-root-tests.log) · [DS tests](evidence/phase-05/phase05-password-design-system-tests.log) · [Viewer tests](evidence/phase-05/phase05-password-viewer-tests.log) · [Architecture](evidence/phase-05/phase05-password-architecture.log) · [Agent sync](evidence/phase-05/phase05-password-agent-sync.log)

The normal development product was rebuilt and restored after the native test and final OTP editing fix. Its APK SHA-256 is `61A5AECA22F0EAB0A25246B6752B25FC61758FB7AC9482E16B10428C7BD348E3`. [Product build](evidence/phase-05/phase05-password-product-build.log)

## Devices and Two-step source completion — 2026-12-02

Fresh read-only high-fidelity contexts recovered eleven original SVGs: the computer-link tile, phone/desktop/tablet sessions, sign-out-others, inactivity, the green Two-step shield and all four Manage/action glyphs. They now occupy their actual source slots. The 32 px and 24 px exports retain original bytes, source IDs, paint and dimensions. Combined Account artwork now verifies 93 originals after the companion Phase04 preference exports. [Source manifest](../../../design/figma/2026-12-02_settings-security-instances/artwork.json) · [Instance contract](../../design-system/contracts/settings_security_instances.md)

The independent Two-step password sheet now composes the same source-based field, actions and modal surface used in account-password entry. It keeps its own source identities and D-254 inactive continuation. Native focus, floating label and original eye artwork replace the mismatched legacy DS field paint. The password sheet's read-only source specifies 80% scrim, including its keyboard version; that scope is corrected without changing the separate Turn off/session-confirmation treatments. Keyboard adds the original handle, white-6 outline, source shadow and 8 px inset. Continue and Forgot remain inactive under the owner's D-254 decision, so no account-password API is accidentally called.

Real-font router regression passed 32 tests after both Phase04/05 artwork increments, including actual session selection, Cancel, failed request/Retry, current-device shared Log Out and confirmed Two-step Off on its original page. The original one-frame keyboard fixture preserves a masked draft across view-inset changes. Six additional source/Flutter comparisons retain original app-owned geometry; dynamic data, low raster differences and the intentional D-254 disabled treatment remain explicit. [Regression](evidence/phase-05/phase04-05-source-completion-regression.log) · [Analysis](evidence/phase-05/phase04-05-source-analysis.log) · [Comparison index](evidence/phase-05/phase05-security-comparisons.json)

The Android 16 integration passed against a real loopback HTTP server and actual cookie transport. From Security it opened Devices, cancelled then confirmed removal of Chrome on Windows and read back two sessions. Selecting this device opened shared Log Out and Stay restored Devices. Security then opened Two-step. Its native Android keyboard opened, with the password field geometrically above it after the inset animation settled. The screenshot shows the actual Android IME and source sheet. Keep it on preserved the server value; Turn off changed the real mock state to Off while preserving the page and hiding dependent actions. The screenshot's debug banner belongs to the integration host. No iOS execution is claimed. [Native test](evidence/phase-05/phase05-security-native.log) · [IME state](evidence/phase-05/phase05-native-keyboard-state.log) · [Native keyboard screenshot](evidence/phase-05/runtime/android/phase05-two-step-native-keyboard.png)

QR computer sign-in and inactivity-policy editing remain inactive because no continuation/handshake or selector contract has been supplied. Recovery-email/hint editing and Two-step enablement similarly have no supplied continuation. These are visible open capabilities, not implemented routes or a phase PASS. Final visual/adaptive review and iOS evidence remain in the phase gate. The normal development app was restored after native integration; latest APK SHA-256 `E133A1D62A4F623103C0D760918D000B9D519B2FE20363B18938F1768F2DDB1C`. [Product build](evidence/phase-05/phase04-05-source-product-build.log)

## Full canvas and adaptive checkpoint

The router suite passed 20 tests after adding full-height Devices (402 × 958), full-height Settings (402 × 1468), and all seven Settings/Security destination bodies at 320 × 640 with 2× text in EN and RTL. The Two-step field/Cancel remains reachable with a 260 px keyboard inset at 2×; no clipping/overflow exception was reported. These direction tests verify layout resilience and do not enable Persian release. Four new source/adaptive cases supplement the earlier server/password tests. [Adaptive regression](evidence/phase-05/phase04-05-adaptive-regression.log) · [Devices Expand](evidence/phase-05/runtime/phase05-devices-expand-comparison.png)

The SMS notifier's transient autofill value is now private and consumed through `takeSmsCode()`. The Riverpod analyzer had flagged its previous public field; no password or SMS body is added to public state. The complete final root suite includes the existing autofill, stale-event and lost-response regressions.

## Final verification for this increment — 2026-12-02

Independent root analysis has no issues; complete root tests passed 1,653 with 10 explicitly skipped. Complete Design System analysis/tests passed (625), and independent Viewer analysis/tests passed (38). The earlier root attempt stalled after 696 passes/two skips without a reported assertion failure and was stopped; only the bounded-concurrency rerun below supplies final suite acceptance. This runner interruption is retained in its own log and is not counted as a successful run. No golden baseline changed. Source format checked 981 Dart files without edits; architecture, 36 generated-agent files and both source generators passed. The artwork generator verifies 93 original exports.

[Final root analysis](evidence/phase-05/phase04-05-final-root-analysis.log) · [Final complete root tests](evidence/phase-05/phase04-05-final-root-tests-bounded.log) · [Stopped runner evidence](evidence/phase-05/phase04-05-root-stalled.log) · [DS analysis](evidence/phase-05/phase04-05-final-ds-analysis.log) · [DS tests](evidence/phase-05/phase04-05-final-ds-tests.log) · [Viewer analysis](evidence/phase-05/phase04-05-final-viewer-analysis.log) · [Viewer tests](evidence/phase-05/phase04-05-final-viewer-tests.log) · [Format](evidence/phase-05/phase04-05-final-format.log) · [Architecture](evidence/phase-05/phase04-05-source-architecture.log) · [Agent sync](evidence/phase-05/phase04-05-source-agent-sync.log)

The normal product was rebuilt after the transient SMS API cleanup and installed over the integration host. Android's foreground activity is `ir.mci.mygame.p2e/.MainActivity`; APK SHA-256 is `DDB7200C82C1C5984204F79F32BBF6E4FB0068CDA1D3C3EC142659FB5F203CD5`. Native SMS/HTTP and keyboard evidence above was collected before the small notifier encapsulation change; final root tests separately reverify its autofill lifecycle. [Build](evidence/phase-05/phase04-05-final-product-build.log) · [Foreground verification](evidence/phase-05/phase04-05-final-product-activity.log) · [APK checksum](evidence/phase-05/phase04-05-final-product-sha256.txt)

D-262 records the independent Two-step password scrim clarification. All Figma access was read-only. Frame/flow ledgers retain exactly 89 and 78 unique identities; the navigation audit remains byte-for-byte unchanged at SHA-256 `310D51040588116715FD9B3D2E95F0F624BE9BA914FABFFC5EB6977BF0C5D262`. No phase gate was changed to PASS, no Phase06 was started and no commit/push was performed.

## Priority handoff — D-268

The owner explicitly prioritizes starting Phases06/07 concurrently and continuing04/05 when capacity permits. Phase05 remains IN_PROGRESS. Account-password, Devices and Two-step implementations/evidence above are retained; final visual/adaptive acceptance, QR computer sign-in/inactivity editing, unsupported auxiliary continuations and iOS execution remain open. This scheduling exception does not certify those controls or retroactively pass the phase. The current root playback checkpoint passed1,668/10 skipped; it does not replace the Phase05-specific native/HTTP evidence. [Current Phase04 checkpoint](settings-phase-04-report.md#playback-checkpoint-and-priority-handoff--d-267--d-268) · [Phase06 kickoff](settings-phase-06-report.md) · [Phase07 kickoff](settings-phase-07-report.md)

## Device inactivity policy editor — D-292,2026-12-03

**Outcome:** the source Devices If inactive for row now opens a supported
server-driven month selector. Selecting changes a draft only; Cancel and Back
discard it and preserve Devices scroll. Save requires the authenticated operation
and matching server readback. Failure retains the draft with Try again; repeated
assignment after an uncertain committed result is idempotent. Busy blocks
duplicate Save, Cancel and dismissal. Account replacement removes stale content
and prevents late readbacks/results from changing the new account.

The optional month_options_v1 capability supplies writable state and ordered
positive allowed months; the confirmed value remains inactivitySignOutMonths.
The client has no fixed options/count/business maximum. Tests also use9/2 and
changed order/removal. A still-valid draft survives refresh, a removed choice
requires explicit reselection and withdrawn/unsupported editing disables Save
with truthful unavailable copy. Missing capability keeps the row inactive. The
temporary authenticated mock operation validates the exact selected month and
rejects direct policy/selection injection. Backend owns inactivity measurement,
calendar semantics and eventual session termination. The mock stores policy;
no client timer or production-expiry enforcement is invented.
[Contract and wire](../../design-system/contracts/settings_device_inactivity.md)

**Source/components:** live read-only228259/228288 confirms the existing label,
blue six-month value, hourglass and chevron, but supplies no selector. R-125
records that missing design. Under D-255's delegated decision authority, D-292
uses existing AppRadio/AppRadioGroup/AppButton and the shared choice-sheet
anatomy. AccountChoiceSheetSurface is feature layer2; the layer3 modal composes it,
with a pure domain model and guarded presentation actions. The old PrivacyAudienceSurface remains a
compatibility wrapper with its exact IDs/anatomy. The new selector identity is
provisional with a null Figma node; no new frame or source approval is invented.
Shared AppSheet motion/Reduced Motion, safe-area scrolling and bundled fonts
remain. No public DS widget, visual token, source artwork or golden baseline was
added. New Light and product Persian remain deferred.
[Live row context](evidence/phase-05/source/228288-inactivity-live-context.txt)

The original hourglass remains the unchanged1,402-byte deviceInactive.svg,
SHA256 C4327F231C1DB46F362851E5388F03A6DE726F067E4BCAFF60BF7DF9DE7A1E41,
at its24px source slot. All142 original-artwork and source-token checks pass.
Current [Devices viewport/full-scroll comparisons](evidence/phase-05/phase05-security-comparisons.json)
were refreshed and inspected: row/card placement, source artwork and blue value
remain; the previously unaccepted low text raster residual is unchanged in scope.
The [1x selector](evidence/phase-05/runtime/phase05-inactivity-en-1.0x.png),
[2x selector](evidence/phase-05/runtime/phase05-inactivity-en-2.0x.png) and
[RTL2x plumbing](evidence/phase-05/runtime/phase05-inactivity-fa-2.0x.png) were
inspected and remain explicitly provisional. The larger view scrolls to its
actions without overflow. RTL evidence is layout resilience, not a Persian
release/translation or a new Figma reference.

Three refreshed Privacy viewport/full-scroll/Points images are byte-identical
to their retained counterparts, proving the shared anatomy extraction preserved
those exact captures. This does not waive their existing final acceptance gate.
[Pixel preservation](evidence/phase-05/phase05-inactivity-privacy-pixel-preservation.json)

**Functional evidence:** six model/action/real-HTTP cases and ten actual-router
cases pass in the full root run. They cover dynamic options/order, strict invalid
input, unchanged/unsupported capability, read-only withdrawal, Cancel/Back/scroll,
committed-response loss/Retry, receipt/readback mismatch, pending duplicate and
dismissal guards, stale account before/during readback and compact1x/2x/RTL.
Two real authenticated accounts retain separate values; public requests and
client metadata injection fail. The earlier scoped96 run preceded only the last
withdrawal case; the complete current root covers all16 new cases.
[Functional6](evidence/phase-05/phase05-inactivity-functional.log) ·
[Current root1836](evidence/phase-05/phase05-inactivity-root-tests.log)

**Android:** one actual scenario passes against cookie-authenticated loopback
HTTP. Cancel after selecting one month sends no write. A test-only operation
wrapper discards the first successful HTTP result after the server commits three
months; the Sheet stays open with the selected draft and Try again. Repeating the
same assignment then confirms by readback, closes the Sheet and shows3 months.
Device count, account identity, session and scope remain unchanged. This result
loss is a client fixture, not a claim of a dropped TCP packet or fake server
success. The first native attempt stopped before UI because the test overrode
accountOperationsProvider twice; filtering the original override repaired the
fixture without changing product behavior or weakening assertions. That failed
log/verdict is retained with the before-override-fix suffix.
[Native pass+1](evidence/phase-05/phase05-inactivity-native.log) ·
[Native scope/restoration](evidence/phase-05/phase05-inactivity-native-verdict.json)

The normal product APK was restored; host/device SHA256 both equal
`c735554ca7f7b0c89ae7774572a3c3d3635c412a9fa14fad5a3b80c89fc3bf4c`.
No integration host remains or foreground start was forced. No OS permission,
security setting, external account or Chrome first-run control was operated.
Actual iOS and production inactivity enforcement are not certified.

**Checks/gate:** root1,836 passed/10 existing skips, independent DS625 and Viewer38
pass, with all three analyses clean. Architecture,36 generated-agent consistency,
1,094-file formatting/zero changes,142 original-artwork verification and source
profile-token checks pass. The final native fixture-only override correction has
its clean analysis/native pass; it does not alter the product tested by the full
root run. No golden was updated. Inventory stays89 unique frames/78 unique flows;
the immutable navigation audit hash is preserved. Phase05 stays IN_PROGRESS.
R-125 is a medium visual/design gap; existing low raster findings, QR computer
sign-in, owner-suspended/unsupported auxiliary continuations and iOS/final
acceptance remain open. Phases06/07 retain priority under D-268. No Phase08,
Figma write, commit or push occurred.

[Final root analysis](evidence/phase-05/phase05-inactivity-final-analysis.log) ·
[DS625](evidence/phase-05/phase05-inactivity-ds-tests.log) ·
[DS analysis](evidence/phase-05/phase05-inactivity-ds-analysis.log) ·
[Viewer38](evidence/phase-05/phase05-inactivity-viewer-tests.log) ·
[Viewer analysis](evidence/phase-05/phase05-inactivity-viewer-analysis.log) ·
[Architecture](evidence/phase-05/phase05-inactivity-architecture.log) ·
[Format](evidence/phase-05/phase05-inactivity-format.log) ·
[Agent sync](evidence/phase-05/phase05-inactivity-agent-sync.log) ·
[Artwork](evidence/phase-05/phase05-inactivity-artwork.log) ·
[Source tokens](evidence/phase-05/phase05-inactivity-tokens.log)
