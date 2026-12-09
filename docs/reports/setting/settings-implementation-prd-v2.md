# Settings & Account v2 — Flutter Implementation PRD

Date: 2026-11-29  
Owner: Cyber Miller  
Status: implementation specification; unresolved behavior is gated, not implicitly approved  
Delivery: ten implementation phases, preceded by documentation preflight; D-268 prioritizes concurrent Phases06/07 while04/05 continue at lower priority without a PASS claim.\
Reports: `docs/reports/setting/`  
Decisions: D-229–D-236 (source/scope, shared motion, Light deferral, navigation, repairs and bounded visual acceptance)

## 1. Outcome and source boundaries

Replace the existing Settings, Account Menu and related Profile journeys with the supplied v2 Figma appearance and navigation. Deliver reusable components, accurate layout, real navigation and modal interaction, animated transitions, accessible input and server-backed development scenarios. Existing implementation is migration input, not evidence that a v2 surface is correct.

The authoritative visual source is the read-only [Settings & Menu section](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224048), on `EN - Dark Version - v2`, page `23168:173667`. The [navigation audit](settings-wireframe-navigation-audit-v2.md) supplies frame/flow identities, evidence grades, explicit owner requirements and unresolved questions. It does not supply missing visual specifications or prove Prototype timing.

Architecture v1.3, Addendum v1.4 and newer register decisions govern structure, dependency direction, state, lifecycle and testing. Component reference reports are historical evidence. Their old identity-v1.0 links, blanket motion policy and old file references must not override identity v1.1, current decisions or the new Figma source. HTML must not supply new Settings appearance.

Owner-confirmed planning clarifications:

- Save reports directly in `docs/reports/setting/`; the supplied `23168:227330` link is the address map frame, not a report folder.
- Preserve approved D-205/D-212 Account page motion and shared AppSheet motion where Figma timing is unavailable (D-230).
- Wait for corresponding Figma designs for the new Settings Light appearance (D-231). Do not invent a Light twin or label existing Light rendering a v2 match. Existing app-wide Light support remains a regression concern.
- Ask the owner for dedicated KYC animation when reaching its implementation if no usable design animation is available. Chart animation also requires a measured or approved contract.
- D-232: Help & FAQ opens Help Center directly; the separate Help & Support modal trigger remains pending. Add another account opens sign-in/registration while retaining the current account until new authentication succeeds. Both logout entries share confirmation content on their respective hosts, then SessionTeardown and main Authentication.
- D-233: temporary destination equivalence is Manage account → `/account/edit`, Plus → `/account/plus`, Inventory → `/shop/physical/inventory`. The owner deliberately leaves the Help & Support modal trigger open for a later answer. Do not invent that entry or claim it complete; retain its source representation and report the open interaction explicitly.
- D-235: keep Help & FAQ disabled for now; do not build Help Center as a Phase02 dependency. Preserve the planned direct destination for later activation. Switch-network errors retain the current account and open Sheet with Retry. My games opens the My Games family; Terms of Use and Privacy select the corresponding shared Legal tabs.
- D-236: the owner accepts the identified standard-row raster pair's low residual only, with source500 weight/metrics retained. This does not accept future frames or a global visual tolerance.
- D-237: a failed Exit request preserves the current account and confirmation Modal with error/Retry; failure alone does not perform teardown. Success retains the approved SessionTeardown/Authentication flow and actual session-invalid responses still follow the authentication contract.
- D-238 resolves E-142: all Account sheets preserve the actual new Main menu and current scroll underneath; do not swap in the legacy underlays shown in the source examples. Their own Sheet content/surface still follows Figma.
- D-239 resolves sequential dependencies: Addresses and Identity verification are temporarily disabled in Phase02, then activated against real destinations in Phases07/08. These are explicit Phase02 deferrals, never completed arrows; both remain required by the final gate.

This PRD is not evidence of implemented screens or passed phase gates. No commit, deployment, production API activation or Figma edit is part of this planning change.

## 2. Verified preflight and limitations

Live read-only metadata on 2026-11-29 matched all 89 audit frame IDs, names and dimensions. No missing or extra direct mobile frames were found in the Settings section. Counts are 28 subsections, 14 Expand representations and eight Keyboard representations. The audit lists 69 internal and nine external arrows. This preflight parsed those 78 documented arrows; it did not independently reread their live geometry.

The remaining 67 representations are not 67 independent routes. The audit identifies 17 modal compositions, two modal-dependent Keyboard representations, a separate browser sheet, tabs, toasts and result/input states. Expand and Keyboard never become routes just because they have separate Figma IDs.

Live design context and renders were inspected for Intro Hero `23168:227006` and Camera View `23168:227241`. Recursive motion queries for both returned `{"nodes":[]}`. This means no keyframe tracks were exposed by those queries. It does not establish the absence of inherited interactive variants, Prototype Smart Animate, an externally authored animation or an intended but undescribed motion. Metadata exposed no `hasMotion="true"` markers in the Settings subtree.

A read-only `use_figma` request for targeted Prototype reactions/master links was rejected by the tool approval control because approval policy is `never`. No mutation was attempted. Prototype interaction coverage therefore remains unverified; do not report it as zero. Initial connector reauthentication was resolved before successful metadata/context/motion reads.

Evidence and traceability:

- [Frame coverage](settings-frame-coverage-v2.csv): exactly one delivery phase for each of the 89 representations.
- [Flow coverage](settings-flow-coverage-v2.csv): all 78 documented arrows, with implementation ownership and final integration verification.
- [Preflight evidence](settings-preflight-evidence-v2.json): provenance, comparison result, motion findings and limitations.
- [Preflight report](settings-preflight-report-v2.md): work actually completed and phase-entry status.

No complete new `design/figma/LATEST` snapshot currently exists at that path. Do not generate v2 visual values from the audit's prose or present this scoped metadata capture as a complete token/icon snapshot. Phase 01 must locate the applicable committed token sources, capture the required new evidence and use the repository's scoped generation conventions. A complete canonical snapshot must follow the snapshot skill before publishing its pointer.

## 3. Existing implementation and migration strategy

Current owner: `lib/features/player_profile`, exported through `player_profile.dart`. Existing entrypoints include `AccountMenuScreen`, `AccountDestinationScreen`, `AccountDestination`, `account_reference_pages.dart`, `account_followups.dart`, `account_profile_body.dart` and `presentation/widgets/account_*`. Router ownership is `lib/app/router/app_router.dart`; existing motion is `account_transition.dart` and `auth_transition.dart`. Keep this feature owner unless a concrete dependency problem requires a separate approved architecture change.

Existing account data uses `AccountMenuGateway`, `AccountOperations` and generic `AccountMenuData`. The development gateway currently calls `/v1/missions/account-menu` and `/v1/missions/account-actions`. Treat those as existing development contracts, not an approved production Settings API. Inspect transport authentication before extending them; widget-level headers are not an authentication solution.

Known migration risks:

- **High, destructive flow:** the old account-operation contract test submits `deleteAccount` without the v2 reason/identity/code sequence. The new deletion journey must require confirmed server verification and deletion. Do not reuse that old success path as v2 acceptance evidence.
- **High, navigation/state:** the old `AccountDestination.sheet` classification includes `otherDevices`, while v2 Devices is a page with its own sign-out sheet. Change classification only with route/caller regression coverage.
- **Medium, component boundaries:** large destination/reference files combine many unrelated compositions. Extract reusable pieces before replacing each family; keep widgets presentational and state/routing above them.
- **Medium, compatibility:** `/account`, `/profile`, account destinations and external callers already exist. Maintain a route migration ledger with retain/replace/alias/retire disposition and caller tests. Do not delete an old route or token merely because its source is old.
- **Medium, shared changes in progress:** the working tree already contains Mission, router, DS, localization and register changes. Preserve them. Rebase the touched-file baseline at each phase and avoid unrelated formatting or cleanup.

For each migrated family: inventory current callers and tests; map new source slots to components; replace the family; verify its callers; retire only demonstrably unused code/assets/ARB keys after the replacement passes. Final cleanup happens in Phase 10. Do not perform a broad backend/runtime rewrite as part of this PRD.

## 4. Component ownership and contracts

The owner's three delivery levels map onto the existing architecture; they do not introduce new architectural layers:

1. **Level 1 — Design System:** reusable product-agnostic primitives, components and patterns in `packages/design_system/lib/src`, consumed through `package:p2e_design_system/design_system.dart`. Tokens remain generated from their sources. DS has no feature, API, Riverpod or router dependency.
2. **Level 2 — product composition:** shared presentational widgets only where the existing admission rule and multiple consumers are demonstrated. Single-owner compositions stay under `lib/features/player_profile/src/presentation/**/widgets/`. They receive display-ready text/data, assets, enums and callbacks; no providers, repositories, localization orchestration or navigation.
3. **Level 3 — feature screens/flows:** screen composition, sections/controllers, locale formatting, state and interaction orchestration in `player_profile`; routing/platform integration in `lib/app`. Screens do not style their contents.

Reuse candidates and required proof:

