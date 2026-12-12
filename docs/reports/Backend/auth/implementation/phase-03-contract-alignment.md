# Phase 3 — Contract alignment (rules, OTP shape, errors)

Date: 2026-12-12 · Status: **done** (live check deferred; two planned items moved to P4, see below)
Read first: [phase-02-token-layer.md](phase-02-token-layer.md)

## Scope

Make the client's validation, code handling and error mapping match the backend code (D-461), without changing any screen's
layout. Closes audit findings D-AUTH-01, D-AUTH-06, D-AUTH-13 (mapping side), D-AUTH-14, D-AUTH-17 and the code-shape part of
`07-otp-verification.md` §6.

## What changed

| Area | Change | Files |
|---|---|---|
| Password rule (D-AUTH-01) | 8 to 128 characters counted as runes (so an emoji is one character), at most 256 UTF-16 units; a digit is any Unicode decimal digit (Persian and Arabic-Indic count); mixed case stays ASCII; a symbol is any character that is neither a letter nor a digit (a Persian letter is **not** a symbol); the common-password check stays with the server (`PASSWORD_RULE`). | `presentation/password/password_rules.dart` |
| Username rule (D-AUTH-06) | 3 to 16 characters, a letter first (`^[a-z][a-z0-9]{2,15}$` on the wire). The stale comment that claimed `{4,19}` is gone. | `domain/models.dart` |
| Rule copy | EN and FA strings for the password length rule, the username rule and the "too short" line now say 8–128 and 3–16. Logged as erratum **E-163** and designer request **R-152**, because Figma still shows 11–128 and 5–20. Localizations regenerated with `flutter gen-l10n`. | `l10n/app_en.arb`, `l10n/app_fa.arb`, `lib/l10n/generated/*` |
| Mobile normalization (D-AUTH-17) | Parentheses are stripped with the other separators, and `98` is a prefix when the value is 12 characters, as in the backend. | `domain/identifier.dart` |
| Username sign-in (D-465) | `UsernameSignIn` (disabled, `enabled == false`) holds the wire shape `^[a-z0-9_.]{3,100}$` and normalization; no screen reads it. The Entry classifier still rejects usernames. | `domain/identifier.dart` |
| OTP digits | For a real challenge (it has a `codePrefix`), the field value is turned into the digits only if it is exactly `codeDigits` ASCII digits (Persian and Arabic-Indic digits normalized); anything else is never produced. The prefix-less development fake keeps alphanumeric codes. | `domain/player_sms_code.dart` |
| OTP send guard | `_fullCode` throws `invalidCode` **before any request** when the challenge has no known prefix or the digits are not ASCII digits (a malformed code burns a server attempt). | `data/remote/users_api_client.dart` |
| `Current` expiry (D-AUTH-14) | `parseUsersTime`: a value with `Z` or an offset is exact; a value without a zone is Iran wall-clock time (UTC+3:30) and is converted. Used by registration resume. | `data/remote/users_time.dart`, `users_api_client.dart` |
| Fault mapping (D-AUTH-13) | `faultFor` maps every backend code. New faults: `contactRegistered`, `ambiguousIdentifier`, `usernameTaken`, `credentialsChanged`, `flowExpired`, `passwordRule`, `onBreak`. A 503 is a server fault even with `Retry-After` (`AUTH_UNAVAILABLE`). Screens present them like the family they came from, so nothing visible changes yet; each failure carries a `reason` for the phase that adds its own message. | `data/sources.dart`, `users_api_client.dart`, `data/repositories.dart` |

## Tests and gates

New or rewritten tests:

| File | Tests | Covers |
|---|---|---|
| `test/features/auth/users_contract_p3_test.dart` (new) | 40 | the `faultFor` matrix (29 codes), `parseUsersTime` (zone, offset, Iran local, UTC result), the real `UsersApiClient` against `UsersBackendFake` (resume expiry, prefix plus digits on the wire, nothing sent for letters or an unknown challenge, wrong code then five wrong codes, username taken, one PlayerLogin per sign-in), username constants, fake and client agree on the username rule |
| `test/features/auth/password_rules_test.dart` | rewritten | 8–128 by runes, 256 units, emoji, symbol rule, Persian letter and digit, mixed case |
| `test/features/auth/identifier_test.dart` | extended | backend normalization variants, username sign-in disabled |
| `test/features/auth/player_sms_code_test.dart` | extended | digits-only rule, Persian digits, fake without prefix |
| `test/features/auth/username_screen_test.dart`, `password_strength_test.dart`, `users_api_client_test.dart` | updated | new limits and copy, `flowExpired` mapping |

