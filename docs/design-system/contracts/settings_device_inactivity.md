# Device inactivity policy editor

Decision D-292, delegated by D-255. English/Dark; new Light remains deferred.
The live read-only Devices228259/row228288 supplies the existing hourglass,
If inactive for label, blue month value and chevron. It supplies no selector.
R-125 requests that selector; the current engineering composition is explicitly
provisional and has no fabricated Figma node.

## Components and interaction

Layer1 reuses AppRadio/AppRadioGroup and AppButton. Layer2 reuses the existing
Privacy choice-sheet anatomy through AccountChoiceSheetSurface; the compatibility
PrivacyAudienceSurface retains its original IDs, source geometry and behavior.
The new surface declares a provisional device-inactivity identity. Layer3 owns
the policy projection, draft, API work and scoped modal. No new DS widget,
visual value, artwork or on-device expiry timer is introduced.

Tap the source Devices row only when a supported writable policy and authenticated
operations are available. Use shared AccountSheetHost/AppSheet motion and the
existing scrim. Selecting a month changes only the draft. Save assigns the chosen
value through the server and requires readback; Cancel, barrier and Back discard.
Busy prevents repeat submission/dismissal. Failure retains the draft with Retry.
Server refresh retains a valid draft; removed options require another explicit
choice. Unsupported/unwritable capability disables Save. Account replacement
removes stale content and prevents old results/readbacks from touching the new
account. Never infer a successful write from cache or a local selection.

## Temporary development wire

The existing account-menu field inactivitySignOutMonths is the confirmed integer.
Optional inactivitySignOutPolicy metadata has exactly variant:month_options_v1,
writable:boolean and allowedMonths: a nonempty ordered list of distinct positive
integers containing the confirmed value. The client formats these values through
the existing plural localization. Missing/unsupported/invalid metadata does not
invent choices. The development server supplies1/3/6/12 with selected6 as sample
inputs; the client has no fixed roster, count or business maximum.

The existing authenticated account-actions endpoint accepts operation
setDeviceInactivity with values:{months:<integer>}. It validates only that one
field against its writable supported policy and selected allowed values. Direct
account-menu policy/selection injection remains rejected. Repeating an assignment
is idempotent, including after a lost response. The client then loads account-menu
and requires the confirmed selected value to match. Scope is checked before the
write and before/after readback. Backend owns inactivity measurement, calendar
semantics and actual session termination; the development server stores the
policy but does not claim that production enforcement is implemented.

## Verification and gate

Cover server-driven ordering/values, unsupported input, Cancel/Back, rejected or
lost-response Retry, mismatched readback, changed options, duplicate Save and
late account changes. Verify the source row and the explicitly provisional Sheet
at1x/2x/RTL with full scroll, native Android and the existing motion. The phase
report links actual results. No golden baseline or Phase05/06/07 PASS is inferred.