- Buttons, icon controls, text/password/OTP input, radio, checkbox, switch, status badge, segmented tabs, App Bar, PageScaffold, Sheet/Dialog and progress primitives: inspect the current DS contracts and compare their exact Figma axes, size, typography, state and assets. Similar appearance alone is insufficient. Contract before DS change; Gallery, identity and relevant DS tests in the same phase.
- Menu rows, grouped settings rows, statistic tiles and preference rows: determine whether the v2 library exposes a generic family. Extend a matching DS contract only when justified; otherwise keep the Account composition in feature widgets. Do not add a visual `Color`, `TextStyle`, padding or size parameter to evade a missing variant.
- Avatar: reuse `PlayerAvatar` and the image-selection port; profile action/permission orchestration remains outside the avatar widget.
- Device rows, linked-service tiles, achievement tiles, invite progress/activity, address form/map composition, responsible-play charts, KYC instructions/results/camera overlays: default to feature widgets with typed variants and callbacks. Promote only when another actual consumer is identified.
- Multi-step wizard: compare the source `Step Wizard` / `Tour Step Dot` family with existing progress components and Shop usage. Share a presentational composition only after confirming both consumers and contract compatibility.
- Legal reader: reuse the existing public legal route/feature with explicit initial tab and caller context; do not move legal data into the DS or import another feature's `src`.
- Chart plot/legend and camera guide: preserve source artwork/geometry. Do not redraw supplied artwork to simulate motion. A data-driven plot may need a custom painter with a semantic summary, but its source geometry and motion need a contract first.

The component ledger created in Phase 01 must include source node/master IDs, consumers, owner/level, reuse/extend/new decision, variant enums, valid combinations, token bindings, identity/spec, semantics, pressed/focus/disabled/loading behavior, Gallery case and verification evidence. An unmapped visual element blocks implementation of that element.

## 5. Data, local effects and development services

The client implements presentation and supported device behavior. The server remains authoritative for identity, account data, permissions to perform operations, balances and outcomes.

- **Server/account-owned:** profile/avatars, coin and point balances, level, achievements, game lists, invite code/QR payload or image, invite activity, account roster/token-validity response, linked accounts, active sessions, privacy choices, KYC state, verification/deletion responses and any business limit outcome.
- **Device-owned effects:** selected supported app theme/locale under the approved release policy, sound/haptic behavior, permission checks, OS capability access and physical cache accounting/cleanup. Decide persistence scope for each setting explicitly; do not infer that every Settings field is local.
- **Cache:** received profile media, invite code/QR and other approved account content may be cached by account with freshness/invalidation rules. Never use cached balance, KYC state or a cached token as authority for a business/authentication outcome. Drop account-specific display/cache state on account change/logout using session teardown. Preserve pending financial-operation references separately.
- **Ephemeral:** keyboard/focus, unsaved form input, selected picker state, animation controllers and in-flight presentation. Do not persist passwords, OTPs or captured identity images as ordinary cache.

Use the existing host mock-server stack where its contract is suitable. Add documented Settings scenarios/fixtures through that server, behind development wiring, rather than embedding sample amounts, profile images, invite codes, QR artwork, chart series or KYC results in runtime widgets. The appearance fixture may reproduce Figma sample data; a second variable fixture must vary counts, order, content and results. Production builds must not silently fall back to mocks.

Define typed reads/operations and transport mapping before extending the old generic map. The server token attaches through the shared authenticated transport. Test no-session, wrong/expired session and account switch, including a late response from the previous account. Writes need confirmed results and duplicate-submit protection; do not auto-replay uncertain destructive operations. Final production endpoints and authentication protocols are outside this UI task unless an existing API contract supplies them.

Device/platform work is behind shared ports implemented in `lib/app/platform`. Reuse existing SMS User Consent, image-selection, notification, external-link and game-runtime ports before adding packages. Register any new iOS/Android exception; features never branch on platform. Map-vendor API, Usage Access/iOS capability and HTML5 audio-channel compatibility remain explicit dependencies, not simulated success UI.

## 6. Navigation and state model

Use one route per navigable family, with internal state for tabs, keyboard, expanded scroll content, OTP value/error, linked/toast and alternative KYC results. The exact route ledger is an implementation artifact, not a count derived from Figma frames.

- Preserve `/account` and `/profile` callers. Introduce typed family/step/tab identifiers rather than one unbounded destination widget. Route IDs are product concepts, not Figma node IDs.
- Account Menu and Profile both reach Settings. Settings and Password & security share the same Devices and Two-step families. Profile privacy and Wallet also have multiple callers.
- Shop Verify-first enters KYC Intro; Shop Delivery enters Pick-on-map directly, bypassing the Addresses list. Preserve typed caller context without prematurely deciding the unresolved completion destination.
- Authentication legal access must remain available before sign-in. Terms/Privacy are tabs of one reader, with the requested initial document and caller restoration resolved before wiring.
- A sheet overlays its correct host. Browser linking is separate from app authentication. Toasts are feedback on their host, never extra success routes.
- Retain the drawn Delete Code Error-to-Deleted arrow in source traceability, but implement deletion only on a successful server result. Empty/Filled/Error are alternative states of one input family.
- Responsible-play Limit reached reflects an actual limit condition, not an automatic sequel immediately after saving Daily limit.
- Switch Account uses the selected account's server-confirmed token validity: valid to Home, invalid to Authentication. A network failure preserves the current account and keeps its Sheet open with Retry (D-235). Add another account opens authentication while preserving the current account until new authentication succeeds (D-232).
- Back, Close, Cancel, barrier tap, drag dismissal, direct entry and completed Save/Continue each need a documented caller/result policy. D-210 already approves restoring a sheet's caller and using its logical parent on direct entry; v2-specific gaps must still be resolved rather than inventing universal completion destinations.

## 7. Motion and visual requirements

Every active control has approved press feedback. Every page push/pop and modal open/close uses the centralized approved transition. D-230 retains D-205/D-212: full Account content enters in 560ms and returns in 380ms, with existing curves/stationary surface and Account coverage choreography. Keep the existing Account Menu entry/exit and shared AppSheet surface motion. Verify the values from their generated sources; do not duplicate literal durations in features. These are approved engineering motion values, not newly extracted Figma timing.

Dedicated motion contracts must specify trigger, animated properties, start/end states, duration, easing, repeat/stagger, interruption, lifecycle and Reduced Motion:

- **KYC, Phase 08:** inspect Hero `227006`, Camera View `227241`, its guide `I23168:227241;20740:411`, the actual camera frames and source variants. Current keyframe evidence is empty. Before implementation, ask the owner to explain illustration motion, face-turn guidance/progress, capture feedback and whether any loop is intended. Never animate a fake successful verification or manufacture a real capture percentage.
- **Charts, Phase 09 and any earlier discovered chart:** inventory all actual chart nodes from visual context. Get Figma motion if exposed; otherwise show the owner a concrete proposal before coding. Animate server/device data toward its confirmed final values, with defined empty/unknown/zero handling. Never use an animation timer as a business result or permission signal.
- **Reduced Motion:** immediately present the readable final visual state and keep essential status/interaction available. Cancel or pause controllers when leaving, backgrounding, dismissing or changing account. Results must not depend on an animation completing.

Preserve original SVG/image geometry and paint. Dynamic user media stays server-driven and cached under its contract. Do not copy simulated iPhone status-bar time, signal/battery or the mocked camera scene into product UI. System insets and live camera content are platform responsibilities; the guide/control composition remains Figma-driven.

## 8. Ten implementation phases

The phase counts below partition all 89 source representations exactly once. Phase 01 supplies the shared foundation used by the remaining phases and owns no final screen representation. Phase 10 also rechecks every earlier family. Phase N+1 starts after Phase N passes its explicitly approved scope or receives a bounded execution decision. D-249 authorized parallel implementation of Phases04/05 while Phase03 verification stayed open. D-268 now starts and prioritizes Phases06/07 concurrently, with04/05 continued when capacity permits. Final acceptance still requires the evidence for every phase; this scheduling exception does not turn incomplete gates into PASS.

### Phase 01 — Source, reusable foundation and verification harness (0 final frames)

**Inputs:** this PRD, preflight report, all 89 frame identities, current contracts/generators and dirty-worktree baseline.

**Work:** capture scoped v2 visual/variable/component evidence; establish component and route-migration ledgers; implement only required generic foundations whose contract is known; add Gallery examples for changed DS components; define typed presentation inputs and the mock scenarios required by Phase 02; establish screenshot/interaction capture with bundled fonts. Confirm existing tokens/generators before generating new values. Create no empty feature scaffolding.

**Visual verification:** compare each changed primitive/pattern against its specific source at 1.0x; inspect exact geometry, text style, original assets, hit targets and identity. Source-less/loading variants remain explicit pending items. New Settings Light is deferred by D-231.

**Functional verification:** valid/invalid enum combinations, disabled/loading/press/focus semantics, RTL, 2.0x layout, Reduced Motion, mocked authenticated reads and account-isolation boundary. Run required repository checks for the actual implementation.

**Exit:** reusable foundations actually used by the next phase have contracts, code, Gallery and passing relevant tests; source and route ledgers are complete enough for Phase 02. Unresolved behavior needed by Phase 02 must be answered. A documentation-only preflight does not pass this implementation phase.

### Phase 02 — Account Menu, account switching and session sheets (5 frames)

