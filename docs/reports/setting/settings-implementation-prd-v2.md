# Settings & Account v2 — Flutter Implementation PRD

Date: 2026-11-29  
Owner: Cyber Miller  
Status: implementation specification; unresolved behavior is gated, not implicitly approved  
Delivery: ten sequential implementation phases, preceded by documentation preflight  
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

The phase counts below partition all 89 source representations exactly once. Phase 01 supplies the shared foundation used by the remaining phases and owns no final screen representation. Phase 10 also rechecks every earlier family. Sequence is strict: Phase N+1 starts only after Phase N is PASS for its explicitly approved scope.

### Phase 01 — Source, reusable foundation and verification harness (0 final frames)

**Inputs:** this PRD, preflight report, all 89 frame identities, current contracts/generators and dirty-worktree baseline.

**Work:** capture scoped v2 visual/variable/component evidence; establish component and route-migration ledgers; implement only required generic foundations whose contract is known; add Gallery examples for changed DS components; define typed presentation inputs and the mock scenarios required by Phase 02; establish screenshot/interaction capture with bundled fonts. Confirm existing tokens/generators before generating new values. Create no empty feature scaffolding.

**Visual verification:** compare each changed primitive/pattern against its specific source at 1.0x; inspect exact geometry, text style, original assets, hit targets and identity. Source-less/loading variants remain explicit pending items. New Settings Light is deferred by D-231.

**Functional verification:** valid/invalid enum combinations, disabled/loading/press/focus semantics, RTL, 2.0x layout, Reduced Motion, mocked authenticated reads and account-isolation boundary. Run required repository checks for the actual implementation.

**Exit:** reusable foundations actually used by the next phase have contracts, code, Gallery and passing relevant tests; source and route ledgers are complete enough for Phase 02. Unresolved behavior needed by Phase 02 must be answered. A documentation-only preflight does not pass this implementation phase.

### Phase 02 — Account Menu, account switching and session sheets (5 frames)

**Frames:** Main page `224050/224112`; Switch Account `224175`; Help & Support `224480`; Sign Out `224555` (all prefixed `23168:`).

**Work:** replace menu composition and all scroll content; bind identity/statistics to server read models; wire confirmed destinations; implement account selection and host-correct sheets with existing transitions. Apply D-232/D-233/D-235: Help & FAQ stays disabled for now, its eventual destination is direct Help Center, and the separate Help & Support modal trigger stays deliberately open. Implement approved sign-out confirmation/return and switch-network Retry without re-asking these decisions.

**Visual verification:** compact viewport and entire Expand content, top/close chrome, grouped rows/dividers/statistics, actual overlay host/dimming/sheet geometry, entrance/return and scroll restoration.

**Functional verification:** Home entry, Close/Back, one push under rapid taps, switch valid/invalid/network outcomes, selected-account authentication, cancel, failed sign-out, account/cache teardown and stale-response rejection.

**Dependencies:** implement the approved resolutions to OPEN-01/05/07/17 in D-232/D-233/D-235. Manage/Plus/Inventory use their approved temporary equivalents; My Games/Legal use the confirmed families/tabs. Disabled Help and the open modal trigger are explicit owner deferrals, not implemented routes. Do not invent unsupported destinations or substitute Support Chat for Help Center.

**Approved dependency/host resolution:** D-238 preserves the actual new Main menu/scroll beneath every Sheet, overriding only the inconsistent legacy underlays (E-142). D-239 keeps Addresses and Identity verification inactive until Phases07/08. Test their disabled semantics in Phase02; retain flows229880/229881 as deferred, with real activation and route tests due in their destination phases and final integration. No placeholder page counts as implementation.

### Phase 03 — Profile, edit, achievements, My Games and invite (11 frames)

**Frames:** Profile `224267/224346`; Edit `224630/224692/224754`; Achievements `224817/224886`; My Games `224956`; Invite `224992/225306/225620`.

**Work:** compose the new profile from reusable pieces; implement edit and avatar selection/camera access P-02; preserve independent username discoverability versus online state; render achievements/game data and invite data from the mock server; implement QR overlay and approved copy/share behavior. Inspect all chart-like content before adding any custom animation.

**Visual verification:** viewport/full scroll, form focus/keyboard, original achievement/game artwork, progress content, dynamic avatar/cached media and QR size/quiet-area fidelity to source.

**Functional verification:** validation/save failure and confirmed success, picker cancellation/denial, upload progress and account switch, changing game-list sizes, server invite values, copy/share only from available data and QR dismissal. Mock QR must be delivered through the data contract, not embedded in a widget.

**Dependencies:** v2 Save/Cancel destination policy and any source control without a confirmed action. Real image/camera permission chrome is exercised on device; an isolated screenshot is insufficient.

### Phase 04 — Settings hub, Appearance, Language and Sound & haptics (6 frames)

