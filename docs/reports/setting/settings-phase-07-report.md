# Settings v2 — Phase07 implementation report

## Location-first address flow — D-373 — 2026-12-06

See [the current owner-reported repair checkpoint](settings-user-reported-repairs-2026-12-06.md) for implementation, terminal tests and native evidence. It takes precedence over older descriptions of the repaired behavior. Full phase acceptance remains separate; no phase PASS is inferred.


D-356 keeps the authenticated address book available when the backend supplies addresses without a raster capability. Add opens the source manual form in that state and still opens Map when the renderer and lookup are available. Existing address actions keep server-confirmed readback. The focused app-router test exercises both paths against the authenticated development service. The production map provider and postcode service remain backend dependencies. [APK verification](settings-main-android-verification-2026-12-06.md) · [Focused checks](evidence/main-android/addresses-fallback-focused.log).

Started: 2026-12-02
Overall: IN_PROGRESS, highest priority alongside Phase06 under D-268. The [Phase06 report](settings-phase-06-report.md), Phase04/05 checkpoints, [PRD](settings-implementation-prd-v2.md) and [navigation audit](settings-wireframe-navigation-audit-v2.md) are the active references.

Latest UI repair — D-312,2026-12-04: saved-address cards now apply the source postal5/5 and local-mobile4/3/4 grouping at presentation, using the existing postal helper and a scoped pure shared phone formatter. Model/cache/request values stay raw. The fresh read-only227315 screenshot is byte-identical to the retained source; the new source/runtime comparison and scrolled320px2x EN/RTL recipient captures were inspected. Ninety focused cases, final two overlapping scrolled cases, root1,852/10 existing skips, DS625/Viewer38 and all three analyses pass. New ordinary APK75e50269 builds/installs on API36 with unchanged permissions and no app-data clear; this increment does not claim a new native formatted-card scenario. Low font raster, provider/iOS/Other recipient and final phase acceptance remain open. [Current comparison](evidence/phase-07/runtime/phase07-addresses-d312-comparison.png) · [Coverage](evidence/phase-07/phase07-saved-address-format-coverage.json).

Current checkpoint: source list/Map/Details/Manual, geographic Me/Pin, keyboard states, saved-ID Shop return and authenticated raster bindings are implemented. D-295–D-299 verify Approximate Allow/Me/known-server search/Details Save and native Deny/background/services-off/Precise. D-301 verifies Settings revocation/OS termination and same-APK fresh-process return on API36. D-302–D-304 also verify pre-authorized acquisition and actual repeated native Deny/Retry/Manual authenticated Save on API28/Android9, with explicit guarded package cleanup; modern denial passes the retained-package regression. D-308 now verifies actual native API28 Allow/Me, explicit server search, Details Save/readback and caller/session preservation. Original grants/flags and ordinary APKs are restored. Provider/style/wire/R-124 attribution, legacy revocation, API26/iOS, R-126 Other recipient and final visual acceptance remain open. Fixture mock login does not certify production session/draft recovery. D-271 keeps Neshan preferred and geocoding/keys backend-owned; Phase06/07 priority remains D-268. Historical checkpoints remain below; final evidence is at the end.

Figma reconnection checkpoint,2026-12-03: live read-only context/screenshot for Details227356 and metadata/context/screenshot for the Manual Step Wizard227393 now succeed. Both use the existing two-step/current2 contract; inline24px, bottom12px, nested354px/4.01px, gap6px and complete original round-cap export remain consistent. AddressPageLayout does not add another inset. No code, token or artwork change is required. This closes only the live-source-reading prerequisite, not native map/final frame acceptance. [Source receipt](evidence/phase-07/source/address-step-wizard-reconnected-2026-12-03.json).

Authentication recheck,2026-12-04: following the owner's reconnection message, a fresh read-only Step Wizard227393 context and screenshot succeed again. The current2/steps2 states,24px inline/12px bottom padding and6px gap agree with the existing contract and unchanged original artwork hash. AddressSteps and its page host were inspected; no product code/artwork change or new native test is needed for this source-only recheck. A further reconnection follow-up succeeds and its screenshot is byte-identical to this retained render. Whole-frame/provider/iOS visual gates remain open. [Current receipt](evidence/phase-07/source/address-step-wizard-live-2026-12-04.json) · [Follow-up receipt](evidence/phase-07/source/address-step-wizard-followup-2026-12-04.json) · [Live source render](evidence/phase-07/source/address-step-wizard-live-2026-12-04.png).

Current-source recheck: the newly downloaded read-only Details227356 PNG on2026-12-03 is byte-identical to the retained source. No new design change or authentication blocker was observed. Older comparison PNGs remain historical. D-309 now corrects D-293's broad border interpretation using actual Default/Focused/Written source states, centered strokes and Written typography; D-293's separate native keyboard/focus evidence remains. The actual Shop Delivery Add/Cancel/Map Save/explicit Continue/Review path already passed in phase07-shop-map-native.log and is not rerun merely because an old checkpoint lists it as pending. Remaining whole-Shop visual acceptance is distinct from that resolved functional scenario. [Current source receipt](evidence/phase-07/source/227356-live-recheck-2026-12-03.json) · [Existing Shop native verdict](evidence/phase-07/phase07-shop-map-native-verdict.json).

Latest Location repair — D-289/D-290: actual Android Coarse-only acquisition now
passes after removing the client GPS/Fine filter. The OS retains full authority
over provider eligibility and privacy-reduced output. Prior grants, flags and
ordinary APK are restored; root1,820/10 skips and focused86 pass. Coarse-only
acquisition is resolved for this API36 fixture. Permission interaction,
services-off, older Android, iOS and the other Phase07 gates remain open.

## Source

Read-only Figma supplied high-fidelity contexts and renders for all six representations: Addresses227315, map227330, Details227356, Manual227388 and keyboard states227413/227447. No sparse source was used. The source differentiates list, actual map, map-selected details, manual entry and native keyboard compositions. Twenty-three original SVGs from the first list/manual batch were downloaded and hashed. They are not yet claimed as integrated product assets. [Address source](evidence/phase-07/source/227315.png) · [List context](evidence/phase-07/source/227315-context.txt) · [Manual context](evidence/phase-07/source/227388-context.txt) · [Manual keyboard](evidence/phase-07/source/227447-context.txt) · [Asset hashes](evidence/phase-06/phase06-07-source-asset-checksums.json)

## Implementation and functional evidence

Typed account addresses and bounded coordinates are implemented. Missing manual coordinates stay absent; unsupported variants, duplicate IDs and multiple defaults fail parsing instead of being silently repaired. The development server supplies independent sample addresses for each authenticated account. Focused tests cover the real source sample inputs, absent optional recipient/coordinate, duplicate IDs, unavailable list and invalid/non-finite coordinates. These are server/model tests; manual save/edit/delete and UI routes remain open. [Combined data regression](evidence/phase-06/phase06-07-server-data.log)

## Components, visual and motion

Reuse existing layer2 Back bar, Page Header, source cards, typed fields, buttons and switches where the source contract matches. New address cards/step indicator/map chrome belong to the feature until a second owner exists. Map and location capability adapters belong outside presentation. No new visual primitive has been introduced and no source screenshot is used as a working map. Shared Account motion applies; visual and keyboard acceptance have not run yet.

## Dependencies and next work

The shared Phase06/07 data increment has clean root analysis, three passing focused tests, source format, architecture and agent-sync checks. It has no new screen or native map acceptance yet. [Analysis](evidence/phase-06/phase06-07-data-analysis.log) · [Focused data tests](evidence/phase-06/phase06-07-server-data.log) · [Architecture](evidence/phase-06/phase06-07-data-architecture.log)

At kickoff OPEN-12 still lacked a vendor selection. D-271 now selects Neshan first and permits Google for initial deployment if unavailable. Backend owns postal lookup, credentials and fallback. The owner's test key was used only in memory; no client/provider package or production geocoding service was introduced. Current-location permission is requested only on its corresponding action, never merely by opening a manual form. [Backend boundary and sanitized test](settings-phase-07-backend-location-boundary.md)

The list/manual increment is implemented below. Next remains the actual service map, Details and full caller integration. Account Menu Addresses stays inactive until the real map entry is ready under D-239. Shop direct-map entry and native location evidence remain required. English/Dark only; Figma remained read-only and no commit/push occurred.

## List/manual UI and server save — D-272

The actual Dark /account/addresses and /account/address-manual routes now render server addresses, source Home/Work cards, source required fields, Home/Work/Other choices, default switch and pinned footer. Existing13 original SVGs were integrated without rewriting paths; complete Account artwork now totals120 instances. The complete Step Wizard export replaced the earlier stretched-dot attempt, correcting its caps. Source text facts were re-read directly after Figma reauthentication; card body/metadata now use the full14/18 and12/14 source styles. [Instance contract](../../design-system/contracts/settings_address_instances.md) · [Original manifest](../../../design/figma/2026-12-02_settings-address-instances/artwork.json) · [Read-only exact export and typography](evidence/phase-07/source/227393-read-only-export.json)

Manual Save submits the normalized draft to the authenticated development server and requires a matching receipt plus readback. Server allocates address IDs, validates source-required fields and10-digit postal code, scopes changes to the account and keeps at most one default. Unchanged Retry reuses its request ID, so a response lost after commit does not create a duplicate. Changed payload with a reused key is rejected. Edit keeps recipient metadata and clears coordinates if the address text changes; manual entries never invent a point. Save returns a typed server address to a pushed caller or opens the list for direct entry. Back discards drafts. Account changes replace controllers and reject stale outcomes.

The182-case route/server/legacy-layout regression passed. It verifies actual list/manual Save, validation, Persian-digit wire normalization without Persian release, a committed-but-lost response followed by idempotent Retry, reload, edit Cancel and cross-account server isolation. Four additional focused cases pass compact320/2× EN/RTL keyboard layout and replacement of an account while Save is pending; the new draft remains empty and interactive after the old response. [Regression](evidence/phase-07/phase07-address-regression.log) · [Adaptive/account replacement](evidence/phase-07/phase07-address-adaptive.log)

Two source/render comparisons cover the list and Manual frame. Original slots, grouping, fields, default switch and pinned CTA are retained. Dynamic fixture postal/phone formatting and small text-raster/card-height differences remain visible and unaccepted; keyboard source/native comparison and final phase acceptance remain open. The exact source step's16.01px layout uses the existing16px slot with transparent SVG-tail overflow, documented in the instance contract. No golden baseline changed. [Comparison index](evidence/phase-07/phase07-address-comparisons.json) · [List](evidence/phase-07/runtime/phase07-addresses-comparison.png) · [Manual](evidence/phase-07/runtime/phase07-address-manual-comparison.png)

Map and map-selected Details are still open. The list Add control and Account Menu entry remain deliberately inactive; the source's map route is not replaced by a fabricated map or silently bypassed. Provisional edit-to-manual behavior and empty/error states are D-272, not separate source frames. An Other-category saved card provisionally reuses the original location glyph, not the Home glyph; its separate source card variant remains unprovided. Neshan postal lookup remains backend work; the successful public-coordinate smoke test is not promoted into a postal success.

## Android HTTP/keyboard and final checks

The actual Android16 integration passed. It logs in through the real local HTTP authentication endpoint/cookie transport, opens the actual router/manual form, focuses the real field, verifies the native FlutterView keyboard inset and Save position above it, enters all four values, saves and reads the three-address result from the server. The saved record has the requested postal code, no fabricated coordinate, a server ID/request receipt and exactly one default. No Neshan credential or geocoding result participates in this test. [Native test](evidence/phase-07/phase07-address-native.log)

Earlier attempts exposed an import omission in the isolated fixture, then a native focus gap that widget enterText had bypassed. The field now focuses from a tap on its input surface; the final native test asserts that focus and actual OS inset. The body's MediaQuery inset is consumed by Scaffold after resizing, so the final test correctly reads FlutterView. These failed attempts remain separate evidence and are not counted as passes. [Before fixture import](evidence/phase-07/phase07-address-native-before-import.log) · [Before native inset probe](evidence/phase-07/phase07-address-native-before-inset-probe.log) · [Before focus correction](evidence/phase-07/phase07-address-native-before-focus.log)

Independent complete suites passed root1,699/10 explicitly skipped, DS625 and Viewer38; all three analyses passed. The root pass precedes the final small native-focus correction and provisional Other-card glyph correction; those final changes have36 passing router/server cases and the actual Android pass, not an invented later full-root result. Source format checked1,016 Dart files, architecture/36 generated-agent consistency passed, and the generator verified120 original Account instances. No golden baseline changed. [Complete root](evidence/phase-07/phase07-address-root-tests.log) · [Final36 cases](evidence/phase-07/phase07-address-final-regression.log) · [Root analysis](evidence/phase-07/phase07-address-analysis.log) · [DS analysis](evidence/phase-07/phase07-address-ds-analysis.log) · [DS tests](evidence/phase-07/phase07-address-ds-tests.log) · [Viewer analysis](evidence/phase-07/phase07-address-viewer-analysis.log) · [Viewer tests](evidence/phase-07/phase07-address-viewer-tests.log) · [Format](evidence/phase-07/phase07-address-format.log) · [Architecture](evidence/phase-07/phase07-address-architecture.log) · [Agent sync](evidence/phase-07/phase07-address-agent-sync.log)

The provider-boundary scan found no service key in product/server source, assets, native trees, tools or reports. The key was used only in the bounded in-memory request described above; no secret config file was created. A fresh provider/key is not required from the owner for manual input work. [Boundary evidence](evidence/phase-07/phase07-provider-key-boundary.json)

After the final native test, the ordinary development product was rebuilt and restored. Host/device APK SHA-256 both equal982DD49F38BB1A3FA29A5890DDB04D3EEB9D1764AEF09D95C8170CAF3186493A and MainActivity is foreground. The emulator is not left in the integration host. [Product build](evidence/phase-07/phase07-address-product-build.log) · [Installed verification](evidence/phase-07/phase07-address-product-verified.json)

Coverage remains89 unique frames/78 unique flows. The navigation audit is unchanged at SHA-256310D51040588116715FD9B3D2E95F0F624BE9BA914FABFFC5EB6977BF0C5D262. Phase06/07 remain the priorities under D-268; Phase07 is IN_PROGRESS for real map/Details, public Add/Menu activation, Shop return, location permission/native evidence, final visuals and iOS. Backend postal lookup is explicitly outside this frontend implementation scope under D-271; it remains an integration dependency rather than a fabricated frontend capability. Figma was only read/exported, never mutated. No commit or push occurred.

## Address Details checkpoint — D-276

**Source:** Details227356 and map227330 high-fidelity context/screenshots were re-read after Figma reconnection, strictly read-only. The Details form now uses the actual source heading, step indicator, category pills, four required inputs and pinned Save. It omits the default switch absent from this frame. The source multiline layout column and five/five postal display are retained; wire postal data remains10 ASCII digits. [Source](evidence/phase-07/source/227356.png) · [Updated instance contract](../../design-system/contracts/settings_address_instances.md)

**Functional:** /account/address-details?selection=<opaque-id> resolves only a validated selection from the authenticated current account. The development server supplies a clearly bounded test selection, not a claimed Neshan/postal result. Save preserves its exact point and selection while address text is unchanged, and clears both after manual address correction. Foreign selections and point/address tampering are rejected. Matching receipt/readback precede a typed AccountAddress return to the pushed caller. Server-owned default choice is retained. Account replacement clears private draft controllers; unsupported selections show the existing provisional Retry state. [Normalized selection contract](settings-phase-07-backend-location-boundary.md)