**Owner closure exception — D-242:** Phase02 implementation is closed as
`CLOSED_WITH_VERIFICATION_EXCEPTIONS`, based on the recorded engineering evidence
after the external runner failed. This is a narrowly authorized exception to
the sequential gate for Phase02 only; it is not a technical PASS and does not
waive final acceptance. Phase03 must read settings-phase-02-closeout.md and carry
actual HTTP/native-device testing, text raster resolution and process-restart
recovery certification into final integration. Other phase gates stay unchanged.

**Current carried verification,2026-12-04:** root1,852/10 existing skips, DS625/Viewer38 and all three analyses pass. D-307 verifies actual Android9 Stage/PE-008 cookie/localStorage cleanup. D-311 verifies durable receipt/file reopening/startup Retry/newer-candidate guards and now actual API36 process-kill/relaunch: an identical saved test APK replays the confirmed HTTP logout receipt with zero recovery requests, preserves separate pending/push references and the other account cache, removes old cache/receipt and stays guest. Original APK/permission state and exact fixture cleanup are verified. The server-ACK-to-local-write backend gap, production credential persistence, Account Switch UI/native adoption, every-store coverage, iOS and final source appearance remain unverified. R-128 visuals stay provisional. D-242 stays CLOSED_WITH_VERIFICATION_EXCEPTIONS. [Native recovery](evidence/phase-02/phase02-logout-restart-verdict.json) · [Implementation/guards](evidence/phase-02/phase02-durable-logout-coverage.json) · [Separate native WebView probe](evidence/phase-02/phase02-native-cleanup-verdict.json).

**Frames:** Main page `224050/224112`; Switch Account `224175`; Help & Support `224480`; Sign Out `224555` (all prefixed `23168:`).

**Work:** replace menu composition and all scroll content; bind identity/statistics to server read models; wire confirmed destinations; implement account selection and host-correct sheets with existing transitions. Apply D-232/D-233/D-235: Help & FAQ stays disabled for now, its eventual destination is direct Help Center, and the separate Help & Support modal trigger stays deliberately open. Implement approved sign-out confirmation/return and switch-network Retry without re-asking these decisions.

**Visual verification:** compact viewport and entire Expand content, top/close chrome, grouped rows/dividers/statistics, actual overlay host/dimming/sheet geometry, entrance/return and scroll restoration.

**Functional verification:** Home entry, Close/Back, one push under rapid taps, switch valid/invalid/network outcomes, selected-account authentication, cancel, failed sign-out, account/cache teardown and stale-response rejection.

**Dependencies:** implement the approved resolutions to OPEN-01/05/07/17 in D-232/D-233/D-235. Manage/Plus/Inventory use their approved temporary equivalents; My Games/Legal use the confirmed families/tabs. Disabled Help and the open modal trigger are explicit owner deferrals, not implemented routes. Do not invent unsupported destinations or substitute Support Chat for Help Center.

**Approved dependency/host resolution:** D-238 preserves the actual new Main menu/scroll beneath every Sheet, overriding only the inconsistent legacy underlays (E-142). D-239 keeps Addresses and Identity verification inactive until Phases07/08. Test their disabled semantics in Phase02; retain flows229880/229881 as deferred, with real activation and route tests due in their destination phases and final integration. No placeholder page counts as implementation.

### Phase 03 — Profile, edit, achievements, My Games and invite (11 frames)

**Frames:** Profile `224267/224346`; Edit `224630/224692/224754`; Achievements `224817/224886`; My Games `224956`; Invite `224992/225306/225620`.

**Artwork status (2026-12-01):** P03-SVG-01 is resolved after recovery of the eight original Figma ring and track SVGs and implementation of D-248 ring motion. See the Phase03 report and open-items ledger for source provenance and remaining checks.

**Work:** compose the new profile from reusable pieces; implement edit and avatar selection/camera access P-02; preserve independent username discoverability versus online state; render achievements/game data and invite data from the mock server; implement QR overlay and approved copy/share behavior. Inspect all chart-like content before adding any custom animation.

**Legacy Gallery checkpoint,2026-12-04:** D-305/D-306 verify actual API28/Android9 Invite QR opening without storage permission, on-demand native Deny/error/no image, Retry/Allow and exact authenticated server-PNG export. Own media, original permission semantics and ordinary APK are restored. One composite native scenario passes; QR camera decoding, API26 execution, iOS and final visual acceptance remain open. This does not implement Devices computer-QR sign-in. [Evidence](evidence/phase-03/phase03-legacy-gallery-verdict.json).

**Software readability checkpoint,2026-12-04:** an independent test/tool-only decoder verifies two authenticated HTTP PNG/link/code pairs, eight actual rendered Card/Sheet samples across the existing compact/expanded/scaling/RTL cases, and the retained native Gallery PNG. Thirteen focused tests pass; complete root1,838/10 existing skips, DS625 and Viewer38 pass with clean analyses. Existing package versions and product runtime code are unchanged. Actual camera scanning, iOS and final visual acceptance remain unverified; no phase gate is waived. [Evidence](evidence/phase-03/phase03-independent-qr-coverage.json).

**Visual verification:** viewport/full scroll, form focus/keyboard, original achievement/game artwork, progress content, dynamic avatar/cached media and QR size/quiet-area fidelity to source.

**Functional verification:** validation/save failure and confirmed success, picker cancellation/denial, upload progress and account switch, changing game-list sizes, server invite values, copy/share only from available data and QR dismissal. Mock QR must be delivered through the data contract, not embedded in a widget.

**Dependencies:** D-243 resolves Edit return behavior: successful Save returns to the actual entry; Cancel and Back discard unsaved changes and return to that entry without a confirmation modal. Any remaining source control without a confirmed action still needs resolution. Real image/camera permission chrome is exercised on device; an isolated screenshot is insufficient. Execute the accepted sequence in settings-phase-03-implementation-plan.md alongside this PRD and the navigation audit.


**Owner screenshot follow-up — D-326/D-327:** Main Settings headings and row labels use emphasis ink and supporting copy uses base ink. The shared AppSwitch follows controlled state with coordinated220ms thumb/track/check motion and immediate Reduced Motion. Edit Profile retains the approved two-action AppSheet with a clearer hierarchy. Focused Bio, address, postal code, National ID and related Settings plates are revealed above the OS keyboard where they fit. Verification is recorded in each phase report.

### Phase 04 — Settings hub, Appearance, Language and Sound & haptics (6 frames)

**Frames:** Settings `227674/227738`; Sound `227803/227906`; Appearance `229424`; Language `229452`.

**Work:** compose the full Settings menu; persist/apply approved device preferences; implement the Language screen and isolated selection frame under D-251, with product English and D-206–D-209 retained for the later language release; apply sound/haptic settings to app feedback and supported HTML5 game channels P-04; wire Show page tours again without creating a Settings tour. Appearance selection must respect the scoped Light deferral, and System/Light release behavior needs resolution before activation.

**Visual verification:** full hub content, selected/unselected controls, volume groups/slider geometry, text growth and locale-direction changes, animated navigation and input/press response.

**Functional verification:** persistence after restart/account logout under the selected scope, app-wide effects, real HTML5 audio acknowledgement, unsupported audio channels, Reduced Motion and one replay allowance per eligible tour/page. Do not report working sound solely from changed slider values.

**Dependencies:** OPEN-13, preference persistence scope, Light/System activation, unavailable language choices and any remaining font-license/activation gate. D-253 keeps Text size on Default and inactive pending design. D-257 resolves OPEN-18 with device-local, verified-account-scoped replay allowances and auto-Off after the final eligible tour completes or is skipped.

**Current evidence:** D-258/D-259 define persisted volume and Home balance behavior. D-260 and PE-011 implement device-local app/game/keyboard haptic gates and a provisional strength selector. Android native impact requests, a real HTML5 haptic bridge and app Menu feedback D-263/PE-012 are verified. Menu gain follows Master × Menu and zero mutes native playback. D-264 requires overall Master for SDK-free games through the host; Android Web Audio, media and cross-origin/late frames are verified. D-265/PE-013 requires reliable document-start installation before creating the view. SDK channels retain Master100 to avoid double scaling. D-266 adds persistent, mutually exclusive Mono/Spatial switches and Reset. Android verifies actual host Web Audio downmix configuration across frames and real game-owned HRTF processing; plain media outside Web Audio reports partial Mono. D-284 implements persisted per-game multipliers with global mute priority, server-catalog game selection and a provisional AppSheet editor. Actual Android SDK-free graph/media/child-frame and SDK channel/host tests pass; current scoped evidence is in the Phase04 report. Physical audibility, iOS plain-media/background/native evidence, audio output, Voice/PTT/noise and final visual acceptance remain open. Contract: settings-phase-04-html5-audio-contract.md. See the Phase04 report; this is not a phase PASS.

### Phase 05 — Security, password recovery, devices and two-step (15 frames)

**Frames:** Password & security `226183`; Devices `228259/228297/228335`; Two-step `228387/228419/228464/228515`; Change/reset password `229543/229592/229642/229685/229711/229737/229791`.

**Work:** separate account-password and two-step-password contracts; implement current-password modal, reset-channel modal, Email/Phone alternatives, new password and host toast; device list plus one-session sign-out; two-step off/change sheets. Reuse the existing SMS port and PE-005 where applicable (P-06).

**Visual verification:** correct page versus sheet classifications, both modal keyboards, OTP/password focus/error layout, channel-specific copy, session rows and success toast on Password & security.