**Frames:** Settings `227674/227738`; Sound `227803/227906`; Appearance `229424`; Language `229452`.

**Work:** compose the full Settings menu; persist/apply approved device preferences; integrate language selection under D-206–D-209 and the runtime font-readiness decision; apply sound/haptic settings to app feedback and supported HTML5 game channels P-04; wire Show page tours again without creating a Settings tour. Appearance selection must respect the scoped Light deferral, and System/Light release behavior needs resolution before activation.

**Visual verification:** full hub content, selected/unselected controls, volume groups/slider geometry, text growth and locale-direction changes, animated navigation and input/press response.

**Functional verification:** persistence after restart/account logout under the selected scope, app-wide effects, real HTML5 audio acknowledgement, unsupported audio channels, Reduced Motion and one replay allowance per eligible tour/page. Do not report working sound solely from changed slider values.

**Dependencies:** OPEN-13, OPEN-18, preference persistence scope, Light/System activation, unavailable language choices and any remaining font-license/activation gate. Do not assume this task resolves those policies.

### Phase 05 — Security, password recovery, devices and two-step (15 frames)

**Frames:** Password & security `226183`; Devices `228259/228297/228335`; Two-step `228387/228419/228464/228515`; Change/reset password `229543/229592/229642/229685/229711/229737/229791`.

**Work:** separate account-password and two-step-password contracts; implement current-password modal, reset-channel modal, Email/Phone alternatives, new password and host toast; device list plus one-session sign-out; two-step off/change sheets. Reuse the existing SMS port and PE-005 where applicable (P-06).

**Visual verification:** correct page versus sheet classifications, both modal keyboards, OTP/password focus/error layout, channel-specific copy, session rows and success toast on Password & security.

**Functional verification:** wrong/current code/password, resend/autofill/manual entry, consent denial, offline and expired response, server-confirmed update/revocation, no duplicate submissions, route state restored after cancel. Email must not request SMS access.

**Dependencies:** OPEN-15 and OPEN-19's two-step continuation, endpoint/response contract and whether the current session can be revoked from this list. Use no broad SMS permission.

### Phase 06 — Linked Accounts, Profile privacy and Legal (13 frames)

**Frames:** Linked `226214/226241/226283/226335/226364/226404`; Legal `226457/226598/226739/226869`; Privacy `228568/228612/228656`.

**Work:** linking/disconnecting state machine with browser-sheet handoff; privacy controls and Points & level modal; shared two-tab legal reader entered from Settings, Account and pre-authentication callers. Preserve independent state meanings and server-owned settings.

**Visual verification:** connected/unconnected rows, link/disconnect overlays, browser viewport/keyboard, host toast, privacy modal, legal tab selection and both full legal documents.

**Functional verification:** cancelled/failed browser flow, callback matched to the initiated operation and confirmed by server, disconnect success/failure, no app token exposed to web content, preference failure retains confirmed value, correct initial legal document and caller restoration without altering authentication state.

**Dependencies:** OPEN-19's disconnect result, supported provider/callback contract and OPEN-08 legal return policy. Do not fake an external provider's credential form or collect its password in Flutter.

### Phase 07 — Addresses, map and manual entry (6 frames)

**Frames:** `227315/227330/227356/227388/227413/227447`.

**Work:** list, map selection, details and manual entry; implement P-03 with the owner-selected Neshan or Balad integration and its real capability adapter. Handle location only when requested/needed. Reuse this family for Shop Delivery's direct map entry with typed caller context.

**Deferred entry activation:** D-239 requires enabling Account Menu Addresses against this real family and verifying flow229880 in this phase. Remove only its temporary disabled callback after the destination is functional; preserve the separate Help/KYC deferrals until their own work is ready.

**Visual verification:** original map chrome/pin/overlays, source form groups, both keyboard states, safe insets and animated page changes. Real map data remains supplied by the selected service.

**Functional verification:** granted/denied/revoked permission, location services unavailable, search/manual choice, coordinate-to-details mapping, server save/error, current-account data, entry from Menu and Shop, cancellation and return with the saved address result.

**Dependencies:** OPEN-04, OPEN-12, credentials/SDK access and save/edit/delete/return behavior. Do not ship a static screenshot as a working map or silently choose a vendor.

### Phase 08 — Identity verification and camera motion (17 frames)

**Frames:** Intro/Document/Front tips/Front camera/Check front `227000/227053/227083/227129/227131`; Back camera/Selfie tips/Face camera/Name/ID details/Keyboard `227179/227181/227240/227242/227259/227276/227295`; result family `227475/227524/227575/227624`; birth-date sheet `229477`.

**Work:** explicit KYC step machine, approved illustrations, wizard/camera guide, P-01 permission handling, capture/retake, details/birth date and server-selected alternative results. Read the motion preflight again and obtain the owner's dedicated animation description before coding unprovided effects. UI development may use server-controlled KYC scenarios; do not claim a production identity/liveness service.