**Visual:** three source/render comparisons now cover list, Manual and Details. The new Details comparison was visually inspected: source form grouping, line wrapping, postal grouping and pinned Save are present. The real map preview/Edit on map remains missing (medium impact), explicitly shown as unavailable; no screenshot substitutes for a working map. Small text raster/stroke differences remain unaccepted (low). Source keyboard appearance has not been accepted. No frame or phase PASS is inferred. [Comparisons](evidence/phase-07/phase07-address-comparisons.json) · [Details comparison](evidence/phase-07/runtime/phase07-address-details-unavailable-preview-comparison.png)

**Motion/accessibility:** existing shared D-230 navigation and Reduced Motion remain. Compact320px at2x with EN/RTL and keyboard inset passes widget checks, including Save visibility and scrollable required fields. This does not claim Persian release or actual map-to-Details transition evidence.

**Automated checks:** complete root1,736 passed/10 explicitly skipped, DS625 and Viewer38 passed; all three analyses have no issues. The204-case focused server/form/router regression passes, including typed return, selected point preservation, manual correction, foreign ID rejection and adaptive keyboard cases. Architecture and source format (1,044 files, zero changes) pass; the existing artwork generator verifies126 originals and generated-agent consistency verifies36 files. Earlier failing attempts remain separate logs, not counted as acceptance. [Root](evidence/phase-07/phase07-details-root-tests.log) · [Focused204](evidence/phase-07/phase07-details-regression.log) · [Root analysis](evidence/phase-07/phase07-details-analyze.log) · [DS analysis](evidence/phase-07/phase07-details-ds-analyze.log) · [DS tests](evidence/phase-07/phase07-details-ds-tests.log) · [Viewer analysis](evidence/phase-07/phase07-details-viewer-analyze.log) · [Viewer tests](evidence/phase-07/phase07-details-viewer-tests.log) · [Format](evidence/phase-07/phase07-details-format.log) · [Architecture](evidence/phase-07/phase07-details-architecture.log)

**Integration/platform:** ordinary lib/main.dart fake-backend APK built and was installed on emulator-5554. Host/device SHA-256 both equal e5a152af0358d6da61746bec6742ec83594ae0853d023feea62914dd1b9cbfbf. No integration host remains and no foreground activity was forced. Details native IME/HTTP execution has not run; earlier Manual evidence remains scoped to Manual. iOS, actual map/search/location permission, Shop direct-map/caller integration and public Add/Menu activation remain open. No key, production geocoder, new DS widget, golden approval, commit or push was introduced. [Build](evidence/phase-07/phase07-details-product-build.log) · [Installed verification](evidence/phase-07/phase07-details-product-verified.json)

**Overall: IN_PROGRESS.** This checkpoint completes the source form and backend-selection boundary, not the source map flow229839. The frame/flow/component/route ledgers and PRD reflect that distinction; the immutable navigation audit remains unchanged. Phase06/07 retain priority under D-268.

## Map chrome, lookup boundary and route forwarding — D-277

**Source:** read-only high-fidelity227330, footer227345, metadata and existing-node exports supplied the actual Back/search, controls, callout/Pin and persistent footer. Ten exact SVG exports and bounded appearance facts were added; the complete retained Account artwork count is136. No street/base-map artwork was used in the app. [Source](evidence/phase-07/source/227330.png) · [Read-only facts/exports](evidence/phase-07/source/map-export-read-only.json) · [Map instance contract](../../design-system/contracts/settings_address_map_instances.md)

**Implementation:** /account/address-map composes feature layer2 chrome over an app-injected renderer; no public DS widget was added. Explicit renderer readiness precedes lookup/controls. Center/search changes clear the old selection immediately; generations reject old results and account/session replacement disposes private state. Renderer Retry disposes its old instance and rejects callbacks from it. Backend-confirmed selection ID, address and point must match the authenticated account readback before Details. Details Save returns its typed saved AccountAddress through Map to the caller; Cancel restores Map. The actual Manual route and Cancel restore also work from the unavailable-map state. Manual Save forwarding uses the same route result path but has no separate end-to-end Map Save acceptance yet.

**Server boundary:** authenticated development search/resolve return only the current account's explicit fixture matches; unknown coordinates return no match. HttpDevAddressMapGateway uses shared authentication and aborts requests on disposal. Real loopback HTTP verifies401 without login, independent account IDs, known/unknown coordinates, empty/malformed input rejection and account-menu readback. This is a mock contract, not provider geocoding. No service key, web-map key, external provider request or production backend implementation was added. [Backend boundary](settings-phase-07-backend-location-boundary.md)

**Functional evidence:** the final12-case set passes actual-router Confirm/Details Save/typed return, source list Add with injected capability, Manual Cancel, server search/result movement, zoom command dispatch, late old point rejection, account replacement, explicit location-action denial, failed-renderer Retry/old-callback rejection and compact320px2x EN/RTL. The renderer is a clearly labelled test-only surface; these passes do not prove real tiles, gestures, zoom, coordinate projection or OS permission behavior. Location is never requested merely by opening Map. [Final12 cases including real HTTP](evidence/phase-07/phase07-map-final-functional.log) · [Earlier215-case regression](evidence/phase-07/phase07-map-regression.log)

**Visual/motion/accessibility:** four source/render comparisons are retained. The unavailable-map comparison was visually inspected; Back/search, original controls, handle and footer geometry align with the source. A final correction uses the source43px control-to-footer gap and reserves the complete control stack at2x. Footer keeps its source34px bottom minimum or larger native inset and scrolls at large scale. Callout hides when the usable map is too short while converted address remains in the footer. Existing shared D-230 transitions/Reduced Motion remain; actual native map animation is not verified. Missing map/Pin/Me/callout in the ordinary unavailable state is a medium acceptance gap; low text raster residual remains unaccepted. Original Pin SVG retains its filter, but Flutter SVG logs an unsupported filter for the source shadow; that visual limitation remains open. No golden baseline or source asset was modified to hide a difference. [Map comparison](evidence/phase-07/runtime/phase07-address-map-unavailable-comparison.png) · [Comparison index](evidence/phase-07/phase07-address-comparisons.json)

**Checks:** complete root1,753 passed/10 explicitly skipped, DS625 and Viewer38 passed; all analyses clean. The final subsequent change only adjusts the source control gap and minimum usable map extent; final12 relevant functional/adaptive cases, root analyze, architecture and source format1,050 files/zero changes pass after it. Original artwork/token checks pass with136 exports and36 generated-agent files. Earlier test compilation/finder and adaptive-overflow failures were corrected; retained failed logs are not counted as acceptance. [Root](evidence/phase-07/phase07-map-root-tests.log) · [Final analysis](evidence/phase-07/phase07-map-final-analysis.log) · [DS analysis](evidence/phase-07/phase07-map-ds-analysis.log) · [DS tests](evidence/phase-07/phase07-map-ds-tests.log) · [Viewer analysis](evidence/phase-07/phase07-map-viewer-analysis.log) · [Viewer tests](evidence/phase-07/phase07-map-viewer-tests.log) · [Final architecture](evidence/phase-07/phase07-map-final-architecture.log) · [Final format](evidence/phase-07/phase07-map-final-format.log) · [Agent sync](evidence/phase-07/phase07-map-agent-sync.log)

**Integration/platform and remaining gate:** no real renderer is installed in ordinary composition; Map shows a truthful unavailable state and disables Confirm/search/zoom/location. List Add is capability-gated and remains inactive in that build; Account Menu and Shop activation remain deferred. Real rendering/projection, Details preview/Edit on map, native location acquisition/permission, Shop caller integration, separate Manual-through-Map Save, native/iOS execution and final visual acceptance remain open. No source map flow is certified by the test-only renderer. Overall Phase07 stays IN_PROGRESS.

The normal lib/main.dart development APK was rebuilt and installed without forcing foreground; host/device SHA-256 both equal a2bde2114d7e2db5ea3ab23aaf0bded35af414b21ee4e78ae41c3f7ae5541b55. No integration host remains. Coverage stays89 unique frames/78 flows and the navigation audit retains SHA-256310D51040588116715FD9B3D2E95F0F624BE9BA914FABFFC5EB6977BF0C5D262. PRD and frame/flow/component/route ledgers are updated. Figma remained strictly read-only; no commit or push occurred. [Final build](evidence/phase-07/phase07-map-final-product-build.log) · [Installed verification](evidence/phase-07/phase07-map-product-verified.json)

## Foreground location adapters and real Android acquisition — D-278/D-279/PE-016

The shared location port is now installed from the app root and scoped to the current account/session. It uses a cancellable request ID, coalesces duplicate calls and rejects late/malformed replies. Map Back/disposal or opening Manual/Details cancels an outstanding request. Android LocationManager and iOS Core Location remain behind app/platform/native handlers; neither requests background/Always access or uses a geocoder, provider key, last-known fallback or location cache. Acquisition starts only from the explicit location action, times out20 seconds after permission and accepts a valid OS point at most30 seconds old. Native background/destruction removes listeners, and permission/service state is checked before accepting a queued point. [Contract and primary API references](settings-phase-07-location-contract.md)

**Functional:**20 focused cases pass the7 channel-adapter cases plus13 actual-router cases. They cover no call at construction, duplicate coalescing, denied/disabled/unavailable/cancelled mapping and explicit Retry, request-bound cancellation, stale scope, invalid coordinates, pending location cancelled by Back and Manual navigation, and the new complete Manual Save through Map to its original caller. Manual returns the server ID/normalized postal code without inventing coordinates. [Focused20](evidence/phase-07/phase07-location-functional.log)

**Native Android:** the device test passes+1 through the real AppButton, MethodChannel and Android LocationManager on emulator-5554. This uses D-279's pre-granted coarse/fine test fixture and a public emulator GPS fix. It is not a mock channel or a provider/geocoder test. The app removes the native listener after the returned point; the test stores no coordinate. The runner snapshots grants, refuses explicit/fixed denials, uses only Android test APIs and restores grants plus the ordinary APK. Both grants were false before and after. No Windows permission UI, AppOps/root or system security bypass was used. The earlier blanket assumption that Windows Computer Use guidance prevented every Android acquisition test was corrected; actual prompt interaction is still not certified. [Native pass](evidence/phase-07/phase07-location-native.log) · [Authoritative verdict/restoration](evidence/phase-07/phase07-location-native-verdict.json) · [Runner](../../../tool/settings/run_phase07_location_emulator_test.ps1)

The first device host lacked UiIdentityScope and failed before its location callback; its log is retained separately. The fixture also initially assumed the test package remained installed and permission metadata was immediately readable. Recovery restored the ordinary APK; the runner now reconciles package state and restores the product before permission grants. The successful verdict supersedes those attempts, not the remaining prompt/iOS acceptance. [Before host identity fix](evidence/phase-07/phase07-location-native-before-identity.log)

**Checks:** complete root1,763 passed/10 skipped. Root analyze, architecture, generated-agent consistency and source format pass; final native-only lifecycle guards also compile in the ordinary Android build and are present in the successful device acquisition. The unchanged DS/Viewer retain their latest625/38 full passes from the Map checkpoint; no package widget/token/asset changed in this increment. No golden or visual acceptance is inferred. [Root](evidence/phase-07/phase07-location-root-tests.log) · [Analysis](evidence/phase-07/phase07-location-final-analysis.log) · [Architecture](evidence/phase-07/phase07-location-architecture.log) · [Format](evidence/phase-07/phase07-location-format.log) · [Agent sync](evidence/phase-07/phase07-location-agent-sync.log) · [Ordinary build](evidence/phase-07/phase07-location-final-product-build.log)

**Visual/platform and remaining:** this increment changes behavior/capability, not the source page appearance. The original map comparisons remain pending, including the SVG Pin shadow filter. Pre-authorized Android acquisition is proven; actual permission-prompt acceptance/denial/revocation, coarse-only/services-off paths and iOS compilation/device execution are not. The Swift handler, purpose string and Runner source membership are present, but Windows cannot compile iOS. The real map renderer/Me projection, Details preview/Edit on map, public Menu/Add and Shop integration still prevent phase PASS. No new phase is started and Phase07 remains IN_PROGRESS alongside Phase06 under D-268.

The restored ordinary lib/main.dart APK host/device SHA-256 both equal c8583588d9f2042027ff7f9defd950cdbd85379f9060827e935cacf0de8f080d. No integration host or temporary permission grant remains; no foreground activity was forced after restoration. PRD/coverage ledgers record scoped progress without accepting a source map flow. Coverage remains89 frames/78 flows and the navigation audit is unchanged. Figma remained read-only; no commit/push occurred.

## Shop direct Map entry and confirmed delivery address — D-280 (historical entry policy corrected by D-281)

The following checkpoint is retained as history. D-281 below supersedes only its automatic Map entry/bypass; the saved-ID server and isolation guarantees remain.

The app-root bridge now connects Shop to the existing Map family without a Shop-to-Profile feature import. Shop receives only ShopDeliveryAddressReference; the root converts a confirmed AccountAddress to its saved ID. Verified Continue opens Map directly when the renderer/lookup capability is configured. Cancel preserves the verified caller; a fresh redemption for an already verified account also enters Map directly and returns to its parent on Cancel. Details/Manual Save returns through Map; Shop submits only addressId and its redemption reference. It accepts only a matching Review response/reference/addressId. The ordinary app remains capability-gated because a real renderer is absent. Existing Shop and Light paths are preserved. [Contract](settings-phase-07-shop-address-contract.md)

The development hosts now inject a trusted account-bound saved-address resolver after token authentication. The client cannot send that resolver or override address content alongside the ID. Server rejects foreign account address IDs, foreign redemption references, unverified/confirmed flows and mixed/tampered fields. It retains plaque/unit/postal, takes the recipient phone from the saved record or already submitted identity, and formats the development delivery address. Missing geography stays absent instead of silently becoming Tehran; the empty city/province row is omitted. Choosing/saving the address neither confirms redemption nor deducts points. No real provider/geocoder or production address API was introduced.

Four final focused cases pass: real HTTP authorization/ownership/readback and three actual-router scenarios. They cover direct Map entry/Cancel, Details Save to Shop Review, a server-committed lost response followed by unchanged-ID Retry, already-verified fresh redemption and account replacement discarding the old outcome. A return refresh initially hid the unresolved error by reading the committed server state; refresh is now suspended during this delivery operation and while Retry is pending. Account scope replacement immediately clears the old delivery context. The test renderer is explicitly test-only and does not certify tiles, gestures, native map or provider integration. [Final4](evidence/phase-07/phase07-shop-address-final-functional.log) · [Retry diagnostic before correction](evidence/phase-07/phase07-shop-address-retry-diagnostic.log)

The new [Review capture](evidence/phase-07/runtime/phase07-shop-address-review.png) was visually inspected. Existing source Review typography/cards/CTA remain; the confirmed address wraps completely with plaque/unit/postal/phone. It uses source19177:22845's existing Shop composition and dynamic backend values; it is not approval of map appearance, the old/new-file visual integration or the low text raster residual. No new visual component, token, SVG, Light design or golden baseline was added. No Figma mutation occurred.

