# Phase 4 — Phone sign-in, code sign-in, phone forgot password

Date: 2026-12-12 · Status: **done** (live check deferred) · Read first: [phase-03-contract-alignment.md](phase-03-contract-alignment.md)
Figma: `20433:178592` (phone login) frames Password, Welcome Back, Forgot Password; no frame for code sign-in (R-151).

## Scope

Connect the existing-account journey to the real contract: password sign-in with the backend's answers, the new provisional
"Sign in with a code instead", and forgot password (OTP, new password, session) for a phone number. Email variants are P6.

## What changed

| Area | Change | Files |
|---|---|---|
| Code sign-in availability (D-464) | `ResolvePlayerIdentifier.canUseOtp` is no longer thrown away: a new `PhoneAccountStatus.registeredWithPasswordAndCode` (existing account that can receive a code) and `PhonePasswordFlowResult.codeSignIn`. Entry still opens the Password screen for every existing account (Figma). | `domain/models.dart`, `data/remote/users_api_client.dart` (`_rememberIdentifier`), `presentation/auth_entry_controller.dart`, `presentation/auth_flow.dart` |
| "Sign in with a code instead" | A text action on the Password screen, shown only when `codeSignIn` is true. It sends `SendPlayerLoginCode`, opens the existing OTP screen and finishes with `PlayerLogin` method 2 (no password), then Welcome Back and Home as before. Provisional style = the forgot-password link (R-151). | `password/widgets/code_sign_in_action.dart` (new), `auth_password_screen.dart`, `auth_password_controller.dart` (`signInWithCode`) |
| Forgot password, phone | `sendResetCode`, `verifyResetCode`, `createPassword` call `SendPlayerPasswordResetCode`, `VerifyPlayerPasswordResetCode` and `ResetPlayerPassword` (D-466). The server returns no challenge, so the client builds one: id `reset:<identifier>`, last seen format (fallback `P-`/5), a 60 s countdown it runs itself, expiry now + 5 min, masked destination. The one-time ticket lives only in memory. `ResetPlayerPassword` opens the session, so the new password is sent once. | `data/remote/users_api_client.dart`, `data/remote/stub_sources.dart` |
| Forced change (D-AUTH-15) | `createPassword` picks the call by ticket: reset ticket, else change ticket, else the registration no-op. An earlier registration in the same process can no longer skip `ChangeInitialPassword`. | `users_api_client.dart` |
| Code expiry | Verify never sends a code after the challenge's own expiry; a new `codeExpired` fault shows "This code has expired. Get a new one." | `users_api_client.dart` (`_fullCode`), `data/sources.dart`, `data/repositories.dart`, `auth_messages.dart` |
| Messages | New `AuthMessage` values and EN/FA strings: code sign-in action, credentials changed, account on a break, code expired. `reason` from P3 drives them: `credentials_changed`, `on_break`. | `auth_messages.dart`, `auth_entry_screen.dart` (`message`), `l10n/app_en.arb`, `app_fa.arb`, `lib/l10n/generated/*` |
| Rate limit (D-AUTH-18) | A 429 locks Entry Continue for `Retry-After`; editing the number does not lift it. | `auth_entry_controller.dart` |
| Client clock | `UsersApiClient({clock})` is a test seam for expiry checks. | `users_api_client.dart` |
| Decision | D-466. | `docs/agents/registers/decisions.md` |

## Tests and gates

New tests (all pass):

| File | Tests | Covers |
|---|---|---|
| `test/features/auth/users_login_p4_test.dart` (new, real client against `UsersBackendFake`) | 18 | code sign-in availability for three account kinds; PlayerLogin method 2 body (no password, full code, remember); expiry never sent; five wrong codes then the right one fails; resend gets a new request id; an account without a verified contact cannot request a code; reset send/verify/new password (session opened once, no PlayerLogin); weak password keeps the ticket; unknown number looks identical then fails at verify; resend after cooldown; verify without a send; reset expiry; reset reuses the last code format; forced change after a registration; 503 does not clear the session |
| `test/features/auth/password_code_sign_in_test.dart` (new, widgets) | 7 | action only for `codeSignIn`, EN and FA, text scale 2 in Persian, tap opens the OTP screen with a login (non-registration) flow, Login and password field stay |
| `test/features/auth/controller_test.dart` | +2, 1 updated | 429 lock and unlock, no lock without Retry-After, `codeSignIn` for the new status |
| `test/features/auth/users_api_client_test.dart` | updated | clock pinned for scripted responses; reset no longer "not configured" |

| Gate | Result |
|---|---|
| `dart format --set-exit-if-changed lib test tool` | pass (1189 files, 0 changed) |
| `flutter analyze lib test` | pass, no issues |
| `dart run tool/check_architecture.dart` | pass |
| `dart run tool/registry/check.dart` | pass |
| `dart run tool/agents/sync_agent_files.dart --check` | pass |
| `flutter test test/features/auth` | 579 passed before the new tests; the new tests pass (see above) |
| `flutter test --concurrency=2` (whole suite) | 2524 passed, then the test process was lost on `settings_phase03_routes_test.dart` ("did not complete"; the file passes alone, 100 / 100, twice) |
| `flutter test --concurrency=1` (whole suite) | **2618 passed, 10 skipped, 0 failed** (exit 0, 7 min 55 s) |

## Deviations and residual risk

- **OTP screen for reset shows the generic reset copy.** The server gives no delivery status, so a number that does not exist
  looks the same; the player learns at verify (`RESET_CODE_INVALID`). This is the backend's anti-enumeration design.
- **The format assumption for reset** (`P-`/5 when no challenge was seen) matches today's Notification config but is not
  confirmed by the server per request (open question Q-17).
- **The segmented OTP field and SMS autofill** still assume one letter plus five digits (P3 note).
- The messages for ambiguous identifier, contact registered and username taken ship with P5/P6 where they occur.
- Not run live: the backend is not reachable on this machine.

## Findings closed

D-AUTH-03 (OTP sign-in reachable), D-AUTH-12 (phone forgot password), D-AUTH-15 (forced change skipped), D-AUTH-18 (Entry
429), D-AUTH-09 in part (503 is a server fault; the Welcome Back `Me`/`Mine` failure is a retryable error), D-AUTH-13 for the
messages used here.

## Open items and hand-over to P5

1. P5 touches the phone registration screens (`verify`, `username`, `create-password`, avatar, notifications, All Set) and
   `completeRegistration`. It must use the RAM password holder (D-463): the registration password is sent by `Complete` and
   then by `PlayerLogin`; screens keep only derived flags.
2. P5 must verify the contract of `POST player/profile/SelectAvatar` (request shape) from the backend controller
   (`persons/.../PlayerProfile_Controller/Set.cs`) and extend `UsersBackendFake` with it.
3. P5 adds messages for `contactRegistered`, `usernameTaken` and `passwordRule` (EN and FA).
4. Remove the invented 3,500 welcome bonus on All Set.
5. Keep running only one `flutter test` process at a time; overlapping runs caused crashes in earlier phases.

## Note on the whole-suite gate on this machine

At `--concurrency=2` the heavy widget files intermittently lose their test process (a Dart VM access violation or a "did not
complete" batch), a different file each time, and always a file that passes alone. At `--concurrency=1` the same code passes
completely (2618 passed). From P5 on, the full-suite gate is recorded at `--concurrency=1`; a concurrency-2 run is added when
the machine is quiet.