**Deferred entry activation:** D-239 requires enabling Account Menu Identity verification against this real flow and verifying229881 in this phase. Its temporary Phase02 disabled callback is not final implementation or completed navigation.

**Visual verification:** every step and result, guide frame/face ring/artwork, keyboard and date sheet, approved animation timeline in motion and final frame. Camera preview replaces the Figma mock scene; original guide artwork remains intact.

**Functional verification:** first-use/previously-granted/denied/revoked camera permission, retake, switch camera, background/resume/dispose, cancel at every step, server progress/outcomes, birth-date wire versus locale display, interruption and Reduced Motion, Account and Shop entry/return. A client timer must never promote Checking to Verified.

**Dependencies:** OPEN-03, OPEN-16, supported document/input contract and owner motion description. Date defaults, permitted ages/documents and result exit actions are server/product decisions, not deductions from sample copy.

### Phase 09 — Data & storage and Responsible play (9 frames)

**Frames:** Data/storage `228010/228054/228098/228178`; Responsible play `228720/228799/228878/228996/229090`.

**Work:** actual app-owned storage accounting/selected cleanup P-07; responsible-play usage and limit/break presentation P-05; source-accurate charts with separately approved reveal motion. Connect Android Usage Access through a platform port and an approved registered exception; define equivalent supported behavior/limitations for iOS with the owner.

**Visual verification:** chart plot/legend/labels at start/mid/end, different payload sizes/ranges, long numbers, storage categories, three responsible-play sheets and full scroll. Missing usage is unknown/unavailable, never a fabricated zero.

**Functional verification:** measured bytes before/after cleanup, partial failure and re-download; prove tokens, Wallet/progress/save data, installed packages and pending transactions survive. Exercise Usage Access settings round-trip, denial/revocation, foreground versus game-time distinction, actual limit reached and break state, persistence, lifecycle and Reduced Motion.

**Dependencies:** OPEN-14, chart motion description, category cleanup ownership, limit/break enforcement rules and time/day boundaries. Passing a mocked chart test does not certify real OS usage access.

### Phase 10 — Delete account, cross-entry regression and retirement (7 frames + all integration)

**Frames:** Delete account `229193/229225/229247/229273/229299/229325/229349`. Reverify all 89 representations and all 78 documented arrows, plus owner-approved interactions without arrows.

**Work:** initiation modal, reason, identity check, one Code family and confirmed deletion result; final session teardown; remove proven-unused legacy Settings compositions/assets/strings after caller migration. Preserve other feature contracts. Recheck Help Center, Wallet, Notifications and Shop integration through their existing public destinations; no redesign of those external products is implied.

**Visual verification:** all deletion states/overlay hosts, final source comparisons for every in-scope Dark representation and no regressions in shared components/callers. Retain explicit Light deferral rather than reporting full cross-theme visual completion.

**Functional verification:** invalid/expired code never deletes, lost-response handling and duplicate-submit protection, back/cancel, server rejection and confirmed teardown; all external entry/exit paths; account A-to-B isolation; tour replay, local-preference effects, camera/map/audio/usage/cache integration and full required repository checks.

**Dependencies:** OPEN-02, deletion channel/reason contract, final Deleted destination and remaining OPEN-08 actions. Every implemented control needs an approved action; every unresolved control remains an explicit unresolved scope item, not a fake completion.

**Exit:** all ten phase reports pass their approved scope; frame/flow ledgers link fresh visual and functional evidence, registers match implementation, no high/medium unresolved defect remains in delivered scope, and deferred Light/production/vendor limitations are named. Do not claim overall Settings completion while required unresolved behavior or device verification remains.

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

Later required decisions: new Appearance activation with Light deferred, local/account preference scope, unsupported HTML5 audio; tour replay flag timing; password/two-step and linked-provider completion; map vendor/key and address result return; KYC result return, permission explanation and dedicated motion; usage/iOS/limits and chart motion; deletion-success destination. They remain required work rather than silently excluded functionality.

## 11. Reporting artifacts and completion definition

Use `settings-phase-NN-report.md` directly in this folder; use [the report template](settings-phase-report-template.md). Put screenshots, recordings and logs under `evidence/phase-NN/`, referenced from the report. Keep original source evidence separate from runtime captures and comparisons. Read the latest same-phase repair report when resuming after failure.

Every passed report updates the frame/flow ledgers with implementation/test/evidence references and names the next phase. Do not overwrite the source audit to make runtime behavior appear source-approved. Low-severity deviations need explicit registration/acceptance; high/medium in-scope defects block advancement. Owner-approved Light deferral is recorded separately from technical failures.

The final report must state exactly which Settings scope is delivered, what runs on the mock server, which device capabilities were verified, which production contracts remain unwired and which Light visuals await design. It must state that Figma access was read-only. The existence of this PRD, source metadata or green unit tests alone is not completion of the Settings implementation.