Complete root1,767 passed/10 skipped; root analyze and architecture pass. The final subsequent scope-listener/private-context cleanup has4 passing focused cases and clean analysis. Source format checks1,058 files with zero changes and36 generated-agent files remain current. DS/Viewer runtime and assets were unchanged; their latest625/38 passes remain scoped regression evidence, not newly claimed runs. [Root](evidence/phase-07/phase07-shop-address-root-tests.log) · [Final analysis](evidence/phase-07/phase07-shop-address-final-analysis.log) · [Architecture](evidence/phase-07/phase07-shop-address-architecture.log) · [Format](evidence/phase-07/phase07-shop-address-format.log) · [Agent sync](evidence/phase-07/phase07-shop-address-agent-sync.log)

The final ordinary lib/main.dart fake-backend APK was built and installed; host/device SHA-256 both equal ff16078d4ecb0ea8421d9f6e67292611dcbbb400bcb3620347b23196b715cb78. No integration host remains and foreground was not forced. Coverage stays89 frames/78 flows; audit SHA-256 remains310D51040588116715FD9B3D2E95F0F624BE9BA914FABFFC5EB6977BF0C5D262. OPEN-04 now has a concrete saved-ID/caller contract, but real renderer/provider configuration, Details preview/Edit on map, public Menu/Add activation, native Shop-map/permission execution, iOS and final visual acceptance remain open. Phase07 remains IN_PROGRESS; no phase gate was bypassed, commit or push made. [Build](evidence/phase-07/phase07-shop-address-product-build.log) · [Installed verification](evidence/phase-07/phase07-shop-address-product-verified.json)

## Actual Shop Delivery host and explicit selection — D-281

Live read-only EN/Dark218188 and the navigation audit clarified that flow238234 belongs specifically to Add new address218208. D-280's automatic Map entry skipped the actual Delivery host. D-281 supersedes that entry/bypass policy; the previously verified saved-ID server contract remains. The actual source Delivery page now appears for the server-selected address step, including already-verified starts. It shows the authenticated identity, server-ordered saved addresses/default flag, original recipient icons, Step Wizard, Add and pinned Continue. Selecting an existing address works even without a map renderer. [Source/context](evidence/phase-07/source/218188-context.txt) · [Source image](evidence/phase-07/source/218188.png) · [Geometry](evidence/phase-07/source/delivery-row-geometry.json) · [Current integration contract](settings-phase-07-shop-address-contract.md)

Only Add invokes the capability-gated Map bridge. Cancel preserves Delivery and its draft; a new confirmed Details/Manual Save refreshes the account book and selects that address on Delivery. It does not save Shop delivery or advance to Review until explicit Continue. Continue sends only addressId; the authenticated development server resolves ownership and returns the matching redemption/reference/Review/addressId. Lost-response Retry repeats the same ID. Account replacement immediately discards old private state and late Map outcomes. No purchase confirmation or points deduction is performed by selection.

Layer2 AddressSavedCard and SettingsChoiceMark were promoted to shared widgets with Profile compatibility exports because both features now consume them. The saved-card usage keeps Edit; selected/unselected source variants add the whole-row radio action. ShopDeliveryRecipient remains Shop-owned; ShopDeliveryPage and ShopPhysicalScreen compose and orchestrate it. Source-inclusive1.5px stroke padding,75/72px recipient rows,113/110px sample address cards, exact140 retained original SVG instances, source10/12 badges and12/14 detail styles are now explicit. The Step Wizard preserves its402x17 root in the16px source-layout slot, and Add uses Surface Container/High. A nullable typography lookup initially used an incorrect12px fallback; it is replaced by the generated source Status-Medium token and existing full-name Variant/Body-Small style. [Instance contract](../../design-system/contracts/settings_delivery_instances.md)

**Functional:**71 focused actual-router/real-HTTP cases pass, including four corrected Delivery scenarios and eight320/402 EN/RTL1x/2x cases. These verify saved selection without a renderer, source entry/Back, Add Cancel/Save return, explicit Continue, committed-response loss/Retry, stale account rejection and existing address/privacy/security/legal routes. The new layout fixtures initially reused one already-verified development account and failed at the second photo upload; each case now has a distinct authenticated test account. The old nullable text lookup was also caught and corrected before the final run. Neither failure was treated as PASS. [Final regression](evidence/phase-07/phase07-delivery-regression.log)

**Visual:**the actual218188 source/runtime comparison was reviewed at402x874, including all source content. Card/group/footer positions, original glyph slots, active step length and source colors align after correction. Runtime name/masked phone remain backend values; native status/home chrome is intentionally excluded from app pixel comparison. Text raster still looks slightly heavier (low, unaccepted), so no broad tolerance, golden or final visual approval is claimed. Someone else is visibly retained but disabled because its form and backend recipient contract are unprovided (medium capability gap); it is not an invented identity form. Map Add is disabled in the ordinary build because no real renderer exists. [Comparison index](evidence/phase-07/phase07-delivery-comparisons.json) · [Figma left / Flutter right](evidence/phase-07/runtime/phase07-shop-delivery-comparison.png)

**Checks:**complete root1,776 passed/10 skipped; Design System625 passed; Viewer38 passed. Analyze reports no issues independently in all three packages. Architecture,36 generated-agent consistency checks,140 original artwork hashes and generated source typography match; formatting checks1,062 files with zero changes. No product golden baseline was created or updated. [Root](evidence/phase-07/phase07-delivery-root-tests.log) · [DS](evidence/phase-07/phase07-delivery-ds-tests.log) · [Viewer](evidence/phase-07/phase07-delivery-viewer-tests.log) · [Root analyze](evidence/phase-07/phase07-delivery-analysis.log) · [DS analyze](evidence/phase-07/phase07-delivery-ds-analysis.log) · [Viewer analyze](evidence/phase-07/phase07-delivery-viewer-analysis.log) · [Architecture](evidence/phase-07/phase07-delivery-architecture.log) · [Format](evidence/phase-07/phase07-delivery-format.log) · [Agent sync](evidence/phase-07/phase07-delivery-agent-sync.log)

The ordinary lib/main.dart fake-backend APK builds and is installed on emulator-5554. Host/device SHA-256 both equal ef61ac2e39b181f1d9d3785dc93bb170c645ff1b1f74fd83dca913d3a29501fb. No integration host remains and no foreground start was forced. [Build](evidence/phase-07/phase07-delivery-product-build.log) · [Installed verification](evidence/phase-07/phase07-delivery-product-verified.json)

**Remaining / gate:**real provider rendering/configuration and Add/public Menu activation, Details preview/Edit on map, Other recipient contract, actual native Shop-map/permission scenarios, iOS and final raster acceptance remain open. The backend configuration question is pending; no service key, client geocoder or backend postal implementation is added. Neshan remains preferred and postal conversion/failover stay backend-owned under D-271. New Light stays deferred. Phase07 remains IN_PROGRESS alongside Phase06 under D-268; Phase08 is not started. PRD/component/route/flow ledgers reflect the corrected host without inflating the89-frame/78-flow inventory. The navigation audit remains unchanged at SHA-256310D51040588116715FD9B3D2E95F0F624BE9BA914FABFFC5EB6977BF0C5D262. No Figma write, commit or push occurred.

## Details preview and Edit on map — D-282

The source Details227356 preview227366 now composes an independent, noninteractive renderer at the validated draft coordinate, its exact original Home marker and source Edit on map action. Readiness is explicit; failure/Retry retires the previous renderer, late callbacks cannot revive it, and manually changing the address removes its stale point/marker. Preview construction requests no location permission, lookup or Save. The ordinary app still has no provider renderer, so it continues to show the truthful unavailable state. This is a completed frontend rendering/interaction contract, not a claim that a basemap is already configured. Figma access stayed read-only. [Live context](evidence/phase-07/source/227356-preview-context.txt) · [Source facts](evidence/phase-07/source/preview-read-only-facts.json) · [Exact exports](evidence/phase-07/source/preview-original-exports.json) · [Instance contract](../../design-system/contracts/settings_address_preview_instances.md)

Edit opens shared Map with its account-scoped editSelection ID. Cancel preserves all existing draft fields. Confirm requires matching authenticated readback and returns AddressMapEditedSelection without writing an address; the Details caller replaces the point/address and dependent suggestions, clearing old plaque/unit/postal when the new selection lacks them. Category stays the user's choice; default comes from the server. Explicit Details Save is still required. A second Edit starts at the newly confirmed ID. Manual remains available: Cancel returns to Map; explicit Manual Save returns AddressMapManualSave and forwards that one confirmed address to the original caller without a second Save. Existing ordinary Map-to-Details/Shop caller behavior remains.

A previously validated same-scope Details draft now survives background account reads rather than recreating its controllers. Newly replaced scopes are never initialized from retained AsyncValue. Both full Map and preview use manual scope/status subscriptions: Riverpod may pause hidden-route watch subscriptions, but native rendering resources must retire immediately even while offstage. The new pending-confirmation test initially caught the hidden preview remaining alive; that lifecycle gap was corrected and the final tests prove both hidden Map and preview disposal. Late readiness/readback cannot revive the old point or close the replacement account's route. Each factory call owns a fresh renderer; legacy fixtures were updated to follow that contract.

**Functional:**the85-case focused run covers actual routes, HTTP selection/ownership and native-location channel contracts, including seven new preview/Edit/lifecycle cases. The final243-case compatibility regression also passes the standalone Account destination layouts, Game Review suite and all router cases. It covers readiness/failed Retry, exact140px preview and7px exported marker/98px Edit positions, independent renderers, draft-preserving Cancel/refresh, new-point draft replacement, repeated Edit, explicit Save, Manual Save forwarding, late readback/account replacement and hidden-route retirement. EN/RTL320px2x keyboard cases now include a ready preview. The changed-point test uses an explicitly labelled transport-only normalized readback fixture; it does not claim that the development geocoder can resolve an arbitrary new coordinate or that its new fixture ID has been persisted. Actual confirmed Save and Manual Save use the existing account-owned development server. [Focused85](evidence/phase-07/phase07-preview-regression.log) · [Final243](evidence/phase-07/phase07-preview-final-regression.log)

**Visual:**the source/runtime comparison checks app-owned geometry, marker and Edit icon/label, source clipping/insets and form/footer layout. The test renderer deliberately draws no tiles: the empty map area is a medium unresolved provider-rendering gap, not a replacement source image. The exact source SVG marker's unsupported filter shadow and the heavier-looking text raster remain low/unaccepted; no source bytes were stripped or redrawn. Native status/home/keyboard chrome is excluded from the fixture comparison. No final visual acceptance or product golden baseline is claimed. Two exact SVGs bring the retained original artwork total to142. [Comparison index](evidence/phase-07/phase07-preview-comparisons.json) · [Figma left / diagnostic Flutter right](evidence/phase-07/runtime/phase07-address-details-preview-chrome-comparison.png)

**Checks:**final complete root1,783 passed/10 skipped; DS625 passed; Viewer38 passed. All three analyses report no issues; architecture,36 generated-agent consistency checks,142 exact artwork hashes/generated typography and source formatting1,064 files/zero changes pass. The first broader root attempt caught unconditional GoRouterState access in standalone destination fixtures; route parameters now use route-local state when a router is present and the fixture-compatible absent-router case otherwise. That failed/incomplete run is retained and superseded by the final full pass, not relabelled successful. [Failed attempt retained](evidence/phase-07/phase07-preview-root-before-route-fixture-fix.log) · [Final root](evidence/phase-07/phase07-preview-root-tests.log) · [DS](evidence/phase-07/phase07-preview-ds-tests.log) · [Viewer](evidence/phase-07/phase07-preview-viewer-tests.log) · [Root analyze](evidence/phase-07/phase07-preview-analysis.log) · [DS analyze](evidence/phase-07/phase07-preview-ds-analysis.log) · [Viewer analyze](evidence/phase-07/phase07-preview-viewer-analysis.log) · [Architecture](evidence/phase-07/phase07-preview-architecture.log) · [Format](evidence/phase-07/phase07-preview-format.log) · [Agent sync](evidence/phase-07/phase07-preview-agent-sync.log)

The final ordinary lib/main.dart fake-backend APK builds and is installed. Host/device SHA-256 both equal9806cdf68c115b942cc9dbdc8329a081dc8d2165f53d332c1be5fd09a1ccf193. No integration host remains and foreground was not forced. This compile/install is not actual native provider-map acceptance. [Build](evidence/phase-07/phase07-preview-product-build.log) · [Installed verification](evidence/phase-07/phase07-preview-product-verified.json)

**Remaining / gate:**real Neshan-first rendering configuration/adapter, gestures/projection/Me marker, actual native preview/Shop map/permission execution, Other recipient contract, iOS and final raster/filter acceptance remain open. Postal lookup, credentials and provider fallback stay backend-owned; no service key/geocoder/source map base was added. Public map-dependent Menu/Add activation and new Light remain deferred as documented. Phase07 stays IN_PROGRESS alongside Phase06 under D-268; Phase08 is not started. PRD/route/component/frame/flow ledgers now record D-282 without claiming an end-to-end source flow PASS or changing89 frames/78 flows. Navigation audit SHA-256 remains310D51040588116715FD9B3D2E95F0F624BE9BA914FABFFC5EB6977BF0C5D262. No Figma write, commit or push occurred.

## Filtered marker source fidelity — D-283

The two original map markers227341/227368 contain a Figma Disc shadow that flutter_svg omitted because it ignores their SVG filter. Read-only source inspection reconfirmed the exact effect/render bounds, and exact same-node PNG exports were retained at1x/3x. D-283 narrowly permits those two markers to display these original render exports through AccountSourceArtwork/AppIcon. Canonical SVG bytes, source IDs, original paint, logical64x67 bounds and decorative semantics remain unchanged. The other140 scoped artwork instances retain SVG rendering. No source map-base raster, manual repaint, tint, provider key, native branch or Figma mutation was introduced. [Source facts](evidence/phase-07/source/marker-render-facts.json) · [Original render exports](evidence/phase-07/source/marker-png-exports.json) · [Contract](../../design-system/contracts/settings_filtered_marker_rendering.md)

The source manifest binds each raster to its exact SVG source-node/hash. Import only decodes original bytes; generation verifies PNG signature, alpha, SHA-256,64x67/192x201 dimensions and both density variants. All142 canonical original SVGs still hash-match. Four source render PNGs are packaged as base/3.0x variants. The actual ordinary APK additionally verifies all six relevant assets—two retained SVGs and four PNGs—against original hashes. [Rendering manifest](../../../design/figma/2026-12-02_settings-marker-raster/rendering.json) · [Actual APK asset integrity](evidence/phase-07/phase07-marker-apk-assets.json)

**Pixel/functional:**four tests compare every premultiplied RGBA byte painted by the real AccountSourceArtwork path with the decoded original source PNG at device densities1/3. All pixels match exactly and the outside-Disc shadow alpha is nonzero; correct asset density, logical bounds and excluded decorative semantics are also checked. The complete142-artwork paint test still verifies nonempty pixels and packaged canonical SVGs. Image precaching is explicitly awaited before capture, including the Details preview fixture. The initial broad run exposed that fixture's previous SVG-only timing assumption for the new asynchronous PNG decoder; its wait was corrected rather than weakening the pixel assertion. [Four exact pixel cases](evidence/phase-07/phase07-marker-pixels.log) · [Final source-artwork/pixel5](evidence/phase-07/phase07-marker-final-pixels.log) · [Router/pixel79](evidence/phase-07/phase07-marker-regression.log)

