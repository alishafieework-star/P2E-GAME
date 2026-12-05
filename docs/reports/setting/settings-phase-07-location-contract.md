# Phase07 foreground location boundary — D-278 / PE-016

The explicit My location action is the only entry. Construction, page opening, an unavailable map, form editing, Save, Retry unrelated to location and account restoration never request permission. Approximate/reduced accuracy remains usable for manual map confirmation; it is never called address verification. The client performs no geocoding and contains no provider credential.

The shared pure AddressCurrentLocation port returns one bounded coordinate or denied, servicesDisabled, unavailable or cancelled. cancel is nonthrowing. The app/platform adapter coalesces duplicate calls, binds replies/cancellation to a random request ID, rejects stale account/session outcomes and malformed coordinates, and is disposed on account/session replacement. Map disposal/Back or opening Manual/Details cancels any outstanding acquisition. No point is cached or logged.

Android requests coarse/fine together only when required and tries each enabled GPS/network/fused provider under OS authorization. D-290 removes the extra client-side GPS/Fine filter: modern Android can privacy-reduce a GPS result for coarse-only access. An older provider's SecurityException is handled without requesting finer access; remaining providers can still acquire. Its LocationManager listener is removed immediately on success/failure/cancel, timeout, Activity stop or destruction. Permission and enabled services are rechecked before accepting a queued point. There is no background permission, location service, Always request, last-known-location call or silent Settings redirect. [Android runtime permissions](https://developer.android.com/develop/sensors-and-location/location/permissions/runtime) · [LocationManager](https://developer.android.com/reference/android/location/LocationManager)