**Functional verification:** wrong/current code/password, resend/autofill/manual entry, consent denial, offline and expired response, server-confirmed update/revocation, no duplicate submissions, route state restored after cancel. Email must not request SMS access.

**Dependencies:** OPEN-15 and the endpoint/response contracts. D-252 applies shared Log Out to the current device. The device action contract uses an opaque server session ID. D-254 retains the Two-step page after confirmed Turn off and defers the unsourced password continuations in OPEN-19. Use no broad SMS permission.

**Computer QR continuation:** R-127 requests the missing scanner/confirmation and supported handshake contract. The bounded live read-only check of Devices228259/228297 and card228267 found no reaction destination within those subtrees; it does not prove whole-file absence. Preserve the original inactive card until the continuation is supplied; do not infer authentication from an arbitrary QR or fabricate a desktop session. [Source receipt](evidence/phase-05/source/phase05-devices-qr-reactions-2026-12-03.json).

**Inactivity checkpoint — D-292 (2026-12-03):** the source Devices row228288 now opens a supported server-owned month-options editor. Draft Cancel/Back, confirmed assignment/readback, lost-result Retry, changed/withdrawn options, busy and account guards pass. Six functional/real-HTTP and ten actual-router cases join a passing actual Android Cancel/HTTP/Retry scenario. Root1,836/10 skips, DS625 and Viewer38 pass with clean analyses. The selector reuses the shared choice surface and DS radios/buttons provisionally under R-125; existing Privacy captures are byte-identical. Backend owns calendar inactivity/session expiry; no local timer or production enforcement is invented. [Contract](../../design-system/contracts/settings_device_inactivity.md) · [Native scope](evidence/phase-05/phase05-inactivity-native-verdict.json)

**Current implementation:** D-261 implements the separate Dark account-password branch and its temporary authenticated mock contract. Its seven frames have runtime evidence, Email/Phone route tests, actual changed development sign-in credentials and native Android SMS User Consent/autofill. Requests, successful verification and final commit support lost-response retry; tickets stay session-bound and memory-only. Source artwork and geometry are retained in scoped instance facts. Devices/Two-step originals and actual Android HTTP/keyboard checks are also implemented. Final visual/adaptive acceptance, auxiliary continuations and iOS execution remain open. See `settings-phase-05-report.md`; Phase05 is not PASS. D-268 separately authorizes prioritizing the concurrent Phase06/07 start.

### Phase 06 — Linked Accounts, Profile privacy and Legal (13 frames)

**Execution:** IN_PROGRESS from2026-12-02 under D-268. Phase04/05 reports were read before kickoff. Dark Privacy and complete shared Dark Legal are implemented under D-270/D-273. Actual Android Privacy passes real HTTP, Sheet Cancel/system Back, lost-response Retry, toggle readback and separate-account isolation; captures remain diagnostic. D-274 implements the Linked page, selector and server-confirmed disconnect. D-275's browser operation/state/proof/readback and source toast now pass three actual Android Custom Tab scenarios after D-300's visible accountless Chrome setup: mock page approval, page Cancel and native Back. Actual TAB_SHOWN and content are observed; no out-of-browser test client approves the native case. OS browser chrome uses PE-015; production provider integration, iOS and final phase acceptance remain open. Never certify external provider authentication through a mock form.

**Current Legal verification,2026-12-04:** D-273's extended actual Android scenario verifies Settings-to-Terms and Account Menu-to-Privacy, both full document footers, contents navigation, tab/reset and retained caller scroll/session. Four run-bound app-surface PNGs are inspected. D-310 separately verifies actual anonymous Auth Entry Terms/Privacy links, matching documents/contents, source Back/actual native Back and the same caller/editor/draft/auth state, guest scope and empty cookies. Three additional nonce-bound PNGs export successfully and the original ordinary APK/permissions are restored; its temporary capture cache is removed. Source raster acceptance and iOS remain uncertified. Existing flow238242 now has native caller evidence; no phase PASS follows. [Signed-in callers](evidence/phase-06/phase06-legal-native-coverage.json) · [Anonymous caller](evidence/phase-06/phase06-legal-preauth-coverage.json).

**Frames:** Linked `226214/226241/226283/226335/226364/226404`; Legal `226457/226598/226739/226869`; Privacy `228568/228612/228656`.

**Work:** linking/disconnecting state machine with browser-sheet handoff; privacy controls and Points & level modal; shared two-tab legal reader entered from Settings, Account and pre-authentication callers. Preserve independent state meanings and server-owned settings.

**Visual verification:** connected/unconnected rows, link/disconnect overlays, browser viewport/keyboard, host toast, privacy modal, legal tab selection and both full legal documents.

**Functional verification:** cancelled/failed browser flow, callback matched to the initiated operation and confirmed by server, disconnect success/failure, no app token exposed to web content, preference failure retains confirmed value, correct initial legal document and caller restoration without altering authentication state.

**Dependencies:** OPEN-19's disconnect result, supported provider/callback contract and OPEN-08 legal return policy. Do not fake an external provider's credential form or collect its password in Flutter.

### Phase 07 — Addresses, map and manual entry (6 frames)

**Execution:** IN_PROGRESS alongside Phase06 under D-268. Source list/Map/Details/Manual, geographic Pin/Me, keyboard states, saved-ID Shop return and authenticated temporary raster bindings are implemented. Actual API36 tests cover Approximate Allow, Deny, services-off, pending/background and Settings revocation/same-APK relaunch, including authenticated Save/readback/caller paths. D-302–D-304 also verify pre-authorized acquisition and actual repeated native Deny/Retry/Manual HTTP Save on API28/Android9, with exact permission/flag/APK restoration and explicit guarded cleanup. D-308 adds actual API28 Allow/Me, server search, Details Save/readback and caller/session preservation. Modern denial also passes with automatic framework uninstall disabled. Legacy revocation/services-off, API26, whole Shop/native visual acceptance and iOS remain independent gates. Latest complete checks are root1,852/10 existing skips, DS625 and Viewer38 after D-312 saved-card display grouping; all three analyses are clean. D-312 reuses postal5/5 and adds local-mobile4/3/4 display grouping without changing server/model/cache/request values; English1x and scrolled320px2x EN/RTL captures are inspected, with low font raster still unaccepted. D-308 adds actual API28 Allow and D-309 adds actual API36 keyboard/HTTP regression with restored ordinary APKs. Real provider/style/production wire, R-124 attribution, R-126 Other recipient, remaining legacy/API26/iOS and final visual gates remain open. D-271 keeps Neshan first and provider keys/postal lookup/failover backend-owned; no phase PASS is inferred.

**Frames:** `227315/227330/227356/227388/227413/227447`.