**Visual scope:**the missing source marker shadow is resolved in implementation and verified locally at1x/3x. This does not accept the real basemap, native GPU rendering at every device density, Me projection, gestures or the previously unaccepted whole-frame font raster. The updated Details chrome comparison still deliberately uses the empty renderer fixture; its map-area gap remains visible and medium. The pre-fix chrome comparison is retained separately. These are diagnostic comparisons, not product golden baselines. [Updated comparison](evidence/phase-07/runtime/phase07-address-details-preview-chrome-comparison.png) · [Before source-render fix](evidence/phase-07/runtime/phase07-address-details-preview-before-marker-rendering.png)

**Checks:**final complete root1,787 passed/10 skipped with test concurrency4; DS625 passed; Viewer38 passed. All three analyses are clean. Architecture,142 canonical SVG/source-raster generation checks,36 generated-agent consistency checks and formatting1,065 files/zero changes pass. The SVG-only display exception is explicitly recorded in canonical AGENTS/icons-fonts guidance and its three generated rule copies; no generated file was hand-edited. No golden baseline was updated. The retained first root attempt failed the image-await fixture; a subsequent default-concurrency attempt left the existing Shop capture incomplete without an assertion/diagnostic. That same capture passes alone, and the final full suite passes with concurrency4. The incomplete run is not counted as success and no product causation is inferred. [Final root](evidence/phase-07/phase07-marker-root-tests.log) · [Before image wait](evidence/phase-07/phase07-marker-root-before-image-await.log) · [Incomplete capture run](evidence/phase-07/phase07-marker-root-before-capture-rerun.log) · [Standalone capture](evidence/phase-07/phase07-marker-shop-capture-check.log) · [DS](evidence/phase-07/phase07-marker-ds-tests.log) · [Viewer](evidence/phase-07/phase07-marker-viewer-tests.log) · [Root analyze](evidence/phase-07/phase07-marker-analysis.log) · [DS analyze](evidence/phase-07/phase07-marker-ds-analysis.log) · [Viewer analyze](evidence/phase-07/phase07-marker-viewer-analysis.log) · [Architecture](evidence/phase-07/phase07-marker-architecture.log) · [Format](evidence/phase-07/phase07-marker-format.log) · [Agent consistency](evidence/phase-07/phase07-marker-agent-check.log)

The ordinary lib/main.dart fake-backend APK builds and is installed on emulator-5554. Host/device SHA-256 both equal9d19df6f7be7cba40f875c1b40e140e88713fd8e83d42cedc4ee5bb87ee440b4. No integration host remains and no foreground activity was forced. [Build](evidence/phase-07/phase07-marker-product-build.log) · [Installed verification](evidence/phase-07/phase07-marker-product-verified.json)

Phase07 remains IN_PROGRESS alongside Phase06 under D-268. Real provider configuration/rendering and public activation, native Shop/map/permission paths, Other recipient contract, iOS and whole-frame visual acceptance remain open. New Light stays deferred; postal lookup/credentials/failover remain backend work. No new phase, commit or push occurred. PRD/ledgers record the scoped fix without changing89 frames/78 flows or the immutable navigation audit SHA-256310D51040588116715FD9B3D2E95F0F624BE9BA914FABFFC5EB6977BF0C5D262.

## Pending permission lifecycle cancellation and source recheck — D-285

**Outcome/severity:** the medium lifecycle gap is repaired in Android and iOS source: backgrounding cancels any pending one-shot location request, including its permission/service-state wait before a listener exists. The previous guards retired only active acquisition. Request-ID/delegate ownership still rejects late callbacks; no new permission policy, background entitlement, cache or provider request is introduced. [Location contract](settings-phase-07-location-contract.md)

**Actual Android evidence:** one owned-emulator scenario passes through the real AppButton, MethodChannel and native handler. The driver observes GrantPermissionsActivity, navigates Home and resumes only its own test Activity. The future completes as cancelled. It never answers Allow/Deny, grants/revokes permission, changes settings/AppOps/flags or supplies a coordinate. Both coarse/fine grants remain false with identical flags. The ordinary lib/main.dart APK is restored; host/device SHA-256 both equal79f48ce6db33b76e78c212ebd9e5e54e800b42ef9be061453f085a9335059e88. No integration host remains. Cleanup briefly resets only this app's task and leaves it stopped. [Native pass](evidence/phase-07/phase07-permission-pending-native.log) · [Observed prompt/Home/resume](evidence/phase-07/phase07-permission-pending-driver.json) · [Authoritative verdict and restoration](evidence/phase-07/phase07-permission-pending-verdict.json) · [Before snapshot](evidence/phase-07/phase07-permission-pending-permissions-before.json) · [Runner](../../../tool/settings/run_phase07_pending_permission_test.ps1)

**Harness limits/corrections:** earlier attempts had an incomplete focus query, awaited frames while Android suspended VSync, or encountered an orphan prompt Activity. They establish no before/after regression verdict and are not counted as passes. The first successful native assertion run then failed its post-install permission snapshot; its retained [log](evidence/phase-07/phase07-permission-pending-before-restoration-retry.log) does not certify restoration. The runner now tolerates bounded PackageManager metadata propagation, normalizes whitespace in observed flags, and persists its before snapshot. The final full rerun passes both the native assertion and restoration checks. No permission choice was overridden to repair the harness.

**Checks:** complete root1,796 passed/10 explicitly skipped; focused router/channel82 passed. Root analyze, architecture, generated-agent consistency and source format1,070 files/zero changes pass. The unchanged DS/Viewer retain their most recent D-284625/38 full passes and clean analyses, rather than being reported as newly executed here. No golden baseline was changed. [Root](evidence/phase-07/phase07-pending-location-root-tests.log) · [Focused82](evidence/phase-07/phase07-pending-location-regression.log) · [Analyze](evidence/phase-07/phase07-pending-permission-analysis.log) · [Architecture](evidence/phase-07/phase07-pending-location-architecture.log) · [Format](evidence/phase-07/phase07-pending-location-format.log) · [Agent consistency](evidence/phase-07/phase07-pending-location-agent-check.log)

**Figma reconnect:** reauthenticated get_design_context and metadata reads succeeded for Details227356 and both step wizard instances227361/227393. The source uses the same two-step/current2 Done+Active variant,24px inline inset,6px gap and12px bottom inset. The existing complete original SVG matches that shared structure; no product visual change is needed by this recheck. Figma was strictly read-only. This confirms source structure, not whole-frame raster or native map acceptance. [Bounded source facts](evidence/phase-07/source/address-steps-reauthenticated.json)

**Remaining:** permission acceptance/denial/revocation, approximate-only/services-off native paths and iOS build/device execution remain unverified. iOS has the same source repair but was not compiled on Windows. Real map renderer/projection/preview and its backend configuration, public Menu/Add activation, Other recipient and final source/native visual acceptance remain open. Phase07 stays IN_PROGRESS alongside Phase06; no Phase08, Figma write, commit or push occurred. PRD/component/route/frame ledgers record only scoped progress; inventory stays89 frames/78 flows and the immutable navigation audit is unchanged.

## Actual raster renderer, animated ownership and Android/HTTP evidence — D-286

**Outcome:** the app now has an actual shared Flutter raster adapter behind AddressMapRenderer, using flutter_map8.4.0/latlong2 0.9.1. RasterMapSource is a pure backend capability: validated Neshan/Google selection, zoom limits and tile bytes. Each renderer owns its source session. No public/default tile URL, SDK/service key, arbitrary script, provider proxy, postal geocoder or product sample basemap was added. The root source factory remains null until backend integration supplies the supported contract, so ordinary public Add/Menu and map-dependent Shop Add remain inactive. [Renderer contract](../../design-system/contracts/settings_address_raster_renderer.md)

**Behavior:** actual projection, drag/pinch, bounded zoom and camera moves operate on decoded raster data. Readiness requires every currently visible tile to decode at the declared size; one successful response or one loaded tile is insufficient. Gesture movement immediately clears the old selection/Confirm, waits for150ms camera inactivity and covered current tiles, then resolves the new point. Programmatic moves reuse560ms Account motion and are immediate in Reduced Motion. Request deadlines, renderer-specific image cache identity, pruning and disposal reject retired data. Confirm ignores gestures while readback/navigation is pending. Preview owns an independent noninteractive source.

**Animated lifecycle repair:** Android exposed that PageBodyMotion changes wrapper ancestry at push/pop boundaries. A renderer-owned surface GlobalKey preserves its controller across reparenting, and the form-owned preview GlobalKey preserves the preview owner while its inner scope/point key still replaces genuinely changed data. Intentional late decode cancellation finishes without publishing an unhandled image error after its final listener detaches. No shared transition timing or Design System implementation was changed. The actual-router test now uses motion enabled and verifies independent sources and cleanup. The Map Confirm label also now explicitly uses existing On Primary white, matching the live Figma source instead of the previous black ink.

**Verification:** final focused83 cases pass, including actual raster decode/viewport coverage, gesture ordering, RTL geography, animated move/Reduced Motion zoom, invalid data, late old-account results, real Map/Details routing and stale lookup rejection. Final full root1,804 passed/10 explicitly skipped; DS625 and Viewer38 pass independently. All three analyses are clean. Architecture,142 retained source artwork checks,36 generated-agent consistency checks and source format1,076 files/zero changes pass. No golden baseline changed. [Focused83](evidence/phase-07/phase07-raster-final-regression.log) · [Final root](evidence/phase-07/phase07-raster-final-root-tests.log) · [Root analyze](evidence/phase-07/phase07-raster-final-analysis.log) · [DS tests](evidence/phase-07/phase07-raster-ds-tests.log) · [DS analyze](evidence/phase-07/phase07-raster-ds-analysis.log) · [Viewer tests](evidence/phase-07/phase07-raster-viewer-tests.log) · [Viewer analyze](evidence/phase-07/phase07-raster-viewer-analysis.log) · [Architecture](evidence/phase-07/phase07-raster-architecture.log) · [Format](evidence/phase-07/phase07-raster-format.log) · [Artwork](evidence/phase-07/phase07-raster-artwork-check.log) · [Agent consistency](evidence/phase-07/phase07-raster-agent-check.log)

**Actual Android:** one scenario passes native raster decoding, real gesture/longitude movement, old Confirm retirement, authenticated loopback HTTP selection/readback, animated Details entry, independent preview readiness and disposal of every owned source. No OS permission or provider service is requested. Its tiles are explicitly generated test-only geometry grids, not real Neshan/Google data. The ordinary lib/main.dart APK is restored and host/device SHA-256 both equal48db848ab236a0654151d646116efc0fdf56b2da5c9a80edc1b0939408dbf6f4. No integration host remains and no foreground launch follows restoration. [Native pass](evidence/phase-07/phase07-raster-native.log) · [Scoped verdict/restoration](evidence/phase-07/phase07-raster-native-verdict.json) · [Runner](../../../tool/settings/run_phase07_raster_checks.ps1)

Earlier retained native attempts do not count as acceptance: the first timed out during mock login before Map; setup alone now has a30-second fixture deadline, without relaxing product requests. The runner's initial use of a reserved PowerShell variable was corrected. A subsequent assertion read the previous button widget before repaint. The motion-enabled rerun then exposed the genuine surface/preview lifecycle defect described above; it was fixed and locally/native reverified. These logs remain available as [setup failure](evidence/phase-07/phase07-raster-native-before-setup-timeout.log), [before repaint wait](evidence/phase-07/phase07-raster-native-before-repaint-wait.log), [before lifecycle repair](evidence/phase-07/phase07-raster-native-before-transition-identity.log) and [local motion regression before preview identity](evidence/phase-07/phase07-raster-motion-regression.log). The final successful verdict supersedes them only within its stated scope.

**Visual/source scope:** live227330 was inspected strictly read-only. Original chrome/artwork remain; no Figma map streets were imported. The two retained snapshots were visually inspected after explicitly precaching marker PNGs. They show the actual renderer plus source chrome and independent preview; white CTA ink and retained original marker/shadow are visible. They are diagnostic images, not whole-frame Figma acceptance. The bounded map body still needs full-bleed layout under the header, source Pin ground/preview anchor alignment and projected Me. Provider style/data and the previously unaccepted low font raster difference also remain open. [Map diagnostic](evidence/phase-07/runtime/phase07-raster-map-diagnostic.png) · [Preview diagnostic](evidence/phase-07/runtime/phase07-raster-preview-diagnostic.png) · [Live source facts](evidence/phase-07/source/raster-source-recheck.json)

**Remaining/gate:** medium acceptance gaps keep Phase07 IN_PROGRESS: source full-bleed/Pin/Me composition, real backend tile delivery/binding and attribution, provider data/visual comparison, public activation, remaining permission/coarse/services-off and iOS execution. Other recipient remains deferred. The native grid pass proves the renderer/camera/lifecycle mechanism, not the complete source map flow, production tile authentication or provider integration. Phase06 remains concurrent; no Phase08 was started. PRD/frame/component/route/flow ledgers record scoped progress without promoting a gate or changing89 frames/78 flows. The navigation audit remains immutable; no Figma write, commit or push occurred.

## Full-bleed canvas and measured Pin/Me projection — D-287

Updated2026-12-03; source reads and first Android verification2026-12-02. **Outcome:** the renderer now extends beneath the status/search chrome and rounded footer. The chosen coordinate maps to the actual centre of Pin Ground, including the source shadow overhang, rather than the full-canvas centre. The callout floats above a fixed Pin box, so it cannot displace the chosen point when text/state changes. Details uses its independent source ground anchor71.5px in the140px preview. Geometry is converted into canvas-local coordinates, preserving alignment through page-motion scale/translation, resize and RTL. Source-derived Ground5px and Disc-centre offset2px are generated tokens; no feature raw style, public DS widget or override was introduced. [Projection contract](../../design-system/contracts/settings_address_map_projection.md) · [Bounded source facts](evidence/phase-07/source/map-projection-facts.json)

**Me/lifecycle/account isolation:** the original48px Me SVG was already present and is reused through AppIcon. It is absent until an explicit location result, follows geographic projection, clears on a new request/background/account replacement, and never requests continuous/background tracking. A location epoch rejects successful callbacks arriving after lifecycle cancellation. No coordinate is persisted. Retained loading/error AsyncValue content cannot initialize a new account's map; only its own mounted lastPoint survives same-account readback. A generic movable Pin does not imply a confirmed address; callout/Confirm still require a normalized current-account backend selection.

**Source fidelity:** read-only design-context/metadata confirmed Me227340 and the full canvas/Pin/preview geometry. The newly returned child SVG differs in serialization from the retained whole-instance SVG, but both paint identical nonempty RGBA pixels at1x/3x. The original canonical asset is unchanged; all142 original SVGs and the two D-283 marker raster exceptions remain. The extra child export is comparison evidence only. An initial redundant artwork import was removed, and the generator now rejects duplicate identities before output. No Figma write or source street/map raster was introduced.

