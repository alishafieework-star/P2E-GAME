# Phase 2 — Token layer hardening (native)

Date: 2026-12-12 · Status: **done** (live check deferred) · Read first: [phase-01-safe-build-config.md](phase-01-safe-build-config.md)

## Scope

The shared transport and its secure store are the foundation of every authenticated request. P2 makes them robust and
honest about cookie lifetime. Closes T-01 to T-05 and T-11 of `09-auth-token-foundation.md`, and S-TOK-03/04/07/08/09/10,
S-NET-04, S-CODE-03 (redaction part) of `security/11-security-audit.md`.

## What changed

| Area | Change | Files |
|---|---|---|
| Storage failures (T-01, S-TOK-10) | `SecureSessionCookieStore.readAll` catches every storage error and corrupt data, deletes the key and reads as signed out. `IoJsonTransport._restore` never throws (store error: log the type, clear, start signed out). | `secure_session_cookie_store.dart`, `json_http_transport.dart` |
| iOS Keychain (T-05, S-TOK-03) | `defaultStorage` uses `KeychainAccessibility.first_unlock_this_device`, `synchronizable: false` (no backup migration, no iCloud Keychain); Android keeps EncryptedSharedPreferences. | `secure_session_cookie_store.dart` |
| Reinstall purge (T-05, S-TOK-04) | `FirstRunPurgingCookieStore` clears the store on the first launch of an install (marker in SharedPreferences, which the OS wipes on uninstall). A marker failure never purges and never throws. The product store provider is wrapped with it. | `first_run_cookie_store.dart` (new), `transports.dart` |
| Cookie lifetime (T-04, S-TOK-08) | `persistSessionCookies: false` in the product provider: a cookie without `Max-Age` or `Expires` (remember off) stays in memory and is never written. Persisted cookies carry an expiry (`_expires` entry per host); expired ones are dropped, and removed from the store, at restore. Legacy stored cookies with no expiry are dropped once (pre-release). `Max-Age` is read (and wins over `Expires`); `Max-Age=0` and empty values delete. Development and test transports keep the old "persist everything" default. | `session_cookie_store.dart`, `json_http_transport.dart` |
| Rotation (T-02, S-TOK-07) | A response that arrives after the caller's timeout is still read: its `Set-Cookie` is absorbed and the body drained. | `json_http_transport.dart` (`_absorbLate`) |
| 401 handling (T-03, S-TOK-09) | A 401 ends the session only for `errorCode` `SESSION_INVALID` or an unknown/empty body (older servers), and only while the token the request carried is still the current token (or the response itself removed it). `AUTH_ERROR`, `INVALID_CREDENTIALS` and 503 keep the session; a stale request cannot wipe a rotated token. | `json_http_transport.dart` |
| Redirects (T-11, S-NET-04) | `followRedirects = false`: a 3xx is returned as is and no cookie reaches another host. | `json_http_transport.dart` |
| Logging (S-CODE-03) | Redaction keys now include `code`, `ticket`, `challenge`, `cookie`, `session`, `username`, `current`; JSON-text redaction adds `currentPassword`, `changeTicket`, `ticket`, `challengeId`, `code`, `userName`. | `core/diagnostics/app_logger.dart` |

No change to the public shape of `JsonHttpTransport`, to `UsersApiClient`, or to any screen.

## Tests and gates

New tests (27), all pass:

| File | Tests | Covers |
|---|---|---|
| `test/app/platform/token_layer_test.dart` | 13 | session vs persistent cookies, restore with a clock, `Expires`, `Max-Age=0`, legacy store entries, failing store read, the durable-write rule (a failed write never publishes the new token), the 401 matrix (SESSION_INVALID, empty body, AUTH_ERROR, INVALID_CREDENTIALS, 503, stale token), late `Set-Cookie` after a timeout, no redirect |
| `test/app/platform/secure_session_cookie_store_test.dart` | 10 | storage options, allowed names and the expiry entry, empty jar, keystore failure, corrupt JSON, failing delete, first-run purge (first run, later runs, marker failure, write before read, clear) |
| `test/app/platform/transports_provider_test.dart` | 3 | product transport is `persistSessionCookies: false`, default store is wrapped by the purge, 401 reaches the session controller |
| `test/core/diagnostics/app_logger_redaction_test.dart` | 1 | the new redaction keys |

| Gate | Result |
|---|---|
| `dart format --set-exit-if-changed lib test tool` | pass (1178 files, 0 changed) |
| `flutter analyze lib test` | pass, no issues |
| `dart run tool/check_architecture.dart` | pass |
| `dart run tool/registry/check.dart` | pass |
| `dart run tool/agents/sync_agent_files.dart --check` | pass |
| `flutter test --concurrency=2` (whole suite) | **2524 passed, 10 skipped, 0 failed** (exit 0, 4 min 18 s) |

## Deviations and residual risk

- **Durable write rule kept (D-311).** A first design swallowed a failed store write and kept the rotated token in memory. The
  existing test `session_request_cancellation_test.dart` (a failed durable write must not publish new credentials) rejected it,
  and it is right: memory and store must never hold different credentials (account-switch integrity). The failure propagates as
  before; only read failures became non-fatal.
- The shared test fake `test/support/dev_session_http_client.dart` gained a `followRedirects` setter; the transport now sets it.

- **Rotation lost with no response at all** (a socket error or a timeout before headers, where the server did rotate) cannot be
  recovered by the client. Mitigations now in place: late absorb after a timeout, and a 401 `AUTH_ERROR` or a stale 401 no longer
  signs the player out. A real `SESSION_INVALID` after the 30 s grace period still does. Live observation will show how often
  this happens (Q-02 of the open items).
- **Legacy stored sessions** (before P2) are dropped once at the first start of the new build, because their lifetime is unknown.
- The iOS accessibility change applies to newly written items; items written by an older build are removed by the first-run
  purge. Not run on a device (no iOS device here).
- WebView cookies and storage are still not cleared at logout in remote mode (P7).

## Findings closed

T-01, T-02 (partly: late absorb), T-03, T-04, T-05, T-11; S-TOK-03, S-TOK-04, S-TOK-07 (partly), S-TOK-08, S-TOK-09, S-TOK-10,
S-NET-04, S-CODE-03 (redaction).

## Open items and hand-over to P3

1. P3 is contract alignment in the auth feature (`lib/features/auth/src/domain/*`, `presentation/password/password_rules.dart`,
   `users_api_client.dart` fault mapping, ARB messages). It must keep all P0 to P2 tests green.
2. Use `UsersBackendFake` (`test/support/users_backend_fake.dart`) for the new client tests. The existing
   `users_api_client_test.dart` still uses a scripted transport with the old base path; migrate its cases as P3 touches them.
3. Locked files for P3: `l10n/app_en.arb` and `lib/l10n/generated/**` are in the locked list and are modified by other sessions;
   add keys with minimal edits and regenerate the localizations, never hand-edit generated files.
4. Live check still pending: needs the backend (see P0 report, open item 1).