**Field fidelity correction — D-309 (2026-12-04):** fresh read-only normal/keyboard source reads distinguish empty Default Outline/Variant1.5px, empty Focused Outline/Base2px, Written Outline/Base1.5px and focused-written Details Primary1.5px; all strokes are centered. Written uses the existing English/Baseline/Body-Large600 token while placeholders keep Muted/Body-Large400. This corrects D-293's global border interpretation and the field's inside-stroke/placeholder-style reuse. It does not change font assets, global text weights, draft/focus retention, backend behavior or phase acceptance. [Contract](../../design-system/contracts/settings_address_instances.md#field-source-states-and-centered-paint--d-3092026-12-04)

**Latest revocation checkpoint — D-301 (2026-12-03):** actual native Settings denial terminates the original API36 process after Me acquisition. A fresh process continues the identical saved test APK with its scoped cache marker intact, shows no restored Me/implicit permission UI, handles denied explicit access and completes Manual authenticated Save/readback/typed return. Original permissions/flags and ordinary APK are restored. This closes the native Map revocation contract only; explicit fixture mock login does not certify production session/draft recovery, provider data, older Android/iOS or final visuals. [Evidence](evidence/phase-07/phase07-permission-revocation-verdict.json)

**Live-source prerequisite recheck,2026-12-03:** reauthenticated read-only Figma context/screenshots for Details227356 and Step Wizard227393 succeed. The two-segment/current2 source,24px inline inset,12px bottom padding and original complete round-cap artwork agree with the existing AddressSteps contract; no implementation change is needed. This resolves the previous live-read prerequisite only. [Receipt](evidence/phase-07/source/address-step-wizard-reconnected-2026-12-03.json)

**Authentication recheck,2026-12-04:** fresh read-only Step Wizard227393 context/screenshot still succeeds and matches the retained contract/artwork. No product source changes or new phase acceptance follow from this source-only check. [Current receipt](evidence/phase-07/source/address-step-wizard-live-2026-12-04.json)

**Latest native-current-location checkpoint — D-295–D-299 (2026-12-03):** actual Approximate/While using, Me, explicit known-server search, Details Save/readback and caller/session pass with7 Coarse-only samples and0 Fine-granted samples. The installed AndroidX single-current API retains30s freshness/20s deadline. Independent Deny, unanswered-prompt/Home/original-task return, services-off/Manual Save and pre-granted Precise pass with exact permission/flag/APK restoration. The earlier combined Me/Confirm predicate was invalid because the mock only knows its explicit address point; no geocoder was invented. Root1,836/10 skips passes; older Android/iOS, product revocation, provider/source/attribution and final visual gates remain open. [Evidence](settings-phase-07-report.md#actual-approximate-allow-and-current-location-regressions--d-295d-2992026-12-03)

**Latest denial checkpoint — D-294 (2026-12-03):** an actual Android Map/My location/Retry test observes and denies two native Location prompts. Error/Retry, inactive Confirm/no Me, search/Manual and authenticated manual Save/readback/caller/session preservation pass. Exact original grants/flags and the normal APK are restored. Native Allow/revocation, older Android/iOS and final source/provider gates remain open. [Evidence](settings-phase-07-report.md#actual-repeated-android-location-denial--d-2942026-12-03)

**Latest keyboard checkpoint — D-293 (2026-12-03):** source Details/Manual IME compositions now differ correctly; keyed input state/draft survives their change and unfocused borders use source Outline/Base. Actual Android Add/Map/Details Save and repeated Add/Map/Manual/all-fields Save/readback pass with stable real keyboard metrics and the ordinary APK restored. Two enhanced EN/RTL2x regressions, root1,836/10 skips, DS625/Viewer38 and clean checks pass. App-surface captures exclude OS keyboard pixels and do not certify iOS or final source appearance. [Evidence](settings-phase-07-report.md#actual-keyboard-composition-and-android-save--d-2932026-12-03)

**Latest services-off checkpoint — D-291 (2026-12-03):** actual Android Map/My location/Retry returns servicesDisabled, keeps Confirm inactive and preserves search/Manual. Authenticated manual Save/readback returns through Map to Addresses without a coordinate. Original OS switch, permission grants/flags and ordinary APK are restored and verified. No permission-prompt action, provider fix, iOS or final source acceptance is claimed. [State verdict](evidence/phase-07/phase07-location-off-state-verdict.json)

**Latest Location checkpoint — D-289/D-290 (2026-12-03):** actual API36 Coarse-only acquisition passes with30 sampled Coarse-only grant states and zero Fine-granted states. An initial real failure exposed the extra GPS/Fine filter; the adapter now leaves provider authorization and coarse reduction to Android, retaining older-provider SecurityException handling. Prior grants/flags and the ordinary APK are restored. No OS prompt, provider, Location switch, AppOps or background behavior is changed. Permission interaction/services-off, older Android, iOS and final source/provider gates remain open. [Native verdict](evidence/phase-07/phase07-location-coarse-native-verdict.json)

**Latest backend binding checkpoint — D-288 (2026-12-03):** a strict supported backend capability now creates account-owned authenticated tile sources through the existing central transport and fake-only root bindings. Menu/Add activate against the real family when both renderer and lookup exist; the ordinary unconfigured backend remains unavailable. Identical readback retains the source, rotation preserves the camera/form and typed Save/Cancel, and rejected rendition refresh removes an expired binding. Provisional text-only attribution uses existing layer2 tokens under R-124; actual provider tiles/style, branding/link/licensing and production wire remain separate backend/designer gates. The native decode/listener race discovered during verification is repaired with a completion-bound handle and retired-image cleanup. Final tests/evidence are tracked in the Phase07 report. No service key or provider/geocoder implementation is added. [Contract](../../design-system/contracts/settings_address_backend_raster.md)

**Latest geometry checkpoint — D-287 (2026-12-03):** full-bleed canvas, source Pin/preview Ground projection and geographic Me are implemented and verified with actual renderer, animated routes, RTL/resize and Android fixture input. Explicit-only location, background/account clearing and rejection of late replies pass. Existing Me SVG matches live child pixels at1x/3x;142 canonical exports remain. Root1,809 passed/10 skipped, focused88, DS625/Viewer38 pass with clean analyses. Provider tile binding/style/attribution, public activation, remaining native permissions and iOS/whole-frame acceptance remain open; Phase07 is IN_PROGRESS. [Contract](../../design-system/contracts/settings_address_map_projection.md) · [Native scope](evidence/phase-07/phase07-projection-native-verdict.json)

**Latest renderer checkpoint — D-286:** an actual Flutter raster adapter now supports backend-selected XYZ data, covered-viewport readiness, pan/zoom, Account motion/Reduced Motion, owned image/source cleanup and independent Details preview. Movement retires old Confirm; stable surface/preview keys preserve resources across animated push/pop. One actual Android gesture/HTTP/readback/preview/lifecycle scenario passes with a deliberately generated diagnostic tile grid and restored ordinary APK. Final root1,804 passed/10 skipped; focused83, DS625 and Viewer38 pass with clean analyses. This is no provider-data or whole-frame acceptance: backend tile binding/attribution, full-bleed header layout, Pin ground/preview anchor and Me projection remain open. Public activation stays gated. [Contract](../../design-system/contracts/settings_address_raster_renderer.md) · [Native verdict](evidence/phase-07/phase07-raster-native-verdict.json)

**Latest checkpoint — D-285:** Android and iOS now retire pending permission/service-state requests on background, including before acquisition starts. One actual Android prompt/Home/resume test passes without answering the prompt; grants and flags remain unchanged and ordinary APK hashes match after restoration. Complete root1,796 passed/10 skipped, focused82 passed and root analyze/architecture/format/agent checks pass. Unchanged DS/Viewer retain D-284625/38 passes. iOS, permission acceptance/denial/revocation, coarse-only/services-off and real renderer/public map activation remain unverified. Reauthenticated read-only Figma confirms the matching Details/Manual step wizard; no visual change or phase PASS is inferred. [Evidence](evidence/phase-07/phase07-permission-pending-verdict.json)

**Work:** list, map selection, details and manual entry. D-271 selects Neshan first and permits Google for initial deployment if unavailable. Backend owns postal-code resolution, provider keys and failover; Flutter consumes the normalized backend result/capability and contains no service credential. The supplied key is for bounded server-side testing only, not a request to build the production lookup service. Handle location only when requested/needed. Reuse this family for Shop Delivery Add new address218208 direct map entry with typed caller context; preserve the actual Delivery218188 selection host (D-281).

**Deferred entry activation:** D-239 requires enabling Account Menu Addresses against this real family and verifying flow229880 in this phase. Remove only its temporary disabled callback after the destination is functional; preserve the separate Help/KYC deferrals until their own work is ready.

**Visual verification:** original map chrome/pin/overlays, source form groups, both keyboard states, safe insets and animated page changes. Real map data remains supplied by the selected service.

**Functional verification:** granted/denied/revoked permission, location services unavailable, search/manual choice, coordinate-to-details mapping, server save/error, current-account data, entry from Menu and Shop, cancellation and return with the saved address result.

**Dependencies:** OPEN-04, the backend map/result contract and save/edit/delete/return behavior. D-271 resolves OPEN-12 provider priority; working postal lookup and map delivery remain unverified until the backend supplies them. Do not ship a static screenshot as a working map or treat the service key as a Flutter map key.

**Final-wave scheduling — D-314 (2026-12-04):** the owner explicitly authorizes starting Phases08,09 and10 concurrently with highest priority, while repairing unfinished earlier phases as needed. This supersedes the sequential-start boundary for these phases only; none is PASS and no verification/visual requirement is waived. Read each phase report and relevant predecessor carries throughout implementation.

### Phase 08 — Identity verification and camera motion (17 frames)

**Frames:** Intro/Document/Front tips/Front camera/Check front `227000/227053/227083/227129/227131`; Back camera/Selfie tips/Face camera/Name/ID details/Keyboard `227179/227181/227240/227242/227259/227276/227295`; result family `227475/227524/227575/227624`; birth-date sheet `229477`.

**Work:** explicit KYC step machine, approved illustrations, wizard/camera guide, P-01 permission handling, capture/retake, details/birth date and server-selected alternative results. Read the motion preflight again and obtain the owner's dedicated animation description before coding unprovided effects. UI development may use server-controlled KYC scenarios; do not claim a production identity/liveness service.

**Deferred entry activation:** D-239 requires enabling Account Menu Identity verification against this real flow and verifying229881 in this phase. Its temporary Phase02 disabled callback is not final implementation or completed navigation.

**Visual verification:** every step and result, guide frame/face ring/artwork, keyboard and date sheet, approved animation timeline in motion and final frame. Camera preview replaces the Figma mock scene; original guide artwork remains intact.

**Functional verification:** first-use/previously-granted/denied/revoked camera permission, retake, switch camera, background/resume/dispose, cancel at every step, server progress/outcomes, birth-date wire versus locale display, interruption and Reduced Motion, Account and Shop entry/return. A client timer must never promote Checking to Verified.

**Dependencies:** OPEN-03, OPEN-16, supported document/input contract and owner motion description. Date defaults, permitted ages/documents and result exit actions are server/product decisions, not deductions from sample copy.

**Phase08 checkpoint — D-320/D-321,2026-12-05:** strict authenticated KYC mock/controller protocol, shared native camera port/codec/root cleanup and source Intro/Document compositions exist. Root1,954/10 existing skips, DS625/Viewer38 and analyses pass; final presentation-only input repair has five passing source/adaptive widget cases and clean architecture. An actual API36 rear-camera probe verifies OS Allow, JPEG/silent MP4/concurrent sampled frames and disposal; front-camera hardware is absent and physical mirroring/iOS remain unverified. Only the original filtered Intro card uses the new bounded D-321 source PNG render exception, retaining canonical SVG/hash. The complete camera/server route, remaining fifteen representations, motion, result/caller/eligibility binding, permissions/lifecycle/concurrency and final native visual gates remain required. Account/Shop KYC entry is not activated. See settings-phase-08-report.md and evidence/phase-08/phase08-identity-coverage.json; no phase PASS is inferred.

**Phase08 document checkpoint — D-322:** Front tips/Review/Selfie tips bring the implemented source compositions to five. Local front review, server-supplied JPEG/PNG policy, acknowledged uploads/Retry and stale/lifecycle/private-image cleanup guards are tested. Two actual API36 cases now include source Review confirmation with native JPEG and authenticated loopback HTTP front/back ACKs through Selfie tips; they do not prove a routed complete KYC/Face/result flow. Root1,982/10 existing skips, DS625/Viewer38, all analyses/architecture/source formatting/generated checks pass. Full camera overlay source export needs Figma reconnection; its original controls are retained and the guide remains flagged incomplete. Split First/Last source fields, ID/date/keyboard, Face motion/recording, results/caller/eligibility/production/iOS and final source acceptance remain required. D315/E147 correct contradictory source instructions only. See evidence/phase-08/phase08-document-capture-coverage.json; no route or phase completion is inferred.

**Phase08 current camera checkpoint — D-323:** the owner clarified actual rear-camera opening plus the default national-card alignment frame. Figma reconnection resolves the source export gap. Front/Back camera compositions use original338×214 guide/corners/controls/wizard over real aspect-preserved preview with responsive source scrim; no sample card/scene. Eight widget cases cover source geometry, narrow2× EN/RTL, controls and mask pixels; an actual API36 source shutter/Review/HTTP ACK probe passes through Selfie tips. Seven of seventeen source representations now have compositions; complete routing, native permission/lifecycle/flash/gallery, Face, input/date/results/caller/production/iOS and final source acceptance remain required. Root1,990/10 existing skips, DS625/Viewer38 and all analyses/generated/format/architecture checks pass after the recorded incomplete first root run and286-case auth recheck. See evidence/phase-08/phase08-national-card-guide-coverage.json. No phase PASS or public entry activation follows from this bounded probe.

**Phase08 form checkpoint — D-324:** separate First/Last native source fields, ID details and the explicit Solar Hijri birth-date Sheet add three compositions (ten of seventeen). The authenticated mock/controller retains dirty corrections, retries immutable unknown operations and clears on actor/draft replacement; source flat wheel uses backend date bounds/defaults and civil-date conversion. Fifteen calendar/protocol/form cases and six real-font source/adaptive widget cases pass; root2,004/10 existing skips, DS625/Viewer38, all analyses/architecture/generator/format/agent checks pass. Full route, native IME/date Sheet/back handling, Face/Checking/results/caller/eligibility, production/iOS/final visual and prior-phase gates remain required. No phase PASS or entry activation. See evidence/phase-08/phase08-form-coverage.json.

**Phase08 Face checkpoint — D-325:** original Face227240 composition brings the total to eleven.72 original tick masks, server quality/fill, generated original-head yaw prototype and Reduced Motion are tested. The front-port controller now owns recording/samples/backpressure, server completion/clip ACK, immutable Retry and fresh server attempts after partial interruption. Final36 focused cases, DS625/Viewer38, analyses/architecture/format/agent/generator checks pass. Root2620 is still live with partial+1890 output and is not PASS; exact-handle observation and final root recheck remain required. Full routes/results/caller/eligibility, native front/physical motion/IME/permission/iOS/production/final visual and earlier obligations remain open. No entry activation or phase PASS. See evidence/phase-08/phase08-face-coverage.json.

**Phase08 result checkpoint — D-328:** Four read-only Figma result compositions and their original badge/checklist artwork bring direct source compositions to15 of17. The prepared result screen maps server Checking/Verified/In review/Rejected snapshot steps and exposes supplied actions. Root2,031/10 existing skips, DS626/Viewer38, analyses and source checks pass. Result semantic-data binding, Checking polling, back-photo retry, live Account/Shop callers and remaining native gates stay open. See evidence/phase-08/phase08-result-composition-coverage.json.

**Phase08 assessment checkpoint — D-329:** The authenticated assessment drives the result note, typed rows, CTA, foreground polling and back-photo retake. The development server projects confirmed verification to Account/Shop for the same account. The return callback is available for the routed coordinator. Real callers, native integration and final visual gates remain open. See [assessment coverage](evidence/phase-08/phase08-assessment-binding-coverage.json).

**Phase08 routed Account checkpoint — D-330:** Account opens the existing fifteen composed representations through the configured development gateway when verification is required. Routed tests cover permission denial/retry, front review, back and face capture-port coordination, Name/ID/date sheet, authenticated Checking/Rejected/Verified, back-photo retake, Account readback and forced-route draft retirement. Shop Verify first was re-read in Figma and remains the next integration. Native route/keyboard/front camera, production and final visual gates stay open. See [the Phase08 report](settings-phase-08-report.md).

**Phase08 routed Shop checkpoint — D-331:** Shop Verify first now opens the same identity route as Account. Back and Done retain the original prize reference and tender. One authenticated readback refreshes eligibility or offers Retry; stale data is retired on account change. Source screenshot, measured comparison and routed tests cover external connector 238231. See [the Phase08 report](settings-phase-08-report.md).

**Phase08 native checkpoint — D-332:** Both complete Account and Shop routes pass on isolated Android API36 with virtual lenses and the authenticated development handler. Native testing caught a preview rebuild after SDK disposal and verified its retirement fix. Both IME representations have source focus paint and native plate/CTA measurements. Physical direction/mirroring, iOS, production and final source acceptance remain open. See [the native verdict](evidence/phase-08/d332-routed-native-verdict.json).

**Phase08 Intro motion and focus checkpoint — D-333:** Fresh read-only Figma motion results are empty. The delegated Intro motion reveals the original card first and the two badge layers together, in one shared560ms entrance with immediate Reduced Motion. The exact source focused Name glyph replaces the ordinary glyph only during keyboard focus. See [the phase report](settings-phase-08-report.md) for timing frames and remaining gates.

### Phase 09 — Data & storage and Responsible play (9 frames)

**Frames:** Data/storage `228010/228054/228098/228178`; Responsible play `228720/228799/228878/228996/229090`.

**Work:** actual app-owned storage accounting/selected cleanup P-07; responsible-play usage and limit/break presentation P-05; source-accurate charts with separately approved reveal motion. Connect Android Usage Access through a platform port and an approved registered exception; define equivalent supported behavior/limitations for iOS with the owner.

**Visual verification:** chart plot/legend/labels at start/mid/end, different payload sizes/ranges, long numbers, storage categories, three responsible-play sheets and full scroll. Missing usage is unknown/unavailable, never a fabricated zero.

**Functional verification:** measured bytes before/after cleanup, partial failure and re-download; prove tokens, Wallet/progress/save data, installed packages and pending transactions survive. Exercise Usage Access settings round-trip, denial/revocation, foreground versus game-time distinction, actual limit reached and break state, persistence, lifecycle and Reduced Motion.

**Dependencies:** OPEN-14, chart motion description, category cleanup ownership, limit/break enforcement rules and time/day boundaries. Passing a mocked chart test does not certify real OS usage access.

**Storage entrance refinement — D-317:** first reveal blue→green→red→yellow in sequence, with each slice reaching its actual data share before the next begins; gray Other completes last. Keep approved560ms total/easing, skip measured zero-size slices and show final values immediately under Reduced Motion. Rebuild/scroll does not restart entrance. Unknown storage remains unavailable. The actual source ellipse painter/controller and shared fraction mapping have11 passing focused cases, including first valid payload, no replay on equal rebuild, retarget from current presentation and Reduced Motion. Source/Flutter isolated chart comparison is retained; root1,878/10 existing skips, DS625/Viewer38 and all analyses/checks pass. Full Storage-screen/measurement binding and native/final visual verification remain required; no phase PASS is inferred.

**Partial measurement follow-up — D-360:** The ordinary app draws available cache shares against an explicitly labelled Measured storage subtotal. Missing category owners retain unknown row values and disabled selection. This partial presentation uses existing source components and is provisional under R-132. Ordinary Android sign-in, actual measured Images, cleanup to zero and overview readback are verified. See [Phase09 report](settings-phase-09-report.md).

**Shared retention follow-up — D-361:** Keep media cache for reads and applies the registered Images and Reels retention choices. Mixed choices show Custom. Explicit Save, dismissal without saving, partial-failure Retry and account-replacement cancellation use the existing ports and shared AppSheet. The picker is provisional under R-133. The source row and actual ordinary Android persisted readback are documented in the [Phase09 report](settings-phase-09-report.md). D-362 repairs the cross-app Reduced Motion chart-filter failure found during its integrated checks.

**Policy persistence follow-up — D-363:** Store account-owned retention and maximum-size choices in application support, outside disposable cache. Migrate surviving old policy values on read while serializing with Save. Keep media ownership and measured bytes independent. Actual file deletion, account isolation and the ordinary APK reinstallation check are tracked in the [Phase09 report](settings-phase-09-report.md).

**Phase09 route/cleanup checkpoint — D-318:** Settings→Data & storage→Storage usage now uses the real screen triggers and app cache-port binding; source Back/scroll restoration and repeated-tap coalescing are tested. The34-case focused set covers actual FileJsonStore cleanup through the UI, protected/other-account preservation, partial cleanup/Retry, scope guards and chart motion. The mounted chart survives temporary missing data so a completed entry is not replayed after Retry. New original SVGs and source facts use the existing generators. Full media/device accounting, download/retention/saver policy controls, Data usage continuation, Responsible play/native/iOS and final source acceptance remain required; current missing policy values/actions are unknown/inactive, not completed or final-deferred scope. Direct Light entry uses the existing neutral unavailable host and does not implement a new Light layout. Phase09 remains IN_PROGRESS; see its report for current terminal checks.

**Phase09 Responsible play checkpoint — D-334/D-335:** Settings opens the source heading and two chart cards. Both start at zero together on first confirmed usage and share the existing 560ms easing, retarget from the current paint and honor Reduced Motion. The confirmed user-selected daily limit controls the plotted guide and Today denominator. Android Usage Access supplies bounded device-scoped MyGame foreground time. Exact play-session duration, last-week trends, full Daily limit/Break/Limit reached sheets, policy enforcement and final source acceptance remain required. See the [Phase09 report](settings-phase-09-report.md) for verification scope.

**Phase09 gameplay measurement — D-336:** HTML5 uses the native WebView Stage lifecycle and app/route visibility to measure recent game time. This drives the two synchronized charts and most-played rows using the current game catalog. Android MyGame foreground history remains a separately labeled observation. Signed-out, unknown and unobserved data cannot fill the charts. External Android games, comparison history UI, enforcement and source completion remain required.

**Phase09 Take a break checkpoint — D-337:** The routed source sheet uses authenticated server time, explicit confirmation and one immutable retry command. The confirmed break gates new game launches from MyGame and retires the current embedded Stage. External launches, production integration, daily-limit enforcement and the complete phase gate remain open.

**Phase09 daily limit and chart entrance — D-338/D-339:** The source stepper and Remind/Lock options save through authenticated development readback. The measured HTML5 Stage can pause with a 15-minute continuation or exit and gate re-entry under Lock. Both chart fills begin at zero when route entry and the first recorded game-time read have completed. Both use the same 560ms Account easing and retarget from the current paint on account-confirmed changes, with immediate Reduced Motion. The source Trend, external game time, persistent enforcement across account teardown, production validation and the phase gate remain open.

**Phase09 Responsible play empty week — D-340:** Preserve all seven day slots and the Today track on initial use and during a new Saturday–Friday week with no recorded game time. Keep the confirmed daily-limit guide if configured, mark unobserved values as unknown, and omit the average guide and Most played rows until the current week has data. Use the actual civil date to highlight Today and exclude prior-week values from the current-week summaries. The empty layout uses the source chart cards and remains provisional pending a dedicated Figma frame.

**Phase09 Responsible play comparison — D-341:** Compare measured account/device HTML5 duration for elapsed weekdays with measurements for the same weekdays last week. Omit the trend when a comparison cannot be calculated and preserve the empty chart. The green decrease and first Limit reached badge carry the original read-only SVGs. Neutral increase and comparable-equality labels and the Lock variant are engineering decisions. External game time, remaining expanded controls and final source acceptance stay open.

**Phase09 Responsible play reminders — D-342:** The source Limits card includes Break reminders and Late-night reminder with original Figma artwork. Its interval picker loads supported account choices, saves only after explicit confirmation and retains the draft on error. The confirmed switch and interval apply to the active HTML5 Stage. The interval excludes pause, covered and background time. The 23:00 notice uses local time and appears at most once per mounted Stage and civil date. The picker and in-game notices are provisional compositions. Reports & warnings, cross-platform verification and production support stay open.

**Phase09 Responsible play warnings — D-343:** Long session warning and Unusual play alert use confirmed account settings and active WebView gameplay. The unusual-play calculation requires at least three recorded days in the seven days preceding today. Weekly report remains unavailable pending a delivery contract. See the [Phase09 report](settings-phase-09-report.md) for device evidence and remaining gates.

**Phase03/09 confirmed profile photo cache — D-344:** The account read writes the validated server avatar to a scoped disk cache. Only transient transport failures may use the cached photo in an already-authorized surface. Storage usage measures the real file bytes under Images and removes it when selected. Normal session teardown and authenticated photo removal clear the cached copy. Other image/video owners, device capacity and the final visual gate remain open.

**Phase03/09 confirmed Invite cache — D-345:** The authenticated development account read persists one bounded link/code/QR PNG record per account. Invite can use that record with an offline notice upon a transient transport failure, and Retry requests live data. The offline page omits stats, rewards and activity. Selected Images cleanup includes the record's disk bytes, invalidates the offline card and closes its sheet. Session teardown and confirmed withdrawal or invalidation also remove the record. See [Phase09](settings-phase-09-report.md#confirmed-invite-cache--d-345) for verification and remaining gates.

**Phase09 phone storage meter — D-346/PE-019:** Use the installed app footprint and its volume capacity for the source phone meter. Remeasure after selected cache cleanup. Show the real fill fraction and use the explicit unavailable state if a measurement cannot be obtained. Keep on-device capacity and the removable cache inventory independent. Download and retention policies, remaining cache ownership and final source/native verification remain open.

**Phase09 Images retention — D-347:** Enable the existing Images Auto-remove row for the registered avatar and Invite media cache. Persist account-local Never/7-day/30-day choices after explicit Save, discard Back/dismissal drafts and retain failed drafts for Retry. Use serialized age-based cleanup on reads, Storage measurement, Save, app resume. Migrate untimestamped entries on their first enabled sweep and preserve age on unchanged server media. Reels, downloaded games, other image owners, offline memory expiry and final native/source acceptance remain required.

**Phase09 temporary downloads — D-348:** Route new APK downloads through the registered account-hashed archive owner. Measure archive bytes under Games data and protect active downloads and native installs with a process-wide lease. Explicit selected cleanup removes owned unleased orphans and preserves essential files and unknown paths. Use a composite inventory for the existing JSON, Images and archive owners. Native/full-app verification, logout/startup orphan recovery, legacy archives, WebView data and remaining policies stay open.

**Phase09 and Phase10 archive retirement — D-349:** Extend shared development account teardown and confirmed receipt replay to retire unleased owned APK archives for the retiring account. Keep failed filesystem work retryable without repeating the server logout or deletion. Check the retiring scope, credential revision and receipt fingerprint at the relevant boundaries. Preserve active lease ownership and a newer sign-in. Legacy archives and native installer coexistence still require verification.

**Phase09 legacy archive migration and native coexistence — D-350:** Retire old unscoped Android APK files on startup using the old downloader's private directory and archive name, and require a current account archive owner for new downloads. The actual Android installer and the Storage controller share file ownership during native consent. The cleanup test checks live archive protection, post-install release and installed package preservation.

**Phase09 Game downloads retention — D-351:** Enable the Game downloads row with account-local Never/7-day/30-day choices and the same explicit Save, Back and Retry behavior as Images. Expire only abandoned files in the registered APK archive owner from their last modification; active installs and progress are outside expiry. Review the retained EN/Dark row and provisional sheet in the [Phase09 report](settings-phase-09-report.md#game-downloads-auto-remove--d-351). Reels/video cache ownership, network policies and final native and visual acceptance remain open.

**Phase09 Maximum cache size — D-352:** Bind the source overview row to an account preference and actual byte-based eviction for registered downloadable JSON and Images. The default is `1 GB`; a provisional Save/Retry AppSheet also offers `500 MB` and `2 GB`. Protect live installer archives, essential data and other accounts. See the [Phase09 report](settings-phase-09-report.md#maximum-cache-size--d-352) for measured coverage and the remaining media scope.

**Phase09 Reels & videos cache — D-353:** Connect Games Reel playback to account-owned bounded MP4 caching, exact measured bytes, selected cleanup, the D-352 budget and a one-week default retention choice. Keep server-owned Save independent and preserve active playback during disk cleanup. The Android WebView offline replay, routed asset cleanup and provisional EN/Dark row are documented in the [Phase09 report](settings-phase-09-report.md#reels--videos-cache--d-353).

**Standard Android entry regression — D-354:** In development the authenticated sign-in gate verifies the server identity and publishes the verified account scope before entering Home. Test account-owned features from a launch of the ordinary `lib/main.dart` APK and natural sign-in. An injected signed-in scope alone cannot verify this prerequisite. [Ordinary APK verification](settings-main-android-verification-2026-12-06.md).

**Standard Android follow-up — D-355/D-356:** Make the whole editable Bio plate receive taps and retain keyboard clearance. Let the authenticated address book and existing manual form operate without the raster capability. The Map entry still uses the server-authorized renderer whenever available. [Ordinary APK verification](settings-main-android-verification-2026-12-06.md).

**Standard Android deletion follow-up — D-357/D-358:** A touch on the actual OTP plate opens the native keyboard. After the service confirms deletion or logout, shared device cleanup avoids initiating a server bookmark fetch with a revoked session. Confirmed deletion returns to Auth after local cleanup and Back to start. [Ordinary APK verification](settings-main-android-verification-2026-12-06.md).

**Account Menu after re-authentication — D-359:** A fresh Home page can push Account Menu after an authentication redirect discards the preceding navigation stack. The ordinary Android APK verified the sequence from deletion to new sign-in, reopening Account Menu, Settings Log Out and return to Auth. [Ordinary APK verification](settings-main-android-verification-2026-12-06.md).

### Phase 10 — Delete account, cross-entry regression and retirement (7 frames + all integration)

**Frames:** Delete account `229193/229225/229247/229273/229299/229325/229349`. Reverify all 89 representations and all 78 documented arrows, plus owner-approved interactions without arrows.

**Work:** initiation modal, reason, identity check, one Code family and confirmed deletion result; final session teardown; remove proven-unused legacy Settings compositions/assets/strings after caller migration. Preserve other feature contracts. Recheck Help Center, Wallet, Notifications and Shop integration through their existing public destinations; no redesign of those external products is implied.

**Phase10 implementation checkpoint — D-319:** actual Settings→intro→reason→contact→Code family→confirmed Deleted routes are connected. Backend challenge/expiry/attempt/cooldown and idempotent request/confirmation contracts, actual authenticated HTTP, root durable ACK adoption/shared teardown, local-only Retry and newer-account isolation are tested. E-146 corrects six-digit wording while preserving the prefix-plus-five source shape. Seven app-content comparison pairs are retained. The actual API36 Android HTTP/root/native-IME/cleanup/result/Auth-return run passes within its documented startup/test-store limits. Native SMS/lifecycle/restart/iOS, final source acceptance, D-311 persistence limitation and all earlier phase carries remain gates; this does not constitute a Phase10 or overall PASS. See settings-phase-10-report.md and evidence/phase-10/phase10-deletion-coverage.json.

**Visual verification:** all deletion states/overlay hosts, final source comparisons for every in-scope Dark representation and no regressions in shared components/callers. Retain explicit Light deferral rather than reporting full cross-theme visual completion.

**Functional verification:** invalid/expired code never deletes, lost-response handling and duplicate-submit protection, back/cancel, server rejection and confirmed teardown; all external entry/exit paths; account A-to-B isolation; tour replay, local-preference effects, camera/map/audio/usage/cache integration and full required repository checks.

**Dependencies:** OPEN-02, deletion channel/reason contract, final Deleted destination and remaining OPEN-08 actions. Every implemented control needs an approved action; every unresolved control remains an explicit unresolved scope item, not a fake completion.

**Exit:** all ten phase reports pass their approved scope; frame/flow ledgers link fresh visual and functional evidence, registers match implementation, no high/medium unresolved defect remains in delivered scope, and deferred Light/production/vendor limitations are named. Do not claim overall Settings completion while required unresolved behavior or device verification remains.

## Owner-reported runtime repair checkpoint — 2026-12-06

D-365–D-369 and D-371–D-374 repair shared avatar identity, Plus selection motion, independent Responsible switches, selected Storage composition, route/body lifetime, KYC front-camera recovery, location-first addresses and the owner's uniform Settings gray. D-364 adds the scoped native Data usage snapshot. Consult [the repair checkpoint](settings-user-reported-repairs-2026-12-06.md) with this PRD and the immutable navigation audit; older manual-fallback and brighter-hub descriptions are superseded in the named scope. Existing phase gates, backend ownership and deferred Light remain unchanged.

D-375 moves bounded account-specific observed HTML5 play into durable application support. Normal logout/switch flushes and preserves it; confirmed deletion erases it, including guarded cold recovery from the durable receipt. This closes the identified history-reset gap in the supported HTML5 limit path without expanding tracking to unobserved external games. See the [Phase09 persistence checkpoint](settings-phase-09-report.md#durable-observed-play-history--d-375-2026-12-06) and Phase10 deletion/recovery regressions. Overall phase gates remain open.

D-376 closes an identified KYC focus-interruption gap: inactive retires document/Face capture, the flow-owned permission/chooser is preserved, foreground return requires explicit capture Retry and a local front photo retains its Yes/Retake confirmation. Real Android notification-shade interruption and return are verified within the authenticated full Account identity route; physical liveness, production/iOS and final source acceptance remain separate. See [Phase08](settings-phase-08-report.md#native-focus-interruption-and-retained-front-review--d-376-2026-12-06).

## 9. Common phase acceptance gate

Before starting and throughout each phase, consult both this PRD and `settings-wireframe-navigation-audit-v2.md` together. Read the applicable audit sections, frame/flow rows, P requirements and OPEN items alongside the phase scope; neither document replaces the other. Also read the current project rules, owner instructions and already approved answers from the task conversation, applicable registers, the most recent passed report and any repair report. Phase 01 reads the preflight report instead of a predecessor phase report. Record both source-document revisions, relevant audit sections, predecessor path/date and actionable carry-forward items in the new report. A failed phase resumes itself; it does not advance the sequence.

Every report must contain separate outcomes for **source**, **visual**, **functional**, **motion/accessibility**, **automated checks** and **integration/platform**. Overall values are `NOT_STARTED`, `IN_PROGRESS`, `BLOCKED`, `FAIL` or `PASS`; evidence items may be `NOT_RUN` or `DEFERRED_BY_OWNER`. A test command exiting zero does not establish visual acceptance. An unavailable required device/test/source is not a pass.

Visual evidence requirements:

- Source/render pair per affected representation at matching viewport, layout state, data and 1.0x scale; compare complete scroll content and actual keyboard/modal states. Use deterministic development server payloads and bundled fonts.
- Record frame node, runtime locator, fixture/scenario, account alias, platform/build, viewport/DPR/insets, locale, theme, text scaler and source capture time/hash. Never store actual tokens, OTPs, private identity photos or passwords in logs.
- Inspect layout metrics, typography, assets, color/paint, clipping, scroll reachability and modal host. Screenshot-diff/overlay evidence supplements human inspection; do not create forbidden product-screen golden baselines.
- Dark source match plus en/fa and Compact 1.0x/2.0x safety; Medium/Expanded use only existing approved adaptive rules. New Light visual matching is deferred by D-231; test existing Light behavior for regressions without certifying a missing design.

Functional/motion evidence requirements:

- Exercise every active control and entry, Back/Cancel/Dismiss/Save/Continue and direct-entry policy, rapid taps, field validation/keyboard/focus, loading/empty/error/offline/success where applicable.
- Test more than one backend payload, authentication/account isolation and delayed/out-of-order responses. Confirm writes and business results only from the server.
- Observe entrance, intermediate and final motion states, return direction, interruption, repeated open/close, Reduced Motion and lifecycle. Test device/native integration on actual supported targets; record unsupported/unavailable targets honestly.
- Add meaningful logic/widget/integration regressions for changed behavior. DS visual changes need Gallery/identity/spec and authorized DS golden review. Never update goldens merely to silence a failure.

Required implementation checks in root, DS package and independent Viewer (analyze/test each independently):

```text
dart format --set-exit-if-changed .
flutter analyze
flutter test
dart run tool/check_architecture.dart
dart run tool/agents/sync_agent_files.dart --check
```

On a dirty workspace, inspect formatting scope first and preserve unrelated changes. Record exact command, cwd, exit result and log; distinguish pre-existing failures from introduced regressions without waiving the gate silently. Run canonical-agent sync after changing a scoped rule. Do not edit generated files manually.

## 10. Open-decision workflow

Carry every OPEN item from audit section 9. OPEN-06 and OPEN-11 are resolved in that source; OPEN-05 is resolved only for server-validity-based account selection. OPEN-10 concerns flow documentation/legend rather than a blocking runtime color contract. OPEN-09 remains unverified Prototype evidence, now with a tool-approval limitation.

Ask focused questions at the earliest phase that depends on them; continue independent work while waiting. Do not ask the owner to repeat decisions already recorded. Record approved answers using `p2e-design-registers`, update the applicable canonical rule when needed and regenerate tool copies. Proposed API payloads, route returns, unsupported capabilities and motion must not become approved simply because they appear in this PRD.

Phase02 entry decisions are resolved by D-232/D-233/D-235: preserve the approved add-account/session/logout behavior and temporary Manage/Plus/Inventory destinations; wire My Games and the two Legal tabs; keep Help & FAQ disabled for now. Help & Support modal entry remains deliberately open by owner direction. Verify these policies in Phase02 rather than re-asking them. Later activation of Help Center still requires its real destination; a disabled link is not a completed238243 navigation path.

Later required decisions: new Appearance activation with Light deferred, the scope of the remaining preferences, unsupported HTML5 audio, password/two-step and linked-provider completion, map vendor/key and address result return, KYC result return, permission explanation and dedicated motion, usage/iOS/limits and chart motion, and the deletion-success destination.

## 11. Reporting artifacts and completion definition

Use `settings-phase-NN-report.md` directly in this folder; use [the report template](settings-phase-report-template.md). Put screenshots, recordings and logs under `evidence/phase-NN/`, referenced from the report. Keep original source evidence separate from runtime captures and comparisons. Read the latest same-phase repair report when resuming after failure.

Every passed report updates the frame/flow ledgers with implementation/test/evidence references and names the next phase. Do not overwrite the source audit to make runtime behavior appear source-approved. Low-severity deviations need explicit registration/acceptance; high/medium in-scope defects block advancement. Owner-approved Light deferral is recorded separately from technical failures.

The final report must state exactly which Settings scope is delivered, what runs on the mock server, which device capabilities were verified, which production contracts remain unwired and which Light visuals await design. It must state that Figma access was read-only. The existence of this PRD, source metadata or green unit tests alone is not completion of the Settings implementation.