**Functional checks:** final88 focused cases pass across renderer, actual routes and the two source-pixel comparisons. They verify source Pin/preview ground alignment, full874px canvas, geographic Me before/after camera movement, RTL, viewport resize, explicit-only location, background/account clearing, late success rejection, motion and prior route/error contracts. Final complete root1,809 passed/10 explicitly skipped. DS625 and Viewer38 pass independently; all three analyses are clean. Architecture,36 generated-agent consistency,142 canonical-artwork/source token checks and source format1,077 files/zero changes pass. No golden baseline was changed. [Focused88](evidence/phase-07/phase07-projection-final-regression.log) · [Root](evidence/phase-07/phase07-projection-root-tests.log) · [Root analyze](evidence/phase-07/phase07-projection-analysis.log) · [DS](evidence/phase-07/phase07-projection-ds-tests.log) · [DS analyze](evidence/phase-07/phase07-projection-ds-analysis.log) · [Viewer](evidence/phase-07/phase07-projection-viewer-tests.log) · [Viewer analyze](evidence/phase-07/phase07-projection-viewer-analysis.log) · [Architecture](evidence/phase-07/phase07-projection-architecture.log) · [Agent consistency](evidence/phase-07/phase07-projection-agent-check.log) · [Format](evidence/phase-07/phase07-projection-format.log)

**Android:** the actual scenario passes full-bleed placement, projected Pin and Me, explicit location action, drag retiring the old selection, authenticated loopback HTTP selection/readback, animated Details/preview and retirement of every source. Both tiles and location input are declared test fixtures; this is not a new OS fix, permission decision or Neshan/Google data certification. The normal lib/main.dart APK is restored with matching host/device SHA-256a8bb7b6ca1e8b0cf94e7dc36377fa5d1700cba511e3540822253a8f3e9016ed9; no integration host/forced foreground remains. [Native pass](evidence/phase-07/phase07-projection-native.log) · [Scoped verdict/restoration](evidence/phase-07/phase07-projection-native-verdict.json)

**Corrected verification/evidence:** the late-result test initially used a fixture whose Cancel already completed its Future, so delivering a later success incorrectly double-completed the fixture. A separate non-abortable-callback fixture now proves the actual late-reply guard. The retained [earlier full run](evidence/phase-07/phase07-projection-root-before-late-fixture.log) is not PASS; the final1,809 run supersedes it. Lifecycle tests traverse the valid inactive/hidden/paused/hidden/inactive/resumed sequence. The SVG comparison host uses the required Dark theme. Diagnostic captures explicitly enable shadow painting and restore the test flag in finally before framework invariant checks; the final [capture case](evidence/phase-07/phase07-projection-diagnostic-capture.log) passes after the complete root run. These are test/evidence corrections; no product deadline, golden tolerance or acceptance requirement was weakened.

The [Map diagnostic](evidence/phase-07/runtime/phase07-projection-map-diagnostic.png) and [preview diagnostic](evidence/phase-07/runtime/phase07-projection-preview-diagnostic.png) were visually inspected with source shadows enabled. They now show the canvas under header/footer and the source markers/callout without geometry shifts. The explicit grid and dynamic mock copy are not the source basemap/sample payload; these snapshots do not establish whole-frame Figma acceptance. The low font raster residual remains unaccepted. Me's source appearance and its actual projection are covered separately by the pixel and renderer/native assertions.

**Remaining/gate:** Phase07 remains IN_PROGRESS alongside Phase06. Provider tile delivery/binding/style and attribution, public Menu/Add and real provider Shop-map activation, remaining permission/coarse/services-off and iOS execution, Other recipient and final whole-frame/native visual acceptance remain open. The earlier D-286 client canvas/Pin/Me geometry gaps are resolved; provider data and OS/iOS evidence are not inferred from these passes. PRD/frame/flow/component/route ledgers are updated with89 frames/78 flows and the immutable navigation audit preserved. New Light remains deferred. No Phase08, commit or push occurred.

## Authenticated backend raster binding — D-288,2026-12-03

**Outcome:** the actual client renderer now has a temporary authenticated BFF
binding through the existing central HTTP/cookie transport and ordinary
`homeBindings`. A strict supported account-menu capability supplies an immutable
rendering ID, validated raster configuration and supported text attribution.
Every tile is separately authorized; public/foreign IDs and client capability
injection fail. Trusted development fixtures start unavailable and are installed
only by explicit test hosts. The ordinary product still has no real provider
configuration, public tile endpoint, service key, built-in basemap or geocoder.
The actual provider/production wire remains backend-owned under D-271. See the
[binding contract](../../design-system/contracts/settings_address_backend_raster.md).

Menu Addresses and Add now follow the real renderer/lookup capability rather
than a permanent disabled callback. A configured test host opens the actual
Addresses/Map family; an unconfigured backend keeps it inactive. The existing
Shop bridge uses that same availability. Same-account loading/error refresh
retains confirmed presentation configuration; identical readback retains source
identity. Rotation cancels old sessions while preserving the desired geographic
point, the Details form draft and outstanding typed Save/Cancel continuation.
An expired/rejected rendition requests fresh account data and removes an
unavailable binding; it never switches to public tiles. Account replacement
still retires every old source and draft. Pure backend source/capability contracts
live in shared/backend; the old shared/maps import remains a compatibility
export. The existing architecture checker was retained without exceptions.

**Provisional appearance:** read-only227330 has no provider attribution design.
R-124 records the missing placement, branding/link and full preview specification.
The supported text-only caption composes existing layer2 tokens, declares a
provisional identity with no fabricated Figma node, and allows full-copy scroll
at2x. The140px preview/source Pin remain unchanged. These captions do not claim
provider licensing compliance or final source approval. No public DS widget,
artwork, visual token, product translation or golden baseline was added.

**Verification:** six logic/real-HTTP cases cover strict capability/receipt/PNG
validation, bounds, duplicate request coalescing, abort/late bytes, rejection
refresh, scope isolation, two authenticated accounts, public/foreign rejection,
rotation and client-injection rejection. Four real-root route/HTTP cases cover
public unavailable/ready activation, unchanged source readback, rotated draft
Save/typed return, Cancel/re-resolve and expiration, plus full-copy2x caption
scroll. The final97-case focused compatibility run passes. The complete root run
passes1,820 tests with10 existing skips; DS625 and Viewer38 pass independently.
All three analyses are clean. Architecture,36 generated-agent consistency,
1,086-file formatting and source artwork/profile-token generation checks pass.
The final import-only contract relocation is covered by analysis, architecture
and the final focused run; it does not alter runtime behavior.

[Functional6](evidence/phase-07/phase07-backend-raster-functional.log) ·
[Routes4](evidence/phase-07/phase07-backend-raster-routes.log) ·
[Focused97](evidence/phase-07/phase07-backend-raster-final-regression.log) ·
[Root1820](evidence/phase-07/phase07-backend-raster-final-root-tests.log) ·
[DS625](evidence/phase-07/phase07-backend-raster-ds-tests.log) ·
[Viewer38](evidence/phase-07/phase07-backend-raster-viewer-tests.log) ·
[Architecture](evidence/phase-07/phase07-backend-raster-architecture.log) ·
[Analysis](evidence/phase-07/phase07-backend-raster-final-analysis.log) ·
[Format](evidence/phase-07/phase07-backend-raster-format.log) ·
[Agent sync](evidence/phase-07/phase07-backend-raster-agent-sync.log)

The [1x Map](evidence/phase-07/runtime/phase07-backend-map-diagnostic.png) and
[2x caption](evidence/phase-07/runtime/phase07-backend-attribution-2x-diagnostic.png)
were inspected. They show actual authenticated tile delivery with an explicitly
generated geometry grid, original source chrome/Pin and the provisional caption.
The2x caption retains all backend copy in its own bounded scroll. The DEBUG banner
and binding-disabled shadows are disclosed in capture metadata; neither image is
a whole-frame source comparison. The prior unaccepted heavier text raster and
real provider/style/attribution visual gates remain open.

**Failures repaired:** the first native run exposed a real pending-image
completion after its final listener was removed. Each completion now holds a
bounded stream handle until its image/error callback finishes, and pruned keys
are explicitly retired. A dedicated regression removes the final listener and
evicts a pending decode before completing it; no late image/error is delivered.
This joins the account-retirement test. The second native run completed real
Save/readback but its final assertion inspected outgoing surfaces before the
shared reverse transition had finished; the test now waits for actual transition
settlement. No product deadline, transition duration, error handling, golden
tolerance or acceptance gate was weakened. Earlier failed logs/verdicts remain
retained alongside the final native evidence.

**Android:** the final actual-device scenario passes Menu unavailable→configured
activation, Add→Map with cookie-authenticated BFF PNG tiles, Details, source
rotation while editing, confirmed HTTP Save/readback and return to Addresses
after transition settlement. It uses ordinary root bindings without a renderer
factory override. The grid is an explicit trusted test fixture; no OS location,
permission or real provider data was exercised. The ordinary product APK was
restored and host/device SHA256 both equal
`719136a9a28777b621d0e2a492a05c1a57252c249d0e152b654c9281cb742cda`.
No integration host remains and no foreground start was forced.
[Native run](evidence/phase-07/phase07-backend-raster-native.log) ·
[Scoped verdict](evidence/phase-07/phase07-backend-raster-native-verdict.json) ·
[Decode race regression](evidence/phase-07/phase07-backend-raster-decode-race.log)

Phase07 remains IN_PROGRESS; actual provider tiles/style,
production wire, R-124, remaining OS permission/coarse/services-off scenarios,
iOS, Other recipient and final visual acceptance remain open. Phase06 continues
in parallel. The navigation audit remains immutable with89 unique frames and78
unique flows; no Phase08, commit or push is included.

## Android approximate acquisition repair — D-289/D-290,2026-12-03

