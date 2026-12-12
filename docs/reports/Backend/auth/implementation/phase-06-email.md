# Phase 6 — Email sign-in, email registration, email forgot password

Date: 2026-12-12 · Status: **done** (live check deferred) · Read first: [phase-05-phone-registration.md](phase-05-phone-registration.md)
Figma: `20433:179222` (Login with Email) and `20433:179385` (Register with Email): Username, Password, Avatar, Verify Email, Notifications, All Set.

## Scope

Connect the email journeys to the real contract: registration in the Figma order with the password held only in memory (D-463),
sign-in with a code for an email account (D-464), and forgot password by email.

## What changed

| Area | Change | Files |
|---|---|---|
| Registration order | A new email is sent `SendCode {identifier}` at Entry, then the player goes Username, Create Password, Avatar, **Verify Email**, Notifications, All Set. The challenge travels with the journey (`AccountJourney.challenge`). Phone registration keeps verify first. | `presentation/auth_entry_controller.dart`, `journey_support.dart`, `username_screen.dart`, `auth_create_password_screen.dart`, `avatar_screen.dart`, `auth_otp_controller.dart`, `auth_otp_screen.dart` |
| Server draft | Create Password calls `saveEmailDraft`: `SaveUserName`, then `SavePassword` (no avatar, Q-25). No account exists yet. The reset and forced-change `createPassword` call is no longer made for a registration. | `domain/repositories.dart`, `data/repositories.dart`, `data/sources.dart`, `data/remote/users_api_client.dart`, `data/remote/stub_sources.dart` |
| The RAM holder (D-463) | `UsersApiClient` holds the password in one private field from `SavePassword` until the sign-in after the code. It is never persisted, logged, exposed or put in a screen, provider or flow object. It is dropped on a successful sign-in, on logout and when a different registration starts. | `users_api_client.dart` |
| Verify Email | `VerifyCode` creates the account; the held password then signs in (`PlayerLogin`). With no held password nothing is sent and the result is `flowExpired`. After the account exists a retry skips `VerifyCode` (the server consumes the attempt) and only signs in again. The journey then goes on to Notifications. | `users_api_client.dart`, `auth_otp_controller.dart` |
| Resend | A new code is a new server attempt without the draft: the data layer saves the username and password again for it, from the held values. | `users_api_client.dart` (`resendEmailRegistrationCode`), `auth_otp_controller.dart` |
| No resume | An email registration cannot resume after a restart (the password is gone); `GET Current` with an `emailMasked` is ignored and the player starts again from Entry. | `users_api_client.dart` |
| Email code sign-in (D-464) | `ResolvePlayerIdentifier.canUseOtp` for an email gives `EmailAccountStatus.registeredWithCode`; the Password screen offers the same provisional action; the OTP screen finishes with `PlayerLogin` method 2 (`EmailCodeFlowResult`). | `domain/models.dart`, `auth_flow.dart`, `auth_password_controller.dart`, `data/*` |
| Email forgot password | `requestReset`, `resendReset`, `verifyReset` and `createPassword` use the P4 reset calls with the email as identifier. | `data/remote/stub_sources.dart` |
| Messages | `ambiguousIdentifier` (an email shared by two verified accounts) has its own EN and FA text; the "already registered" text now covers a number or an email. | `auth_messages.dart`, `auth_entry_screen.dart`, `l10n/*` |
| Development fake | The dev sources implement the new methods; the local setup keeps the email draft in memory and makes the local account after the code, so the whole dev journey still works in the new order. | `data/fake/*` |
| Test doubles | `test/support/auth_defaults.dart` (two mixins) gives the doubles default answers for the new methods. | `test/support/*` |
| Decision | D-468. | `docs/agents/registers/decisions.md` |

## Tests and gates

| File | Tests | Covers |
|---|---|---|
| `test/features/auth/users_email_p6_test.dart` (new, real client + `UsersBackendFake`) | 17 | email availability and the ambiguous case; the full journey in the Figma order with the password going only to `SavePassword` and `PlayerLogin` (never `Complete`); no avatar in the draft; the holder is single use; no draft means nothing is sent; a restart refuses verify and resumes nothing; a resend re-saves the draft and invalidates the old code; no invented draft on an early resend; an expired code is never sent; a taken username and a weak password keep no draft; a registered email is refused at the send; a failing sign-in after the account exists keeps the password for exactly one retry that skips `VerifyCode`; logout drops the holder; email code sign-in (method 2, no password); email forgot password (password sent once) |
| `test/features/auth/email_registration_flow_test.dart` (new, widgets) | 7 | create password saves the draft and never completes (EN and FA) and keeps the challenge; the email avatar step goes to Verify Email while the phone avatar step skips it; a verified code finishes the registration and opens Notifications; a wrong code finishes nothing; the whole journey in the Figma order through every screen to Home |
| `test/features/auth/password_code_sign_in_test.dart` | +4 | email accounts offer, or do not offer, the code action; tapping it opens the code screen with an `EmailCodeFlowResult`; a failed send stays on Password |
| `controller_test.dart`, `integration_contract_test.dart` | updated | the new-email result is an `AccountJourney` at Username; `codeSignIn` for the new status; Entry on a new email shows Username |

| Gate | Result |
|---|---|
| `dart format --set-exit-if-changed lib test tool` | pass (1194 files, 0 changed) |
| `flutter analyze lib test` | pass, no issues |
| `dart run tool/check_architecture.dart` | pass |
| `dart run tool/registry/check.dart` | pass |
| `dart run tool/agents/sync_agent_files.dart --check` | pass |
| `flutter test --concurrency=1` (whole suite) | **2662 passed, 10 skipped, 0 failed** (exit 0, 7 min 53 s) |

## Deviations and residual risk

- **The code is sent before the username and password.** The backend needs a challenge to save a draft, so `SendCode` happens at Entry
  while the player still chooses a name and password. The code lives 5 minutes; a slow player resends (the draft is re-saved
  automatically). This follows from the contract, not from a choice.
- **No resume for email registration** after the app dies; the player starts again.
- **Email OTP delivery is not exercised live** (Notification sends the code by email; the dev sender there is a test sender).
- The password is sent twice for an email registration (`SavePassword`, `PlayerLogin`) and three times when the code is resent
  once (`SavePassword` again for the new attempt); this is the cost of D-463 and the server draft design.
- The segmented OTP field and SMS autofill still assume one letter plus five digits; the email code uses the same format.

## Findings closed

D-AUTH-12 (email registration, email forgot password), D-AUTH-03 for email accounts, D-AUTH-13 (ambiguous identifier message).

## Open items and hand-over to P7

1. P7 is the session lifecycle: one remote teardown (logout, 401, account deletion), scope from `Me`, the startup gate waiting for the
   `Me` probe, and the notification-route hardening. It touches `lib/app/lifecycle/**` and `lib/app/bootstrap.dart`, which are in the locked
   list (D-376): check `git status` and the locked list first and keep the edits minimal.
2. D-AUTH-11 (a session exists before Avatar and Notifications on the phone path) moves to P7 with a small durable, non-sensitive marker
   read by the startup gate. For email the session opens at Verify Email, just before Notifications.
3. The account-deletion and password-change flows remain fake-only (not in this scope).
4. Q-25 (avatar model) is still open.
