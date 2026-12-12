# Phase 5 — Phone registration

Date: 2026-12-12 · Status: **done, with one open owner decision (avatar model, Q-25)** · Live check deferred
Read first: [phase-04-phone-signin-and-reset.md](phase-04-phone-signin-and-reset.md)
Figma: `20433:178755` Register with Phone: Verify, Create Username, Create Password, Pick Avatar, Allow Notifications, All Set.

## Scope

Make the phone registration journey correct against the Users contract, keep the owner's rule that the password is never
retained and is sent only when needed, and fix the resume and invented-value defects found in the audit.

## What changed

| Area | Change | Files |
|---|---|---|
| Resume after a restart (D-AUTH-04, High) | The server `step` is the last COMPLETED step. The old mapping was one step behind. Now: 1 → Verify (with the challenge), 2 → Username, 3 → Create Password (with the username), 4 → nothing to resume (the account exists; sign in from Entry). | `lib/app/startup/remote_session_probe.dart` (`resumeFlowFor`), `data/remote/users_api_client.dart` (doc) |
| Resumed Verify | A resumed registration at Verify no longer ends at Welcome Back: a verified code leads to Username. | `presentation/auth_otp_controller.dart` |
| Sign-in after `Complete` | A masked mobile (`***4567`) is never used as an identifier. With no real mobile known (a resumed flow) the new account signs in by the username it just registered. A masked email is rejected the same way. | `users_api_client.dart` (`_loginIdentifier`) |
| Password handling (D-463) | The password is a local argument of one submit: `SaveUserName`, then `Complete`, then `PlayerLogin`. It is sent exactly twice, never in a header, never to another endpoint, and no screen, provider or flow object keeps it (verified by tests). | `users_api_client.dart` |
| Welcome bonus (D-AUTH-08) | The invented `3,500` is gone. All Set shows the bonus row only when `WelcomeOfferRepository` returns a server offer; with none (remote today) the row is absent. | `presentation/account_journey_screens.dart` |
| Messages | `contactRegistered`, `usernameTaken` and `passwordRejected` now have their own EN and FA text and are chosen by the `reason` from P3. | `auth_messages.dart`, `auth_entry_screen.dart`, `l10n/*`, `lib/l10n/generated/*` |
| Decision | D-467. | `docs/agents/registers/decisions.md` |
| Open question | Q-25 avatar model. | `docs/reports/Backend/auth/06-open-questions.md` |

## The avatar (needs the owner)

The app's Pick Avatar screen chooses a local character (12) and theme (6) that the device draws. The server keeps one avatar id
(built-in 1–10, or an uploaded id) and `POST player/profile/SelectAvatar {id}` / `GET player/profile/Avatars` work on that
catalog. These are two different models, and mapping them is a product and art decision, not a code detail. So nothing is
sent: `Complete` carries no `idAvatar` (the server default, 1, is stored) and the chosen avatar stays on the device. See Q-25
for the options. The `Complete` body is asserted to contain only `challengeId` and `password`.

## Tests and gates

| File | Tests | Covers |
|---|---|---|
| `test/features/auth/users_registration_p5_test.dart` (new, real client + `UsersBackendFake`) | 10 | the password goes to `Complete` and `PlayerLogin` only (and never in headers); the order SaveUserName, Complete, PlayerLogin; the sign-in uses the real mobile and `remember`; no avatar in `Complete`; taken username, weak password and registered contact map to their faults; the resume mapping for every step; a verified registration resumes at step 2 and finishes by username; a username-saved one resumes at step 3 and finishes; a finished registration has nothing to resume; an expired flow cookie ends the resume; the failure message reasons |
| `test/features/auth/all_set_bonus_test.dart` (new, widgets) | 5 | no offer hides the bonus (EN and FA, no `3,500`), a server offer shows its own amount, All Set still reaches Home without an offer |

| Gate | Result |
|---|---|
| `dart format --set-exit-if-changed lib test tool` | pass (1191 files, 0 changed) |
| `flutter analyze lib test` | pass, no issues |
| `dart run tool/check_architecture.dart` | pass |
| `dart run tool/registry/check.dart` | pass |
| `dart run tool/agents/sync_agent_files.dart --check` | pass |
| `flutter test --concurrency=1` (whole suite) | **2633 passed, 10 skipped, 0 failed** (exit 0, 8 min 15 s) |

## Deviations and residual risk

- **Session timing (D-AUTH-11) is not changed here.** The session still opens at Create Password (`Complete` then `PlayerLogin`),
  before Avatar and Notifications. If the app is killed on those two screens, the next start finds a valid session and goes to Home.
  The fix needs a small durable, non-sensitive marker read by the startup gate; it belongs with the startup gate work in P7.
- **SaveUserName still happens at Create Password**, not at the Username Continue (D-152 keeps it with `Complete`); the Username
  screen uses `CheckUserName`. The budget of 30 requests per IP per 15 minutes is respected by the existing 450 ms debounce, but a
  very long typing session could still approach it; the server answers 429, which the screen shows.
- **A resumed Verify cannot resend its code** (only a masked mobile is known); the player goes back to Entry and starts again.
  This is a rare path; tracked for P7.
- Not run live: the backend is not reachable on this machine.

## Findings closed

D-AUTH-04 (resume), D-AUTH-08 (invented bonus), D-AUTH-13 (messages for registration), the password "sent once" finding for the
phone path (compliant: two sends, none retained). D-AUTH-10 (avatar) is **open by owner decision (Q-25)**; D-AUTH-11 moves to P7.

## Open items and hand-over to P6

1. P6 is email: Resolve of an email, `SendCode {identifier}`, `SaveUserName`, `SavePassword`, `VerifyCode`, then `PlayerLogin`.
   Here the password must be held in memory from Create Password until the sign-in (the order in Figma has Avatar and Verify Email
   after it): build the single-use RAM holder of D-463 (no persistence, no logging, wiped on success and on leaving the flow).
2. A resend of the email code starts a new attempt without the draft: save the username and password again for the new challenge.
3. Email forgot password reuses `sendResetCode` / `verifyResetCode` / `createPassword` (P4) with the email as identifier.
4. Q-25 remains open: P6 must not send an avatar either.
5. One `flutter test` process at a time, full suite at `--concurrency=1`.