| Gate | Result |
|---|---|
| `dart format --set-exit-if-changed lib test tool` | pass (1180 files, 0 changed) |
| `flutter analyze lib test` | pass, no issues |
| `dart run tool/check_architecture.dart` | pass |
| `dart run tool/registry/check.dart` | pass |
| `dart run tool/agents/sync_agent_files.dart --check` | pass |
| `flutter test --concurrency=2` (whole suite) | see "Whole-suite evidence" below |

## Deviations (moved to P4, where the same screens are touched)

1. **Client-side expiry check before verify** (S-AUTH, audit 07 §6): the OTP controller still lets an expired code go to the
   server, which answers `INVALID_OR_EXPIRED_CODE`. Moved to P4 with the login-OTP work.
2. **SMS autofill and the segmented field** stay tied to "one letter + dash + 5 digits"; the Figma OTP field has no other shape.
   Any other configured format uses the plain field, now with the digits-only guarantee above. Generalizing the segmented
   field is a design-system change and is recorded as a risk, not done.
3. **Messages for the new reasons** (ambiguous identifier, contact already registered, username taken, credentials changed,
   password rule, on break with the server text) need ARB strings and screen wiring. They ship with the screens that use them:
   P4 (sign-in, reset, OTP), P5 (registration).

## Residual risk

- Figma copy (E-163/R-152) differs from the app until the designer updates the frames.
- Password strength is judged locally with a simpler "common password" rule (none); the server decides, and `PASSWORD_RULE`
  returns its flags in `data`. P4/P5 read those flags.

## Findings closed

D-AUTH-01, D-AUTH-06, D-AUTH-14, D-AUTH-17; D-AUTH-13 (mapping; messages in P4/P5); the OTP code-shape and prefix-less-send
risks of audit 07 §6.

## Open items and hand-over to P4

1. P4 touches Entry, Password, OTP and Welcome Back (`lib/features/auth/src/presentation/*`, `users_api_client.dart`). It must:
   - honour `canUseOtp` (the Resolve mapping at `users_api_client.dart` `_rememberIdentifier` sends every existing account to
     the password screen);
   - add the client expiry check, the `ON_BREAK` message with the server text, and messages for `credentialsChanged`;
   - use `UsersBackendFake` for the controller and screen tests it adds.
2. `l10n/app_en.arb`, `app_fa.arb` and `lib/l10n/generated/**` are modified by other sessions: keep edits minimal and regenerate
   with `flutter gen-l10n`.
3. Locked-file note: `lib/app/lifecycle/**` and `lib/features/player_profile/**` (D-376) are not part of P4.
4. Live check pending (backend not running here).

## Whole-suite evidence

The machine was unstable for whole-suite runs during this phase (other sessions were also running tools; two of my own runs
overlapped for a while, which I stopped and then avoided). Results, all on the same code:

| Run | Result |
|---|---|
| Targeted suites (`test/features/auth`, `test/app`, `test/core`, `test/support`, `test/shared`, `test/tool`), nothing else running | **1236 passed, 2 skipped, 0 failed** (exit 0) |
| Full suite, clean run (nothing else running) | 2588 passed, 10 skipped; **2 "did not complete"** in `test/features/player_profile/p6_otp_capture_test.dart` (the last two tests the runner was on when it ended); the same file passes alone (2 / 2) |
| Full suite, earlier runs | each lost a different, unrelated heavy widget file to "did not complete" or a VM access violation (`games_component_previews_test`, `shop_accessibility_matrix_test`, `settings_phase03_routes_test`, `keyboard_focus_test`, `architecture_test` load); every one of those files passes alone |

Reading: the failures are test-process terminations in unrelated files, not assertion failures, and not in code this phase
touched. P1 and P2 had clean full runs (2493 and 2524 passed). P4 re-runs the full suite and the same files are checked alone
if the instability returns.