iOS requests WhenInUse only and uses Core Location. It accepts reduced accuracy, validates authorization/freshness and stops updates after completion/cancel/background. A stale one-shot response waits for a fresh update within the same deadline; the existing request is not promoted into background tracking. NSLocationWhenInUseUsageDescription supplies the English purpose string. The Swift source is explicitly included in the Runner target, but Windows cannot compile or execute it. [Apple authorization](https://developer.apple.com/documentation/corelocation/cllocationmanager/requestwheninuseauthorization()) · [One-shot location and cancellation](https://developer.apple.com/documentation/corelocation/cllocationmanager/requestlocation())

Both adapters accept only a valid OS fix no older than30 seconds. A20-second acquisition deadline starts after permission is available, so an unhurried OS permission decision is not mistaken for a GPS timeout. Disposed IDs cannot cancel a newer request. Native permission UI may outlive a cancelled request, but its later callback cannot publish a point for that old operation.

## Verification scope

Dart channel tests cover no call on construction, duplicate coalescing, native error mapping/Retry, owned cancellation, stale scope, mismatched receipt and invalid point rejection. Actual-router tests cover pending-location cancellation on Back and Manual navigation, explicit denial retaining manual entry, and Manual Save forwarding a server-confirmed address through Map to the original caller. These do not certify native permission handling or OS acquisition.

Device test: integration_test/settings_phase07_location_test.dart. It expects a real finite OS coordinate, not a mock channel point. It can run with existing authorized access, the owned-emulator fixture below, or a manually answered OS prompt. Emulator coordinates may be supplied with the standard geo-fix command; no real personal location or provider lookup is needed. The native verdict is recorded separately from permission-prompt acceptance and iOS build/device evidence.

The Computer Use [SKILL.md](C:/Users/PC/.codex/plugins/cache/openai-bundled/computer-use/26.1120.50957/skills/computer-use/SKILL.md) requires its [guidance](C:/Users/PC/.codex/plugins/cache/openai-bundled/computer-use/26.1120.50957/docs/guidance.md), which says: “Do not act on security or privacy permission requests.” No Windows UI/permission request is automated. Its [confirmations scope](C:/Users/PC/.codex/plugins/cache/openai-bundled/computer-use/26.1120.50957/docs/confirmations.md) is explicitly Windows UI automation; normal Android test setup is a separate boundary. The initial interpretation that this prevented every Android acquisition test was too broad.

Under D-279, tool/settings/run_phase07_location_emulator_test.ps1 targets only a verified emulator, snapshots this app's grants, refuses to override explicit/fixed denial, pre-grants coarse/fine for the native acquisition fixture, supplies a public test fix, runs Flutter and restores the prior grants plus ordinary product APK in finally. It does not click/accept a permission prompt, change Windows settings, use AppOps/root, disable a security barrier or authorize a physical-device request. This verifies the pre-authorized native path only. Actual permission-prompt interaction/denial/revocation and iOS execution remain separate open evidence.

D-286–D-288 now supply an actual renderer/projection and supported authenticated backend binding. The ordinary backend still starts unavailable, so Map's location control remains capability/readiness-gated until rendering is configured. Explicit trusted diagnostic hosts verify rendering and the location overlay; they are not real provider data or postal resolution. Final provider/preview/Shop visual and iOS acceptance remain separate requirements.

Latest evidence: [Android acquisition+1](evidence/phase-07/phase07-location-native.log) and [grant/APK restoration](evidence/phase-07/phase07-location-native-verdict.json). Both coarse/fine grants are restored false. This proves the pre-authorized native path only; permission UI/denial/revocation, coarse-only/services-off execution, real map interaction and iOS compilation/device testing remain open.

## Pending permission lifecycle repair — D-285

Android onStop and iOS didEnterBackground now cancel any pending one-shot request, including its permission/service-state wait. Previously both cancellation callbacks only retired an already registered listener/acquiring state; a pre-acquisition request could remain unresolved and continue after a later return. This repairs D-278's existing foreground lifecycle contract. No new permission policy, background entitlement, settings redirect, provider request or stored point is introduced. Existing request-ID/delegate ownership checks prevent the late callback from reviving cancelled work.

The dedicated owned-emulator fixture requires both location grants false and no explicit/fixed denial. It observes the native GrantPermissionsActivity, navigates Home and returns only to its own test Activity. It never selects Allow/Deny, pre-grants/revokes permission, changes flags/settings/AppOps, supplies a location fix or operates Windows permission UI. Test setup/cleanup resets only this app's task to avoid leaving a temporary native prompt Activity behind. Grants and permission flags must remain unchanged and the ordinary APK must be restored/hash-verified. It exercises cancellation while a prompt is unanswered, not permission acceptance/denial, accuracy, provider lookup or native map rendering.

The Dart fixture awaits native events with runAsync rather than awaiting a rendered frame while Android may suspend the Activity's VSync. Native evidence and scoped verdict are recorded in settings-phase-07-report.md. iOS receives the same repair but remains uncompiled/unexecuted on Windows.

Android evidence now passes the dedicated pending-permission/Home/resume scenario with unchanged false coarse/fine grants and identical flags. The normal APK is restored and hash-verified. [Final native run](evidence/phase-07/phase07-permission-pending-native.log) · [Authoritative scoped verdict](evidence/phase-07/phase07-permission-pending-verdict.json). This evidence does not certify Allow/Deny, revocation, coarse-only, services-off, iOS or actual map rendering.

## Coarse-only native acquisition — D-289 / D-290

The initial dedicated coarse-only run failed with unavailable even though the
owned API36 emulator had Coarse access, enabled GPS/fused providers and regular
public GPS fixture updates. Network was disabled by its existing configuration;
it was not changed. Inspection found the extra GPS/Fine filter in the app.
Current [LocationManager API](https://developer.android.com/reference/android/location/LocationManager)
and the Android16 platform implementation authorize listener registration at
the caller's actual location permission level and reduce delivered results for
Coarse. The app now lets each enabled provider apply that OS policy. Older
provider permission rejection remains covered by the existing SecurityException
path; no stronger permission is requested and no provider is bypassed.
[Registration source](https://android.googlesource.com/platform/frameworks/base/+/refs/heads/android16-release/services/core/java/com/android/server/location/LocationManagerService.java)
· [Delivery source](https://android.googlesource.com/platform/frameworks/base/+/refs/heads/android16-release/services/core/java/com/android/server/location/provider/LocationProviderManager.java)

The corrected real acquisition test passes with Coarse only. The runner sampled
30 coarse-only grant states and zero Fine-granted states; both prior grants and
their flags are restored, and ordinary host/device APK hashes match. It refuses
explicit/fixed denials or an existing Fine grant in Approximate mode. The native
20s deadline and30s freshness requirement are unchanged. The public coordinate
is not logged or cached by the app. No OS permission button, Location switch,
AppOps, test provider, raw GNSS/NMEA API or background entitlement is involved.
This proves authorized approximate acquisition on this API36 emulator, not an
exact address/accuracy radius, permission-prompt interaction, services-off, older
Android or iOS execution. [Native pass](evidence/phase-07/phase07-location-coarse-native.log)
· [Restoration/scope](evidence/phase-07/phase07-location-coarse-native-verdict.json)
· [Initial failure](evidence/phase-07/phase07-location-coarse-before-provider-fix.log)
· [Source rationale](evidence/phase-07/phase07-location-coarse-provider-proof.json)

## Services-disabled real Map/Manual fixture — D-291

The owned-emulator runner temporarily disables only its current user's Location
master switch, then restores its exact original value in finally. It refuses
physical devices, existing grants and explicit/fixed permission choices. Both
location grants/flags must remain unchanged; it neither grants/revokes permission
nor operates a permission prompt, AppOps or test provider. The ordinary APK is
restored and independently hash-checked by the shared native runner. Permission
metadata is allowed a bounded10s publication window after package replacement;
missing or mismatched state still fails verification.

The scenario mounts ordinary root bindings with authenticated diagnostic raster
tiles and the real SystemAddressCurrentLocation adapter. It requires the native
servicesDisabled message after My location and Retry, inactive Confirm, no Me,
enabled search/Manual, then a real manual-address HTTP Save/readback and typed
return to Addresses. The saved manual record has no coordinate or map selection.
The session/scope are unchanged. It does not certify an OS location fix, actual
provider data, permission interaction, iOS or final visual acceptance. Final
results and restoration verdicts are recorded in the Phase07 report.

## Actual Android Deny verification — D-294

The owned-emulator native test requires both location permissions ungranted and
no previous user/policy/fixed choice, with Location already enabled. It uses the
ordinary root native adapter, actual source Map/My location/Retry and two observed
Android GrantPermissionsActivity Deny controls. Stock UI Automator XML is pulled
and decoded as UTF-8; the control must identify this app's Location request,
have an allowed Deny resource, expected text and current bounds. No Windows UI,
guessed coordinate, Allow action, location fix, AppOps or provider setting is used.
Run-specific native markers bind the observer to its current compiled test.

After each Deny, both grants must still be false; the second observation records
the actual USER_FIXED state. UI must show denied/Retry, inactive Confirm/no Me
and available search/Manual. Manual entry then saves and reads back a real
account-owned record with no coordinate/selection and returns to Addresses with
the same account/session/scope. This verifies denial, not Allow or revocation.

Finally the normal APK is restored and hash-checked. Only test-created user-set/
user-fixed flags may be cleared; unrelated flags and any pre-existing choice are
never overwritten. Before/restored grants and flags must match exactly. A
failed native-observer guard records failure and stops its armed test host so an
unanswered OS dialog cannot strand the Flutter verifier waiting for VSync.

Android documents native permission-dialog testing through
[UI Automator](https://developer.android.com/training/testing/other-components/ui-automator)
and the testing reset for user-set/user-fixed flags under
[runtime permissions](https://developer.android.com/training/permissions/requesting).
These test-only actions do not alter the product's PE-016 foreground contract.

## Approximate Allow and single-current API — D-295/D-296/D-297

The positive native fixture selects the observed Approximate radio, re-observes
it checked and chooses the exact While using control. It samples Coarse/Fine
state while supplying only the public emulator GPS input. Me independently
proves native delivery. The mock deliberately resolves only its exact source
coordinate; the OS coarse estimate must not require an invented geocoder match.
Search/select the existing authenticated server result, then require Confirm,
Details Save and readback against that selected server coordinate, with caller/
session preservation. Grant selection alone is insufficient. Earlier failures
and a separate fresh-boot attempt remain distinct; no deadline/freshness rule is
relaxed to obtain a positive fixture result.

Android16 stores selected location accuracy in flag1<<19 (524288), which its
supported pm clear-permission-flags command does not expose. D-296 permits normal
uninstall/reinstall only after verifying a fresh disposable test package with no
preferences, databases, backup, user documents/credentials or nonempty app cache.
The normal APK and exact original grants/flags must then be verified. Any
configured app is refused. No hidden API or global permission reset is used.

D-297 replaces continuous listener registration with the already-installed
AndroidX1.13.1 LocationManagerCompat.getCurrentLocation and framework cancellation
signals per enabled provider. Existing request/foreground/permission validation,
30s freshness and20s deadline remain. The first valid point cancels other
providers; null/invalid results do not become fake coordinates. Background,
Cancel, completion and timeout release every signal. API26 compatibility stays
inside AndroidX; features receive the unchanged shared coordinate/error contract.
Actual native regressions are required before this increment is accepted.
[Official current-location contract](https://developer.android.com/reference/androidx/core/location/LocationManagerCompat)
· [AOSP selected-accuracy flag](https://android.googlesource.com/platform/frameworks/base/+/android16-qpr2-release/core/java/android/content/pm/PackageManager.java)
· [AOSP supported shell flags](https://android.googlesource.com/platform/frameworks/base/+/android16-release/services/core/java/com/android/server/pm/PackageManagerShellCommand.java)

D-298 corrects the earlier combined Me/Confirm test predicate. A temporary native
probe received a valid10ms-old point while that predicate failed, so the earlier
stale-streaming diagnosis and a causal fix by D-297 are not established. The
one-shot API is validated independently; all probe logging is removed from the
final native source and normal APK. The final positive case uses an actual OS
Approximate choice and native point, then an explicit known-server search result;
it never makes the client or arbitrary-coordinate fixture a geocoder.

## Unanswered permission task return — D-299

The OS permission Activity can remain above a paused Flutter Activity after Home
and native task return. The test must not invent a resumed Flutter lifecycle or
start a second MainActivity through singleTop. The host observes the original
owned permission task, navigates Home, focuses the exact same task and verifies
its foreground record. Only then it writes the current nonce's empty marker in
the app's real PathProvider temporary cache. The test requires a genuine paused
event, that scoped acknowledgement and terminal cancelled outcome before ending;
the marker is deleted on teardown. This is integration-test control only, with
no product entrypoint, permission choice, location fix or user-data channel.
Exact pre/post grants/flags and normal APK hashes remain mandatory. Earlier
missing-host-receipt, wrong resumed-state and wrong temporary-path diagnostics
are retained as failed/unverified evidence, superseded by the final run.

## Settings revocation and fresh-process contract — D-301

Runtime access is checked on every explicit native location operation. Android
may terminate the app process when the user revokes access in Settings; an old
Flutter integration connection cannot certify a resumed app after that kill.
The owned-emulator fixture therefore has two distinct stages. First it requires
an actual native Me point using only temporary test-created grants. The host
observes the app's current Location settings and selects its native Don't allow
radio, then verifies both permissions denied and termination of the original
PID. This is a prerequisite checkpoint, deliberately not a passing Flutter test.
The second stage launches a new process, mounts ordinary map/native bindings and
requires no restored Me or implicit permission UI, denied explicit location use,
available search/Manual, authenticated manual Save/readback and typed return.
Flutter Drive's supported prebuilt-application option reuses the exact first
APK; its supported keep-app-running option prevents the runner from uninstalling
the test package when the first driver loses its OS-killed VM connection. A
run-specific empty cache marker selects the after-stage in that same binary.
Matching installed APK hashes and retained marker are required independently;
recompiling the fixture or resetting app data cannot certify this continuation.
Finally always retires the test host and restores the ordinary product APK.
The fresh fixture logs into its own mock server explicitly; production session,
pending form persistence and a real provider are not certified by that setup.
[Android revocation/process behavior](https://developer.android.com/training/permissions/requesting#app-process-terminates)
· [Location workflow testing](https://developer.android.com/develop/sensors-and-location/location/testing).

`run_phase07_permission_revocation_test.ps1` refuses physical devices, existing
grants and pre-existing user/fixed permission decisions. It uses observed native
UI, run-specific markers/PIDs and one temporary host acknowledgement in the
actual app cache. Only its test-created grants/user flags may be cleared; exact
original permissions/flags and normal APK hashes must match after finally.
Neither AppOps nor hidden APIs, a test provider, profile-data reset or Windows
privacy UI participates. The case is accepted only when the independent native
observer and fresh-process test both verify their own stage. Execution results
are recorded separately in the Phase07 report/verdict; this contract alone is
not a PASS.

Final API36 evidence now passes this bounded revocation/relaunch contract:
the original PID12767 is terminated by actual native Settings denial, PID13026
continues the same APK with its scoped cache marker intact, then explicit denial
and manual HTTP Save/readback pass. The first driver interruption is expected and
not counted as a passing test; the after-stage contains one passing scenario.
Exact original permissions/flags and ordinary host/device APK hashes are restored.
[Authoritative verdict](evidence/phase-07/phase07-permission-revocation-verdict.json)
· [After-stage log](evidence/phase-07/phase07-permission-revocation-after-native.log).

## Android9 acquisition and legacy snapshot representation — D-302

The owned API28/Android9 emulator now passes actual pre-authorized one-shot
acquisition through the unchanged native adapter. Original denied grants and
empty permission flags, plus the ordinary product APK, are restored exactly.
This proves the AndroidX fallback on that version only. It does not certify
API26, legacy permission prompts/denial/revocation, Map/Shop UI, a real provider
or iOS. [Native run](evidence/phase-07/phase07-location-api28-native.log)
· [Actual API/release and restored state](evidence/phase-07/phase07-location-api28-native-verdict.json).

The first old-device preflight correctly stopped before granting access because
Android9 omits default denied/zero-flags runtime entries from dumpsys. Its
PermissionsState has no grant and returns zero flags for an absent state;
denied states with meaningful flags remain explicit. D-302 limits that decoding
to actual API28/current user0 with one installed-user block, a declared manifest
permission and runtime-permissions section. Malformed explicit records and
missing newer-device records still fail. The Package Changes section's User0
history header is not another installed user. The shared read-only host helper
implements this interpretation; it is not a product permission API or bypass.
[Android9 source](https://android.googlesource.com/platform/frameworks/base/+/refs/tags/android-9.0.0_r1/services/core/java/com/android/server/pm/permission/PermissionsState.java)
· [Six guard checks](evidence/phase-07/phase07-api28-permission-parser-check.json).

The runner accepts an independent evidence name and an expected-API guard and
records the actual device API/release/ABI. A request to certify API28 on the
existing API36 device is rejected before any package/permission mutation.
At the D-302 checkpoint legacy denial was NOT_RUN: API28 has no
clear-permission-flags shell command. D-303/D-304 below now add verified native
denial and guarded cleanup; other legacy gates remain independent. No whole
supported-version PASS follows from the acquisition increment.
[Guard](evidence/phase-07/phase07-location-api-guard.json)
· [Legacy denial preflight](evidence/phase-07/phase07-api28-denial-preflight.json).

## Actual Android9 denial and explicit cleanup — D-303/D-304

On the named owned API28/user0 AVD, current native PackageInstaller UI is now
observed independently of the modern PermissionController. Two DENY actions use
only current enabled controls, bounds and app/Location identity. The second
Don't ask again checkbox remains unchecked; both observed post-denial states
contain USER_SET without USER_FIXED. Search and Manual stay available, Me and
Confirm stay absent/inactive, and authenticated Manual Save/readback returns to
Addresses with the unchanged fixture account/scope and no coordinate/selection.
[Native run](evidence/phase-07/phase07-denial-api28-native.log)
· [Two actual native choices](evidence/phase-07/phase07-denial-api28-driver.json).

Installed Flutter3.47.7 defaults integration-test uninstall to true. D-304 uses
its supported --no-uninstall option in the touched Location runners, so the
after-test state/data can be inspected before cleanup. Original false grants
and empty flags, plus disposable private data, are required before legacy input.
After restoring the ordinary APK, only test-created user flags may differ.
Since API28 has no per-flag reset command, the disposable-data guard runs again
before normal package uninstall/reinstall. Preferences, databases, backup/user
documents, unknown files and nonempty cache refuse that cleanup. No global
permission reset, AppOps or hidden API is used. Original grants/flags and the
ordinary APK hashes must match exactly. The final legacy run retained USER_SET
until this explicit guarded reset; the earlier automatic-uninstall result is
kept only as historical functional evidence, not proof of that guard path.
[Final verdict](evidence/phase-07/phase07-denial-api28-verdict.json).

The modern API36 denial/Manual scenario also passes with --no-uninstall and its
supported scoped flag cleanup. These are behavior/transport checks using
diagnostic backend grid tiles, not source Map appearance/provider acceptance,
legacy Allow/revocation/services-off, API26, production recovery or iOS evidence.
[Modern regression](evidence/phase-07/phase07-denial-api36-retained-verdict.json).

## Actual Android9 native Allow and address return — D-308,2026-12-04

The shared permission integration scenario accepts an explicit legacy test mode;
the default Approximate scenario retains its existing contract. The named fresh
API28/user0 fixture observes PackageInstaller's actual Location ALLOW control,
never pre-grants permission, and supplies only a public emulator fix. Four
post-choice samples show coarse/fine granted and the actual root adapter draws
Me. Authenticated search separately selects a known server address before
Details Save/readback and the original caller/session are verified. No arbitrary
point-to-address mapping or postal service is inferred.

Retained-package execution and guarded disposable cleanup restore the original
ordinary APK/hash and all four observed Location/storage grant/flag states.
Unknown preferences, financial/user documents, Flutter files or nonempty caches
refuse reset. Seven data guards and six permission-reader cases cover this
runner. Earlier XML observation failure is retained and is not a passing case.
Provider rendering, legacy revocation/services-off, API26/iOS and final visual
acceptance remain open. [Actual native verdict](evidence/phase-07/phase07-legacy-allow-verdict.json)
· [Guard cases](evidence/phase-07/phase07-legacy-allow-guards.json).