**Outcome:** actual foreground acquisition succeeds with Coarse granted and Fine
denied on the owned API36 emulator. The first run failed with unavailable.
Read-only native inspection showed network disabled and GPS/fused enabled; the
app unnecessarily skipped GPS without Fine. The current official API and
Android16 platform implementation authorize a normal listener at the caller's
permission level and reduce Coarse delivery. Removing that extra client filter
fixes the failure. OS rejection on older providers still follows the existing
SecurityException path, without asking for Fine or fabricating a coordinate.
The one-shot deadline, freshness/accuracy checks, cancellation, scope guards and
manual-entry fallback are unchanged. [Contract/rationale](settings-phase-07-location-contract.md#coarse-only-native-acquisition--d-289--d-290)
· [Source proof](evidence/phase-07/phase07-location-coarse-provider-proof.json)

The runner's explicit Approximate mode refuses an existing Fine grant or
explicit/fixed denial, grants Coarse only, supplies the existing public emulator
GPS fixture and samples permissions. The final run records30 Coarse-only samples
and zero Fine-granted samples. Both previous false grants and their flags are
restored. Ordinary host/device APK SHA256 both equal
`a5c1508daef5a3e60ce53416bc2d275211767cc3fa8cef1ce0d8d646abdf5689`.
No integration host remains and no foreground start was forced. No OS permission
button, system Location switch, AppOps, test provider, raw GNSS/NMEA access,
physical/personal location or background tracking was used. The bounded background
fixture remains alive through slow native startup and is always stopped during
cleanup; this does not extend the product20s acquisition deadline.

[Native pass+1](evidence/phase-07/phase07-location-coarse-native.log) ·
[Grant/flag/APK verdict](evidence/phase-07/phase07-location-coarse-native-verdict.json) ·
[Earlier failure](evidence/phase-07/phase07-location-coarse-before-provider-fix.log) ·
[Earlier restoration](evidence/phase-07/phase07-location-coarse-before-provider-fix-verdict.json)

**Checks:** focused86 and complete root1,820/10 existing skips pass. Root analysis,
architecture, formatting1,086 files/zero changes and36 generated-agent consistency
pass. This native/test-only increment adds no UI, asset, token, localization or
golden change. Unchanged DS/Viewer retain the immediately preceding independent
D-288625/38 passes and clean analyses; they are not relabelled as freshly rerun.
No visual acceptance is inferred from native acquisition.
[Focused86](evidence/phase-07/phase07-location-coarse-regression.log) ·
[Root1820](evidence/phase-07/phase07-location-coarse-root-tests.log) ·
[Analysis](evidence/phase-07/phase07-location-coarse-analysis.log) ·
[Architecture](evidence/phase-07/phase07-location-coarse-architecture.log) ·
[Format](evidence/phase-07/phase07-location-coarse-format.log) ·
[Agent sync](evidence/phase-07/phase07-location-coarse-agent-sync.log)

**Gate:** the medium functional Coarse-only defect is repaired for the tested
Android target. This is not an exact address/accuracy-radius guarantee or proof
of Allow/Deny/revocation, disabled services, older Android or iOS. PE-016, PRD and
the scoped ledgers record the new evidence. Phase07 stays IN_PROGRESS alongside
Phase06; real provider data/style/production wire, R-124, Other recipient and final
visual acceptance remain open. The89-frame/78-flow inventory and immutable audit
are retained. No Phase08, Figma write, commit or push occurred.

## Actual Android Shop Delivery/Map caller verification —2026-12-03

**Outcome:** one actual Android scenario now verifies flow238234 through the
ordinary authenticated root bindings and a deliberately configured BFF diagnostic
tile source. The actual Delivery218188 host opens shared Map directly from Add,
without passing through Addresses. Source Back returns to Delivery with no saved
ID assignment or balance change. Reopening Map→Confirm→Details→Save creates one
account-owned address and returns to Delivery as a selected draft. A separate
authenticated Shop read still reports Address/no addressId, proving Save did not
silently advance. Explicit Continue produces Review with exactly that saved ID;
the server resolves its record. The balance, account identity, session status and
scope remain unchanged. Outgoing Map/preview surfaces are absent after the shared
reverse transition settles. No redemption confirmation was performed.

[Native run+1](evidence/phase-07/phase07-shop-map-native.log) ·
[Restoration and scope](evidence/phase-07/phase07-shop-map-native-verdict.json) ·
[Shop contract](settings-phase-07-shop-address-contract.md)

The verified Shop precondition is supplied through existing authenticated mock
Shop operations with a test identity image; it is not KYC UI, production identity
verification, a real personal document or Phase08 work. Tile geometry is an
explicit trusted test grid, not real provider/style data. No OS location or
permission was requested by this scenario. No UI or product logic was changed
for this verification increment; no new DS component, asset/token or golden
baseline was introduced. Android execution is not a claim of iOS or whole-frame
Figma acceptance.

Root analysis, architecture,36 generated-agent consistency and formatting1,087
files/zero changes pass. The preceding D-290 full root1,820/10 skips and D-288
DS625/Viewer38 remain the broader evidence; they were not needlessly rerun for
the additional native-only test. The ordinary product APK was restored and its
host/device hashes match in the scoped verdict. No foreground start was forced.
[Analysis](evidence/phase-07/phase07-shop-map-native-analysis.log) ·
[Architecture](evidence/phase-07/phase07-shop-map-native-architecture.log) ·
[Format](evidence/phase-07/phase07-shop-map-native-format.log) ·
[Agent sync](evidence/phase-07/phase07-shop-map-native-agent-sync.log)

The PRD and component/route/flow ledgers now distinguish actual Android Shop-map
caller evidence from the prior injected-renderer cases. The89/78 source inventory
and navigation audit remain unchanged. Phase07 stays IN_PROGRESS for the
remaining provider, permission/iOS and visual gates; Phase06 keeps its parallel
priority. No Phase08, Figma write, commit or push occurred.

## Actual Android services-off error and Manual return — D-291,2026-12-03

**Outcome:** one actual Android Map scenario passes with the OS Location master
switch off and both app location permissions still ungranted. Ordinary root
bindings supply the real native location adapter and authenticated diagnostic
raster tiles. My location returns the distinct services-disabled message; Retry
returns the same truthful error. Confirm remains inactive, no Me point is drawn,
and search/Manual remain available. Manual entry then saves a real account-owned
record through authenticated HTTP, verifies it by readback and returns through
Map to the original Addresses caller. Its record has no coordinate or selection
ID. Account identity, session and scope remain unchanged.

[Native pass+1](evidence/phase-07/phase07-location-off-native.log) ·
[Complete runner](evidence/phase-07/phase07-location-off-runner.log) ·
[OS switch/grant/flag restoration](evidence/phase-07/phase07-location-off-state-verdict.json) ·
[Ordinary APK scope](evidence/phase-07/phase07-location-off-native-verdict.json)

The bounded owned-emulator fixture refuses existing granted access or
explicit/fixed permission choices, snapshots the current user's switch and
Coarse/Fine grant/flag states, and disables only Location for this test. The
switch is verified off after the scenario and restored to its original true
state in finally. Both grants remain false with identical flags. No grant/revoke,
permission prompt action, AppOps, test provider, location fix, background request
or physical/personal location is involved. Ordinary host/device APK SHA256 both
equal `a5c1508daef5a3e60ce53416bc2d275211767cc3fa8cef1ce0d8d646abdf5689`;
no integration host remains and no foreground start was forced.

The first native test passed, but its outer restoration verifier queried runtime
permission metadata immediately after replacing the test host and failed before
writing its state verdict. An independent recheck confirmed the original switch,
false grants and flags. The verifier now waits up to10s for package metadata to
publish, then applies the same strict comparison; missing/mismatched data still
fails. The complete final rerun passes and records restoration. No product
deadline, expected error or acceptance criterion was relaxed. Earlier native
pass/limited APK verdict are retained with the before-metadata-wait suffix and
are superseded by the final full state verdict.

Root analysis, architecture,36 generated-agent consistency and1,088-file
formatting/zero changes pass. This is a native-test-only increment: product UI,
behavior, tokens, assets and golden baselines are unchanged. The D-290 full
root1,820/10 existing skips and D-288 independent DS625/Viewer38 remain broader
evidence, not newly rerun results. Figma remained read-only; this test does not
certify source appearance, provider map data, OS acquisition, Allow/Deny/revocation,
older Android or iOS.
[Analysis](evidence/phase-07/phase07-location-off-analysis.log) ·
[Architecture](evidence/phase-07/phase07-location-off-architecture.log) ·
[Format](evidence/phase-07/phase07-location-off-format.log) ·
[Agent sync](evidence/phase-07/phase07-location-off-agent-sync.log)

PRD and scoped frame/flow/component/route ledgers now record the distinct actual
services-off native path. Inventory remains89 frames/78 flows and the audit hash
is preserved. Phase07 stays IN_PROGRESS alongside Phase06; permission interaction,
older Android/iOS, provider/attribution and final visual gates remain open. No
Phase08, Figma write, commit or push occurred.

## Actual keyboard composition and Android Save — D-293,2026-12-03

**Outcome:** the separate source keyboard states are implemented and one actual
Android/HTTP scenario passes both branches through Add/Map. Fresh read-only
Figma227413 omits the Details preview/category block while the keyboard is open;
Manual227447 retains categories. The form now follows that distinction. Closing
IME restores normal Details content and keyed fields/row retain focus and draft.
Fresh context also exposed a low visual defect: unfocused field strokes used
Outline/Variant instead of source Outline/Base. They now read the existing
outlineBase token; geometry, original assets, focused/error colors and palette
generation are unchanged. No new DS component, raw value, copy or motion is added.

[Details source](evidence/phase-07/source/227413-current-keyboard.png) ·
[Manual source](evidence/phase-07/source/227447-current-keyboard.png) ·
[Frame composition context](evidence/phase-07/source/227413-current-keyboard-context.txt) ·
[Contract](../../design-system/contracts/settings_address_instances.md#keyboard-composition--d-2932026-12-03)

The two enhanced320px/2x EN/RTL route regressions prove the same EditableTextState,
controller text and focus survive IME composition changes, all fields scroll and
Save remains reachable. Complete root1,836 pass/10 existing skips, independent
DS625 and Viewer38 pass. All three analyses are clean. Architecture,36 generated
agent consistency,1,096-file formatting/zero changes,142 original artwork and
source token generation checks pass. No golden baseline was created or updated.
[Focused2](evidence/phase-07/phase07-keyboard-focused.log) ·
[Root](evidence/phase-07/phase07-keyboard-root-tests.log) ·
[DS](evidence/phase-07/phase07-keyboard-ds-tests.log) ·
[Viewer](evidence/phase-07/phase07-keyboard-viewer-tests.log) ·
[Analysis](evidence/phase-07/phase07-keyboard-analysis.log) ·
[Architecture](evidence/phase-07/phase07-keyboard-architecture.log) ·
[Format](evidence/phase-07/phase07-keyboard-format.log) ·
[Agent sync](evidence/phase-07/phase07-keyboard-agent-sync.log)

The native scenario uses ordinary homeBindings, actual OS IME metrics and real
cookie-authenticated loopback HTTP with an explicitly diagnostic tile grid.
Details postal input is reached while the keyboard remains open; Save is tapped
above it and the saved selection is confirmed by readback. From the returned
Addresses list it re-enters Add/Map/Manual, fills all four inputs, saves with IME
still open and confirms normalized postal data, no invented coordinate/selection,
caller restoration and unchanged account/session/scope. No synthetic viewInsets
or OS location permission is used. Driver +2 includes harness teardown: this is
one composite scenario. [Final native](evidence/phase-07/phase07-keyboard-native.log)
· [Ordinary APK restoration](evidence/phase-07/phase07-keyboard-native-verdict.json)

Four final app-surface PNGs were inspected. Each JSON records one stable actual
view/inset sample, Save bounds and keyboard top; asynchronous PNG encoding does
not resample different metrics. The412×915 rounded logical surface excludes OS
keyboard/status/home pixels and retains a DEBUG banner. It is execution evidence,
not a402×874 normalized iOS/source acceptance. Details omits preview/categories;
Manual retains them; postal scroll and both source-based strokes are visible.
Remaining text-raster/source/adaptive acceptance is not silently waived.
[Details](evidence/phase-07/runtime/phase07-details-native-keyboard.png) ·
[Details postal](evidence/phase-07/runtime/phase07-details-postal-native-keyboard.png) ·
[Manual](evidence/phase-07/runtime/phase07-manual-native-keyboard.png) ·
[Manual postal](evidence/phase-07/runtime/phase07-manual-postal-native-keyboard.png)

The first pre-fix diagnostic stopped advancing after Details Save; independent
screen capture/logcat/force-stop commands also stalled, although getprop replied.
No cause is inferred from that coincidence. Its driver was explicitly retired;
the original emulator transport then closed before restoration completed. The
owned p2e_phone AVD was closed through its console and cold-started without a
data wipe or permission/security/Chrome edits. The ordinary APK was installed
before retry. Earlier direct-Manual diagnostics, capture-timing and pre-stroke
logs are retained and superseded by the final complete Add/Map/Manual run; they
do not prove the full source path. Stable-capture waiting and bounded frame/test/
driver deadlines now make missing progress fail explicitly. The final normal
APK is restored; host/device SHA256 both equal
557f55d7bf6b6d0cfa996f393088af7e3d8c5083c95edf03c09e65c01171d8d8.
No integration host remains and no foreground start was forced.

PRD and frame/component/route ledgers include this scoped evidence; inventory
remains89 frames/78 flows and the audit hash is unchanged. Phase07 remains
IN_PROGRESS for provider/style/attribution, permission/older Android/iOS, Other
recipient and final visual gates. Phase06 retains parallel priority. No Phase08,
Figma write, commit or push occurred.

## Actual repeated Android Location denial — D-294,2026-12-03

**Outcome:** one actual Android Map/My location/Retry/Manual scenario passes two
native Deny choices. Ordinary homeBindings supply the real native adapter and
authenticated diagnostic raster/lookup backend. The first observed OS Deny
leaves both permissions false with USER_SET; Retry opens a second real prompt,
whose Deny leaves both false with USER_FIXED. The UI shows denied/Retry, keeps
Confirm inactive and draws no Me. Search and Manual remain enabled. Manual
entry then saves a real account-owned record over cookie-authenticated HTTP,
confirms it by readback and returns through Map to Addresses. No coordinate or
selection is invented, and account identity/session/scope are unchanged.
[Native+1](evidence/phase-07/phase07-permission-denial-native.log) ·
[Observed controls/permission flags](evidence/phase-07/phase07-permission-denial-driver.json)

This native Android test runs only on an owned, unconfigured emulator: existing
grants or user/policy/fixed choices are refused. Stock UI Automator observations
must identify this app's Location GrantPermissionsActivity and one allowed Deny
control with current bounds/label. UTF-8 XML is pulled before selection, and a
fresh run marker binds observation to the current compiled test. No Windows UI,
Allow button, grant command, OS Location toggle, AppOps, GPS fix, real/personal
location or browser/account action is involved. Two native dialog screenshots
are retained as OS-owned execution evidence, not app/Figma appearance approval.
[First prompt](evidence/phase-07/phase07-permission-denial-prompt-1.png) ·
[Second prompt](evidence/phase-07/phase07-permission-denial-prompt-2.png) ·
[Contract/method](settings-phase-07-location-contract.md#actual-android-deny-verification--d-294)

The final runner restores the normal main APK, leaves it stopped and verifies
exact original false grants and flags. Only this fixture's created user-set/
user-fixed choices may be reset; unrelated or pre-existing choices are never
overwritten. Flutter's host removal had already cleared these choices in the
final afterTest snapshot; the job's immediate post-click observations separately
prove USER_SET/USER_FIXED occurred. Host/device APK SHA256 both equal
557f55d7bf6b6d0cfa996f393088af7e3d8c5083c95edf03c09e65c01171d8d8.
[Restoration](evidence/phase-07/phase07-permission-denial-verdict.json)

The first diagnostic failed its label guard before clicking because a background
shell decoded the OS typographic apostrophe incorrectly. Its driver records zero
choices, no permission changed, and its normal APK/state were restored. XML now
uses explicit UTF-8, and a failed armed observer stops only its own test host so
an unanswered OS dialog cannot strand VSync/reporting. The earlier failed verdict
had a static field describing expected choices; its correction records actual
zero choices. Final verdicts distinguish expected and recorded actions and
require the current run ID. Earlier failed/direct-marker logs are retained;
the final scoped native run and restoration verdict supersede them.
[Earlier failure](evidence/phase-07/phase07-permission-denial-before-utf8-fix-driver.json)
· [Evidence correction](evidence/phase-07/phase07-permission-denial-before-utf8-fix-verdict-correction.json)

Root analyze, architecture,36 generated-agent consistency and1,097-file formatting
pass. This changes native tests/runner and reports only; product sources, assets,
tokens and ordinary APK hash match D-293. Its complete root1,836/10 existing skips,
independent DS625 and Viewer38 remain broader evidence, not newly rerun counts.
No golden baseline was added or changed.
[Analysis](evidence/phase-07/phase07-permission-denial-analysis.log) ·
[Architecture](evidence/phase-07/phase07-permission-denial-architecture.log) ·
[Format](evidence/phase-07/phase07-permission-denial-format.log) ·
[Agent sync](evidence/phase-07/phase07-permission-denial-agent-sync.log)

PRD, PE-016 and scoped frame/flow/component/route ledgers record actual Deny
verification; inventory stays89 frames/78 flows with the source audit untouched.
Phase07 remains IN_PROGRESS. Actual Allow/revocation, older Android/iOS, provider/
attribution, Other recipient and final visual gates remain open. Phase06 retains
parallel priority. No Figma mutation, Phase08 start, commit or push occurred.

## Actual Approximate Allow and current-location regressions — D-295–D-299,2026-12-03

**Outcome:** actual Android Approximate/While using permission, native Me, known
server-place search, Details Save/readback and caller/account/session preservation
pass in one scenario. Seven sampled permission states are Coarse=true/Fine=false;
there is no Fine grant or permission-grant command in that scenario. Public
emulator GPS input is seeded before Allow and repeated afterward; no personal
or physical-device position is involved. The source radio is re-observed checked
before the exact foreground Allow control is selected.
[Native+1](evidence/phase-07/phase07-permission-approx-native.log) ·
[Current-run actions/point/permission samples](evidence/phase-07/phase07-permission-approx-driver.json) ·
[Selected OS Approximate](evidence/phase-07/phase07-permission-approx-selected-approximate.png)

**Important test correction:** the mock reverse lookup intentionally resolves
only its explicit source point. An OS coarse estimate differs, so Me must be
verified independently of Confirm availability. The corrected test then uses
the actual search field and selects the existing authenticated server address
before confirming Details. Saved coordinates match that selected server result,
not an invented reverse-geocode of the OS estimate. The client/server geocoder
boundary remains D-271. A temporary native probe received a valid10ms-old point
while the earlier combined predicate failed. This disproves treating that
predicate failure as proof of acquisition failure; a causal repair of the old
streaming implementation by D-297 is not established. Failed diagnostics remain
retained, and all temporary native probe logging was removed before final builds.
[Diagnostic trace](evidence/phase-07/phase07-permission-approx-native-probe.log) ·
[Corrected contract](settings-phase-07-location-contract.md#approximate-allow-and-single-current-api--d-295d-296d-297)

D-297 separately adopts the public single-current API from the installed
AndroidX1.13.1 instead of holding continuous registrations. It preserves30s
freshness,20s deadline, accuracy/finite-coordinate checks, request ownership,
current permission/foreground checks and provider eligibility. The first valid
point cancels other providers; Cancel/background/timeout release every signal.
Null/old data never become a fabricated coordinate. Existing older-API support
stays within AndroidX; no new dependency, fine/background entitlement, app UI,
visual token, DS widget, asset or motion was introduced. Its acceptance relies
on the independent regressions below, not on the earlier incorrect diagnosis.

Five scoped actual Android scenarios pass with this native implementation:
Approximate Allow/Me/search/Save; two real Deny prompts/Manual Save; unanswered
prompt/Home/native-task return and cancellation; Location services-off/Retry/
Manual Save; and pre-authorized Precise one-shot acquisition. Precise's temporary
permission fixture is a separate scenario and does not contaminate the seven
Fine=false observations in the actual Approximate run.
[Repeated Deny](evidence/phase-07/phase07-permission-denial-native.log) ·
[Pending cancellation](evidence/phase-07/phase07-current-api-pending-native.log) ·
[Observed original-task return](evidence/phase-07/phase07-current-api-pending-driver.json) ·
[Services-off](evidence/phase-07/phase07-location-off-native.log) ·
[Precise](evidence/phase-07/phase07-location-native.log)

D-299 fixes the background fixture's host race and task model. Directly starting
MainActivity under singleTop could create another engine; waiting for a resumed
Flutter state was also wrong while the unanswered OS permission Activity stayed
above it. The host now focuses the observed original task, verifies it foreground
and acknowledges only the current test's nonce in its actual PathProvider cache.
The original test requires real pause, host acknowledgement and terminal cancelled
outcome before cleanup. No permission choice or lifecycle injection is involved.
The final run finishes in4s; the earlier missing-receipt, resumed-state and wrong
Directory.systemTemp-path failures remain retained and are not return acceptance.
[Final cancellation/restoration](evidence/phase-07/phase07-current-api-pending-verdict.json)

D-296 handles Android16's test-created selected-accuracy flag524288, which is not
in pm's supported flag reset list. Standard uninstall/reinstall is permitted
only for this known fresh emulator test package after checking no preferences,
database, backup, user files/credentials or nonempty app cache. Configured apps
are refused. Exact original grants/flags and the normal APK are verified after
restoration; the flag is not ignored and no hidden API/global permission reset
is used. This fixture cleanup is not a product revocation-flow test.
[Initial recovery record](evidence/phase-07/phase07-permission-approx-selected-flag-recovery.json) ·
[Approximate restoration](evidence/phase-07/phase07-permission-approx-verdict.json)

Complete root1,836 pass/10 existing skips and root analysis pass after the native
API change. Formatting1,098 Dart files, architecture and36 generated-agent
consistency pass. Independent DS625/Viewer38 remain the unchanged package/viewer
D-293 evidence, not newly rerun counts. No golden baseline was created or changed.
[Root](evidence/phase-07/phase07-current-api-root-tests.log) ·
[Analysis](evidence/phase-07/phase07-current-api-analysis.log) ·
[Format](evidence/phase-07/phase07-current-api-format.log) ·
[Architecture](evidence/phase-07/phase07-current-api-architecture.log) ·
[Agent sync](evidence/phase-07/phase07-current-api-agent-sync.log)

The normal main APK is restored after every final scenario; final host/device
SHA256 both equal f1875d4fd90ca8ca077484ab16236e7a46fc3a9222c6c845c910f1fcdbccea4f.
Earlier checkpoint hashes are historical; the final linked native verdicts are
the current authority. No integration host or native probe remains installed,
and no foreground launch is forced after the final Precise restoration.
[Final APK/grants/flags](evidence/phase-07/phase07-location-native-verdict.json)

PRD, PE-016 and scoped ledgers record the new evidence with89 frames/78 flows and
unchanged source audit. Phase07 remains IN_PROGRESS: real provider/style/wire and
attribution, product revocation behavior, older Android/iOS, Other recipient and
final visual acceptance remain open. OS dialog images are execution evidence;
no whole-frame Figma acceptance is inferred. Phase06 retains parallel priority.
No Figma mutation, Phase08 start, commit or push occurred.

## Actual Settings revocation and same-APK relaunch — D-301, 2026-12-03

The current Phase06 report, Phase07 PRD and immutable audit's P-03 permission-revocation requirement were read before this increment. The product already clears Me on background, keeps native permission checks at explicit use and does not cache the OS point. No product UI, source artwork, native adapter or backend behavior required a change. Two integration-only sources and a guarded PowerShell runner add the missing device evidence. [Fixture](../../../integration_test/settings_phase07_permission_revocation_test.dart) · [Driver](../../../test_driver/settings_location_revocation_driver.dart) · [Runner](../../../tool/settings/run_phase07_permission_revocation_test.ps1).

On owned API36 emulator5554, both original location permissions were ungranted with no existing user/fixed choice. The runner temporarily grants this test app under D-279/D-301 and supplies the public emulator fix. The ordinary root/native binding must display Me before the host can open this app's actual native Location settings. Only the observed Don't allow control is selected. Both permissions become denied and Android terminates the original PID12767. No force-stop, AppOps, hidden API, provider substitution or injected lifecycle event produces that revocation outcome. The first driver's lost VM-service connection/exit1 is an expected prerequisite interruption, explicitly **not a passing Flutter test**. [Before-stage observations](evidence/phase-07/phase07-permission-revocation-before-driver.json) · [Native OS denial](evidence/phase-07/phase07-permission-revocation-location-after.png).

The fresh process PID13026 continues the exact same saved test APK, SHA-256 `aa4bd96d6f0eccac0e399bf52eaff1f7560405917381bb848b2499f93fd07741`. Its current-run empty cache marker survives between processes; a package/data reset or a different test binary cannot pass. Flutter Drive uses its supported prebuilt-application and keep-app-running options for this continuation; finally still replaces the test host. The reopened Map shows no restored Me/implicit permission UI. Explicit My location reaches denied state with inactive Confirm and available search/Manual. Manual entry then commits and reads back an authenticated account-owned address with no coordinate/selection ID, returns to the reopened Addresses caller and preserves that fresh fixture's signed-in account/scope. One after-stage scenario passes. [After-stage log](evidence/phase-07/phase07-permission-revocation-after-native.log) · [Same APK/cache and fresh PID](evidence/phase-07/phase07-permission-revocation-after-driver.json) · [Authoritative verdict](evidence/phase-07/phase07-permission-revocation-verdict.json).

The fixture explicitly signs into its own loopback mock server on each process. This does not prove production credential/session restoration, preservation of the pre-kill form/caller or provider data. Captures use diagnostic BFF grid tiles and include debug/OS chrome; they are execution evidence, not final Figma acceptance. [Me before revocation](evidence/phase-07/phase07-permission-revocation-before-map.png) · [Reopened Map](evidence/phase-07/phase07-permission-revocation-after-map.png). Figma remains read-only and no design call/mutation was needed for this test-only increment.

Earlier harness attempts are retained: a restored native Settings child page invalidated an assumed App info entry; two flutter-test invocations rebuilt different test APKs despite retained cache; Flutter Drive's default cleanup uninstalled its test package after losing the killed VM. Current guards reject these cases. The final runner observes each actual Settings page, reuses the saved APK and suppresses only runner-owned between-stage uninstall. The earlier two-build successful revocation/manual case remains explicitly insufficient for identical-APK proof; no previous failure is relabeled as a pass.

Finally, exact original grants and flags are restored, both current-run markers are removed and ordinary lib/main.dart host/device APK hashes match `f1875d4fd90ca8ca077484ab16236e7a46fc3a9222c6c845c910f1fcdbccea4f`. The integration host is retired without forcing the ordinary app foreground. No global permission reset or existing user-data wipe occurs.

The native Map revocation/relaunch contract is now verified on this API36 fixture. Phase07 remains IN_PROGRESS for real provider/style/wire/R-124 attribution, older Android/iOS, Other recipient and final visual acceptance. Production session/draft recovery remains separate. D-268 priorities and D-271 backend-owned Neshan preference remain unchanged. No Phase08, golden baseline, commit or push is introduced. Check/coverage results are recorded in the scoped evidence below.

Validation after the final fixture change: root1,836 passed/10 existing skips, DS625 and Viewer38 passed; all three analyses are clean. Explicit source formatting verifies1,100 files with0 changes; the prior whole-tree build/Gradle long-path limitation remains recorded in Phase06 and is not relabeled as a successful whole-tree format run. Architecture,36 generated agent-file checks, runner syntax and scoped whitespace validation pass. Native product SHA-256 remains unchanged. [Root tests](evidence/phase-07/phase07-permission-revocation-root-tests.log) · [DS tests](evidence/phase-07/phase07-permission-revocation-ds-tests.log) · [Viewer tests](evidence/phase-07/phase07-permission-revocation-viewer-tests.log) · [Coverage](evidence/phase-07/phase07-permission-revocation-coverage.json). The coverage file retains89 unique frames/78 unique flows and the immutable audit hash; no new source frame or phase PASS is inferred.

## Recipient-source recheck and actual Android9 acquisition — D-302 / R-126, 2026-12-03

The Phase06 report, Phase07 PRD, Shop address contract and immutable audit were read together. Live read-only Figma context/screenshot for Delivery218188 confirms the unselected Someone else row218202 and its identity hint, without supplying that row's form/validation/return continuation in this frame. Audit238234 specifically starts at Add218208 and enters Map227330. D-281's unsupported-recipient deferral remains; R-126 requests the corresponding existing EN/Dark frames or missing design and backend requirements. No whole-file design-absence claim or invented recipient form is made. [Source receipt](evidence/phase-07/source/delivery-recipient-recheck-2026-12-03.json). This is still an explicit tracked dependency, not a waived gate.

The initial Android28 SDK directory contained only old installer metadata, not an installed image. Both sdkmanager attempts failed with network connection-reset/abort errors. Standard verified HTTPS could fetch the official archive; bounded HTTP byte-range resume completed it after interrupted transfers. Official metadata size1,102,721,597 bytes and SHA1 `1d93bd994e29c4e9bbe71fd9c278addc5418cbee` match before extraction. Every ZIP destination was checked within the exact SDK package, no installed image was overwritten, and sdkmanager recognized API28 revision11 from the original source.properties. No TLS validation, security setting or SDK code was changed. A new owned headless p2e_settings_api28 AVD was created without overwriting or wiping another AVD; actual boot/API28/Android9 was read from emulator5556. [Archive receipt](evidence/phase-07/phase07-older-android-archive-verified.json) · [SDK recognition](evidence/phase-07/phase07-older-android-installed-after.log) · [Boot receipt](evidence/phase-07/phase07-older-android-emulator-start.json).

The first preflight stopped before granting access because Android9 omits default runtime-permission state. Verified Android9 AOSP PermissionsState maps absent state to no grant/zero flags; a nonzero flagged state remains explicit. D-302 adds a bounded read-only helper requiring actual API28/current user0, one installed-user block, the requested permission and runtime section. Package Changes' User0 history heading is not a second installed user. Six source-backed guards cover the observed default, explicit fixed denial, malformed metadata, undeclared permission, ambiguous users and rejection of missing modern metadata. The runner now records actual API/release/ABI, accepts a separate evidence name and can require an expected API; an API28 request against emulator5554/API36 fails before package or permission mutation. [Parser checks](evidence/phase-07/phase07-api28-permission-parser-check.json) · [Wrong-version guard](evidence/phase-07/phase07-location-api-guard.json) · [Contract and primary source](settings-phase-07-location-contract.md#android9-acquisition-and-legacy-snapshot-representation--d-302).

Actual pre-authorized foreground acquisition now passes one native scenario on API28 through the unchanged AndroidX/current-location adapter. This case asserts a real finite OS point, not a mocked MethodChannel or geocoder. Both original grants remain false and original flags remain empty after restoration. Ordinary host/device APK hashes match `f1875d4fd90ca8ca077484ab16236e7a46fc3a9222c6c845c910f1fcdbccea4f`. The final shared-helper change also passes the existing API36 native acquisition regression with its original grants/flags/APK restored. [API28 native log](evidence/phase-07/phase07-location-api28-native.log) · [API28 verdict](evidence/phase-07/phase07-location-api28-native-verdict.json) · [API36 regression](evidence/phase-07/phase07-location-metadata-native-verdict.json).

Scope remains precise: this verifies pre-authorized adapter acquisition on Android9, not Map/Shop UI or permission-dialog interactions on that version, API26, iOS, real provider tiles, postal lookup or production data. Legacy denial has not run: API28 does not support clear-permission-flags, so prompt observation and guarded disposable-package cleanup must be adapted before changing a legacy user choice. [Legacy denial preflight](evidence/phase-07/phase07-api28-denial-preflight.json). No system Location switch, AppOps or test provider was changed. The new AVD is retained for those remaining checks; ordinary app entrypoints are restored on both devices.

No product Dart/native/UI/artwork or golden baseline changed in this increment. Existing unchanged-product root1,836/10 skips, DS625, Viewer38 and analyses remain the D-301 evidence, not new runs. Current checks are the actual API28 native scenario, actual API36 regression, six read-only snapshot guards, expected-API rejection, PowerShell syntax, source/cardinality/hash and scoped whitespace checks. Phase07 stays IN_PROGRESS with the original89 frames/78 flows; the source audit is unchanged. Phase08, commit and push are not started.

## Actual Android9 Deny/Retry/Manual and retained-package cleanup — D-303/D-304, 2026-12-03

The current Phase06 report, Phase07 PRD and immutable audit P-03 were read before this increment. The existing actual-router/native fixture now runs against owned emulator5556/API28/user0 as well as the modern device. Its current PackageInstaller Activity, MyGame/Location text, enabled DENY resource and current bounds are verified before each action; no Windows privacy UI, guessed coordinate or permission substitute is used. Two denials leave both grants false and USER_SET present. The second Don't ask again checkbox is visibly unchecked and unchanged, so this older OS result is not misreported as modern USER_FIXED. The app shows denied/Retry with inactive Confirm/no Me and available search/Manual, then Manual saves through authenticated HTTP, reads back the account-owned address without coordinates and returns to Addresses with unchanged fixture account/scope. One native scenario passes. [Native log](evidence/phase-07/phase07-denial-api28-native.log) · [Two observed choices](evidence/phase-07/phase07-denial-api28-driver.json) · [Second OS dialog](evidence/phase-07/phase07-denial-api28-prompt-2.png).

The first functional run used Flutter3.47.7's default automatic test-package uninstall. D-304 corrects the touched acquisition/denial runners to use the supported --no-uninstall option. The final legacy result retains and records USER_SET after the native scenario, then restores the ordinary APK and verifies disposable private data again before an explicit standard uninstall/reinstall removes only this fixture's choices. Preferences/databases/backup/user documents, unknown files and nonempty cache refuse that cleanup; original grants and empty flags are required before the test. Five controlled read-only guard cases verify an allowed empty engine fixture and rejection of preferences, user documents, unknown Flutter data and nonempty cache. No global permission reset, AppOps, hidden API, pre-grant, location fix or Location switch mutation occurs in the denial run. [Final retained-state/reset verdict](evidence/phase-07/phase07-denial-api28-verdict.json) · [Disposable-data guard checks](evidence/phase-07/phase07-legacy-disposable-guard-check.json).

The retained-package rerun first encountered a terminal ADB debug-forward10060 connection failure before the test loaded; no permission choice occurred. Ordinary APK/flags were restored. ADB subsequently responded to native readback and the device remained running, so the failed runner was retried without rebooting the emulator or resetting the global daemon/forwards. That trace is retained. Two separately confirmed orphan log readers from completed D-301 runs were retired after checking their original parents were absent; no ADB server/emulator was killed and no causal repair claim is made. [Debug-forward recovery](evidence/phase-07/phase07-denial-api28-adb-recovery.json) · [Bounded orphan-reader cleanup](evidence/phase-07/phase07-owned-log-reader-cleanup.json).

The same --no-uninstall denial/Manual scenario also passes on API36 using its supported scoped user-flag cleanup, without legacy package reset. Pre-authorized API28 acquisition also passes with automatic uninstall disabled and exact prior grant/flag restoration. These three current native scenarios are separate evidence: legacy denial/Manual, modern denial/Manual and legacy acquisition. [Modern denial](evidence/phase-07/phase07-denial-api36-retained-verdict.json) · [Legacy acquisition](evidence/phase-07/phase07-acquisition-api28-retained-native-verdict.json).

Ordinary lib/main.dart host/device APK hashes again match `f1875d4fd90ca8ca077484ab16236e7a46fc3a9222c6c845c910f1fcdbccea4f`; integration hosts are retired. Earlier automatic-uninstall success and the ADB failure are retained with their original limits; neither proves the final explicit guard path. D-303/D-304 change test orchestration, not product UI, native adapter, backend policy, assets or golden baselines. No new Figma call or mutation is needed for this increment; design access remains read-only.

This adds actual Android9 Map-denial/Manual interaction, not full Shop entry, source visual acceptance, legacy Allow/revocation/services-off, API26, iOS or real provider/postal integration. R-124/R-126 and the other source/device gates remain open. Existing unchanged-product root1,836/10 skips, DS625, Viewer38 and clean analyses remain D-301 evidence; current scoped checks are the three native scenarios, five disposal guards, runner syntax and source/hash/whitespace validation. Coverage remains89 unique frames/78 unique flows. Phase07 stays IN_PROGRESS; Phase08, commit and push are not started. [Scoped coverage](evidence/phase-07/phase07-legacy-denial-coverage.json).

## Actual Android9 Location Allow, Me and confirmed Details return — D-308,2026-12-04

The Phase06 report, Phase07 PRD, immutable navigation audit P-03 and existing location contract were consulted together. The existing D-295/D-298 native Map scenario now supports an explicit test-only legacy mode. Production Dart/native code, visual tokens, assets and backend policy are unchanged. This increment closes the actual API28 Allow interaction gap; it does not start another phase.

One actual Android9/API28 scenario passes on the named owned emulator5556. The host waits for the current test nonce, inspects the app's PackageInstaller Location dialog and selects its enabled ALLOW control using the observed bounds. The retained native screenshot was inspected and identifies MyGame P2E, Location and the actual Deny/Allow buttons. No pre-grant command, AppOps, hidden API or system Location switch change is used. The host supplies only the public emulator fix; four samples show actual coarse and fine grants. The real root location adapter supplies Me in the real FlutterMap. A separate authenticated server search then selects the mock's known result, confirms Details, saves, reads the account-owned address back and returns to Addresses with the original account/session. Me is not treated as a reverse-geocoding result. [Native assertions](evidence/phase-07/phase07-legacy-allow-native.log) · [Observed native choice](evidence/phase-07/phase07-legacy-allow-observer.json) · [Native dialog](evidence/phase-07/phase07-legacy-allow-allow.png).

Final run `4f2b75fb86424040a7901673c7cbf2ab` has native and complete runner exit0. Automatic Flutter uninstall is disabled. Both initial Location/storage permissions are ungranted/unset; storage permissions stay unchanged during the test. Before cleanup, the fixture refuses credentials, pending payment files, preferences, unknown Flutter files and nonempty cache. A normal uninstall/reinstall of this verified disposable package restores the exact original grants/flags. Original host/device ordinary APK SHA-256 is `f1875d4fd90ca8ca077484ab16236e7a46fc3a9222c6c845c910f1fcdbccea4f`; no integration host or permission choice remains. Seven controlled data guards and six permission-reader cases pass without device mutations. [Complete verdict and restoration](evidence/phase-07/phase07-legacy-allow-verdict.json) · [13 guard cases](evidence/phase-07/phase07-legacy-allow-guards.json).

The first attempt stopped before any permission choice when hierarchy XML could not be pulled. The runner terminated only its nonce-matched child process and restored the original fixture. Its failure evidence is retained. Observation now requires the native dump's explicit output-file acknowledgement before pulling, retries only the read-only hierarchy observation, and retains that output; the successful run produced its XML on the first recorded attempt. The original failure's exact underlying cause is unproven and is not labeled a product bug or a proven causal repair. [Earlier failure](evidence/phase-07/phase07-legacy-allow-before-observation-retry-verdict.json) · [Current native dump receipt](evidence/phase-07/phase07-legacy-allow-ui-dump.log).

Focused analysis is clean; formatting has zero changes, architecture passes and all36 generated-agent files are current. Latest unchanged-product root1,838/10 existing skips, DS625 and Viewer38 remain the Phase03 independent-QR full-suite evidence, not newly run suites. No golden baseline or runtime UI change occurred. [Analysis](evidence/phase-07/phase07-legacy-allow-analysis.log) · [Architecture](evidence/phase-07/phase07-legacy-allow-architecture.log) · [Agent sync](evidence/phase-07/phase07-legacy-allow-agent-sync.log) · [Coverage](evidence/phase-07/phase07-legacy-allow-coverage.json).

The tiles remain explicit diagnostic backend grid data; this does not certify Neshan/Google rendering, postal conversion, production credentials, full Shop flow on API28, legacy revocation/services-off, API26, iOS or source pixel acceptance. R-124/R-126 remain open and Phase07 stays IN_PROGRESS. Figma remained read-only; no new design call was needed after the separate successful Step Wizard source recheck. The89-frame/78-flow inventory and immutable audit remain unchanged. No commit or push occurred.

## Correct field states, centered stroke and Written typography — D-309,2026-12-04

Fresh read-only Figma context/screenshot for Manual227388, focused-empty field227461 and focused-written Details field227434 were inspected alongside raw geometry, variable bindings and actual Default/Focused/Written variants in all four normal/keyboard frames. The new whole Manual render is byte-identical to the retained source. This exposed real implementation defects: stroke was painted inside its logical bounds, all unfocused fields had been generalized to Outline/Base under D-293, and Written text reused the400-weight placeholder style. These were not newly changed designs or Figma inconsistencies. [Current Manual context](evidence/phase-07/source/manual-227388-2026-12-04-context.txt) · [Bindings/geometry](evidence/phase-07/source/address-fields-2026-12-04-border-bindings.json) · [Variant facts](evidence/phase-07/source/address-fields-2026-12-04-variants.json).

AddressInputField now paints the source-centered border and derives its actual state from focus/controller content: empty Default Outline/Variant1.5px, empty Focused Outline/Base2px, Written Outline/Base1.5px and focused-written Primary1.5px. Written uses the existing English/Baseline/Body-Large600 token; empty input/placeholder retains English/Muted/Body-Large400. Existing generated2px/1.5px metrics are reused. No raw visual value, new DS component, font file, global typography, motion, palette, artwork, localization or server behavior is introduced. D-293's IME composition and stable draft/focus remain. [Updated field contract](../../design-system/contracts/settings_address_instances.md#field-source-states-and-centered-paint--d-3092026-12-04).

The90-case final focused run passes the actual router/HTTP suite plus a new source-state measurement/capture test. All five Default/focused-empty/focused-written/Written/cleared captures preserve the logical370x104 input and its text origin; an actual pixel outside the logical edge proves centered stroke paint. Font weights are checked against the explicit source states. Existing EN/RTL320px2x keyboard, draft/focus, Save/readback, errors/Retry, account replacement and caller routes pass. The initial isolated test fixture used a nonexistent backdrop role and failed to compile; it was corrected before the final90-case run, with the failure retained. [Focused90](evidence/phase-07/phase07-address-stroke-final-focused-tests.log) · [Earlier fixture failure](evidence/phase-07/phase07-address-stroke-before-fixture-role.log).

Two fresh complete-page comparisons were reviewed for Manual and Details. Field stroke extent/state now follows the source. The known low text-raster residual remains unaccepted; no global weight reduction or comparator tolerance was applied. The Details comparison deliberately uses the established empty diagnostic preview fixture, so its absent provider tiles remain a medium external rendering/source-acceptance gap. Native status/home pixels are excluded. Historical comparison files are preserved, and no golden baseline changed. [Current comparison index](evidence/phase-07/phase07-address-stroke-comparisons.json) · [Manual](evidence/phase-07/runtime/phase07-address-manual-d309-comparison.png) · [Details](evidence/phase-07/runtime/phase07-address-details-preview-chrome-d309-comparison.png).

One actual API36/Android16 keyboard scenario also passes with four fresh captures. Both Details and Manual use actual OS insets, preserve the focused field/draft, keep Save above the keyboard, save through authenticated HTTP and verify readback/caller/session. Native Manual focused-empty capture was inspected; OS keyboard pixels remain excluded from app capture. The earlier four D-293 paths are preserved separately from the current d309 captures. Flutter Drive uses --keep-app-running; finally restores the current ordinary lib/main.dart APK, whose host/device SHA-256 is `6ce64a2bd34d82c818f2d98b903f867362de871e7bb673a0d08c48ddbfd7e431`. Exact permission lines are unchanged; no integration host or forced product foreground remains. The API28 device is untouched in this increment. [Native log](evidence/phase-07/phase07-address-stroke-native-keyboard.log) · [Native verdict/restoration](evidence/phase-07/phase07-address-stroke-native-verdict.json) · [Manual keyboard](evidence/phase-07/runtime/phase07-manual-native-keyboard-d309.png).

Final complete root1,839/10 existing skips passes after the Written typography correction. Scoped source/cardinality checks are recorded in [coverage](evidence/phase-07/phase07-address-stroke-coverage.json). New full DS625 and Viewer38 runs pass with clean package analyses; root analysis is clean, explicit source formatting checks1107 files with zero changes, architecture passes and all36 generated-agent files are current. The first complete root1839/10-existing-skip pass precedes the additional Written typography correction and is retained as history, not substituted for the final-state run. [DS](evidence/phase-07/phase07-address-stroke-ds-tests.log) · [Viewer](evidence/phase-07/phase07-address-stroke-viewer-tests.log) · [Root analysis](evidence/phase-07/phase07-address-stroke-root-analysis.log) · [Earlier root checkpoint](evidence/phase-07/phase07-address-stroke-before-written-style-root-tests.log).

Phase07 remains IN_PROGRESS. Real provider/style/production wire/R-124 attribution, R-126 Other recipient, legacy revocation/services-off, API26/iOS and final source pixel acceptance remain open. Figma access was strictly read-only. The immutable audit,89-frame/78-flow inventory and existing phase gates are retained; no Phase08, commit or push is introduced.

## Saved address-card display grouping — D-312,2026-12-04

The Phase06 report, Phase07 PRD/list family and immutable navigation audit227315/Manual/Details/save/return requirements were consulted jointly. Live Figma access was read-only. Source children I23168:227323;20604:215/217 display19919-45631 and0912 827 9503; the previous Addresses list passed raw values through, while Delivery already used the shared postal formatter. The list now reuses that formatter and applies a pure scoped phone formatter to recognized local09 eleven-digit numbers. Grouping is4/3/4; masked, international and unsupported structures are preserved with the existing locale digit conversion. No country conversion, server lookup, validation authority, cache/model mutation, new DS component/token/artwork, font-weight adjustment or new Light/FA release was introduced. Layer2 AddressSavedCard remains unchanged; its feature caller supplies display-ready strings.

The existing route regression asserts the source-grouped strings, exercises actual Save/lost-response Retry and reads back unformatted original phone/postal and submitted postal values through the gateway. Ninety focused route/formatter cases pass. The existing320px2x EN/RTL cases also render the saved list, then scroll the recipient into view and assert it is hit-testable before continuing their existing Manual/keyboard checks. The final two scrolled cases pass separately and overlap the90-case set; these counts are not additive unique cases. Five viewport/scrolled diagnostics plus the source/runtime comparison were inspected. EN1x now matches the source separators; low heavier-looking raster remains unaccepted. RTL is plumbing only. The full source PNG is byte-identical to the retained227315 render; earlier ungrouped comparisons remain historical.

Current complete product regression: root1,852 PASS/10 existing skips, DS625/Viewer38 PASS; all three analyses clean. Explicit source format1,115/0changes, architecture and agent36 pass. The final added test-only scroll assertions were verified by their two-case run and final scoped analysis; no product code changed after the complete run. Ordinary main APK75e502695d64ce5d59b3819f601ca695f4dd88ce3b4818b1334b9b94ecf82cce builds/installs on emulator-5554/API36 with exact host/device hash, unchanged runtime permission grants/flags and no application-data reset. No native formatted-card interaction scenario was rerun for this display-only repair. Emulator-5556 retains its earlier ordinary f1875d4f build.

[Source context](evidence/phase-07/source/address-list-227315-2026-12-04-context.txt) · [Source/runtime](evidence/phase-07/runtime/phase07-addresses-d312-comparison.png) · [EN2x recipient](evidence/phase-07/runtime/phase07-addresses-d312-en-2x-recipient.png) · [RTL2x recipient](evidence/phase-07/runtime/phase07-addresses-d312-fa-2x-recipient.png) · [Focused90](evidence/phase-07/phase07-saved-address-format-focused.log) · [Final scrolled2](evidence/phase-07/phase07-saved-address-format-scrolled-2x.log) · [APK receipt](evidence/phase-07/phase07-saved-address-format-ordinary-apk.json) · [Coverage/limits](evidence/phase-07/phase07-saved-address-format-coverage.json).

Phase07 stays IN_PROGRESS alongside Phase06. Real Neshan-first backend/provider/style/attribution, R-126 Other recipient, remaining older-Android/iOS and final source acceptance are not inferred from this repair. New Light remains deferred. No Phase08, Figma write, golden baseline, commit or push occurred; source coverage stays89 frames/78 flows and the navigation audit hash is unchanged.

## Legacy services-off carry closed — D-313,2026-12-04

One actual Android9/API28 services-off scenario passes in final run cd35d72fadd4423e97de6832199335b9 on named emulator-5556. The host observes the public Settings Use location switch, turns it off and confirms no allowed provider remains. The app's real native port reports servicesDisabled on explicit My location and Retry, keeps Confirm inactive with no Me, and preserves search/Manual. Manual entry completes authenticated HTTP Save/readback and typed caller return without a coordinate/selection, preserving session/scope. Initial saved cards also assert D-312's source postal/phone grouping. Three412x684 app-surface PNGs export from the exact nonce-owned cache; these are native diagnostic evidence, not provider/Figma visual acceptance.

Final runner/native exit0, original GPS-only provider list and public switch restored, all four original app permission grants/flags unchanged, separate device f1875d4f and host75e50269 ordinary APKs restored, exact capture directory removed. No app-data clear, app permission grant, AppOps, test provider or backend geocoder is used. The first native test passed but its wrapper rollback failed because Android9's settings provider expects +gps/-gps operations rather than assignment of a bare list. Its failed verdict remains under evidence/phase-07/runs/legacy-location-off-f3f1705e8a784e9a90de3e8814edd60a/. The exact captured GPS-only state was restored and independently verified before rerunning; final rollback uses the standard +gps provider operation, supported by AOSP LocationManagerService's provider-list update semantics. The runner now reports APK/switch/permission restoration separately instead of conflating them. Seventeen extracted cleanup/parser guard cases pass with recording mocks; an initial synthetic parser fixture lacked native User0 indentation and was corrected without changing the real parser.

This closes the legacy services-off gate only. Legacy revocation, API26/iOS, real provider/backend attribution, Other recipient and final source appearance remain open. Phase07 continues under D-314 as a carry while08/09/10 have priority. [Final verdict](evidence/phase-07/phase07-legacy-location-off-verdict.json) · [Guard checks](evidence/phase-07/phase07-legacy-location-off-guard-checks.json) · [Execution](evidence/phase-07/phase07-legacy-location-off-execution.json). Figma was not changed.

## Owner feedback — keep address fields above the keyboard, D-327, 2026-12-05

The shared focus wrapper reveals the full active address or postal plate after the viewport changes. Native API28 verified Details and Manual address/postal focus with the real Android keyboard. All four measured input plates fit above the actual keyboard top. Both Save actions remained visible and confirmed through authenticated HTTP readback. The same run verifies the complete Bio plate, typing and focus on the real Edit Profile route. Initial test navigation tapped during the route entrance and failed only its later Bio scenario, so the recheck waits for the route and input to become interactive. The final native composite passes, and the original emulator APK was restored and hash-verified. [Native verdict](evidence/phase-07/d327-native-ime-verdict.json) · [Manual](evidence/phase-07/runtime/phase07-manual-native-keyboard-d327-api28.png) · [Postal](evidence/phase-07/runtime/phase07-details-postal-native-keyboard-d327-api28.png).
