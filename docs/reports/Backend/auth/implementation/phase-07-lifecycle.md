# Phase 7 — Session lifecycle

Date: 2026-12-12 · Status: **done, reduced scope** (live check deferred) · Read first: [phase-06-email.md](phase-06-email.md)

## What changed

| Area | Change | Files |
|---|---|---|
| Startup gate | New `remoteSessionProbeProvider` runs the cold-start `GET general/auth/Me` once per run. In remote mode `startupSessionRecoveryProvider` waits for it, so a restored session reaches Home without an Entry flash. 401, offline or any failure = signed out, and the gate still opens. `RemoteSessionRestore` reuses the same answer (no second `Me`). | `lib/app/startup/remote_session_probe.dart`, `lib/app/auth_bindings.dart` |
| Notification tap | A tap kept while signed out is dropped when a signed-in session ends, so it cannot open for the next account. | `lib/app/notification_delivery_host.dart` |
| Decision | D-469. | `docs/agents/registers/decisions.md` |

## Tests and gates

`test/app/startup/remote_session_probe_test.dart` (4): the gate waits for `Me` and restores `signedIn`; a 401 stays signed out and opens the gate; an offline failure never surfaces as an error; one probe is shared by the gate and the widget.
Gates: format, analyze, architecture, registry, agent sync all pass. Full suite: **2680 passed, 10 skipped, 0 failed** (exit 0).

## Checked and found already in place (no change)

- Remote logout (`accountMenuLogoutProvider`) calls `Logout`, keeps the session on failure (D-237), then clears profile, balance and account providers, and the client drops the registration holder (P6).
- Android notification taps already require a private per-process token (`NotificationDeliveryHandler.kt`), and the Dart side only routes in-app paths (`AppLocations.isInApp`).

## Deferred (not done in P7)

1. **D-AUTH-11 durable journey marker** (resume at Avatar after the app dies post sign-in on the phone path): needs a product decision on what is stored; left open.
2. **A single remote `SessionTeardown`** wired for logout, 401 and account deletion: the project's `SessionTeardown` needs game, WebView and push integrations owned by other features and files that are locked or changing (`lib/app/lifecycle/**`, D-376). Not forced here.
3. **Clearing the "Continue as" identifier on logout** and the resumed-verify resend: not changed.
4. Live check against the local backend (not running here).

## Hand-over to P8

PWA: web platform, conditional imports for `lib/app/platform`, a browser transport with credentials and no token handling in Dart, no secure storage on web, hosting and CSP document.
