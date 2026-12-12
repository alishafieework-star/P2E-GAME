# Phase 0 — Baseline, decisions, contract fixture, live backend

Date: 2026-12-12 · Status: **done for the offline scope; live backend blocked (needs the owner)**

## Scope

Decisions and registers, the client-facing contract document, a contract-faithful fake of the Users backend for tests,
baseline gates, and a check of the local backend.

## What changed

| File | Change |
|---|---|
| `docs/agents/registers/decisions.md` | D-461 (program and contract authority), D-462 (PWA is an MVP target, same-origin), D-463 (registration password only in a RAM holder), D-464 (provisional OTP sign-in for existing accounts), D-465 (username sign-in prepared, disabled) |
| `docs/agents/registers/designer-requests.md` | R-151: design for "Sign in with a code instead" |
| `docs/api/auth/README.md` | Client-facing auth contract (transport, actions, flows, OTP rules, validation, errors, rate limits) |
| `test/support/users_backend_fake.dart` | `UsersBackendFake`, an in-process `JsonHttpTransport` that follows the real backend code |
| `test/support/users_backend_fake_test.dart` | 36 contract tests of the fake |
| `docs/reports/Backend/auth/implementation/README.md` | Phase status table |

No product code (`lib/`) changed. Backend, reference web front and Figma were not touched.

## The fake (`UsersBackendFake`)

- Paths and the `{status,data,message,errorCode}` envelope of the real API; `Retry-After`; Guid model binding (a malformed
  Guid is a 400 with no `errorCode`).
- Origin and `X-Player-Auth` guard (`requireOrigin: false` models a browser).
- `PlayerPreAuth` flow cookie (900 s, minted when missing or expired), `AuthToken` / `AuthRemember`, rotation, revocation,
  `AUTH_ERROR` and `AUTH_UNAVAILABLE` switches; every cookie event is recorded in `cookieEvents`.
- OTP: `P-` + 5 digits, 300 s life, 5 attempts then a dead challenge (429, Retry-After 900), a 60 s resend cooldown, `requestId`
  replay and conflict, an old challenge invalidated by a newer send, and the early-resend hazard (the refused attempt becomes the
  newest, so the still-valid code stops working). Prefix is case-sensitive; Persian digits and outer spaces are normalized; a
  malformed code burns an attempt.
- Login (password and code), forced password change, forgot password (send reveals nothing, ticket, reset opens the session),
  phone registration (`SendCode`, `VerifyCode`, `CheckUserName`, `SuggestUserNames`, `SaveUserName`, `Complete`, `Current`)
  and email registration (draft, `SavePassword`, `VerifyCode` creates the account, a resend loses the draft).
- Password policy, username rule, mobile normalization and the optional IP budget as in the backend.
- Manual clock (`advance`), `sentCodes` / `lastCode`, and `calls` for assertions.
- Not modelled yet: `player/profile/SelectAvatar` (its request shape is unverified; P5 verifies it from the backend
  controller and extends the fake).

## Tests and gates

| Gate | Result |
|---|---|
| `dart format --set-exit-if-changed lib test tool` | pass (1172 files, 0 changed) |
| `flutter analyze lib test` | pass, no issues |
| `dart run tool/check_architecture.dart` | pass |
| `dart run tool/registry/check.dart` | pass |
| `dart run tool/agents/sync_agent_files.dart --check` | pass (36 generated files up to date) |
| `flutter test test/support/users_backend_fake_test.dart` | **36 / 36 pass** |
| `flutter test --concurrency=2` (whole suite) | **not green at baseline, see below** |

### Baseline of the whole suite (before any change by this program)

The full run was recorded on the working tree as found (53 modified or untracked files from other sessions).
- 2025 tests passed, 10 failed, 10 skipped, and then the Dart VM **crashed** (`ExceptionCode=-1073741819`, an access
  violation) while the run sat on `test/app/router/settings_phase03_routes_test.dart` (test "Map camera movement retires
  Confirm before an old lookup can finish"). That file is modified by another session (`git status`).
- The 10 failures are all in `test/features/auth/p6_auth_w1_capture_test.dart`. Run alone, the same file passes
  (10 / 10), so they depend on the full-suite order or on a concurrent run, not on the code.
- Consequence for later phases: every phase runs the full suite and also runs the auth, app and support directories on their own;
  a failure outside the touched areas is compared with this baseline and reported, not hidden.

## Local backend (live testing) — blocked

`MainCode/dockerManagement/LocalRun/p2e-local.ps1 status` (read-only) shows:
- SQL Server `127.0.0.1:1433`, Redis `:6380` and RabbitMQ `:5673`: **not reachable**;
- all services (Persons 8001, Authentication 8000, Notification 8004, Gateway 8999 and the rest): **no answer**;
- `dotnet`, Docker and Postman are not installed or not on PATH on this machine; `ffprobe` is missing.

So no live check was possible in P0. Nothing was started or changed in the backend repository.

## Deviations

- The live part of P0 (confirm the gateway, allowed origin and the dev OTP delivery) is deferred until the owner brings the
  backend up. Phases P1 to P9 continue with the contract-faithful fake; every phase keeps a "Live check" item that stays
  open until the backend runs.

## Findings closed

None yet (P0 prepares). It enables testing of D-AUTH-01 to D-AUTH-17 in the next phases.

## Open items and hand-over to P1

1. **Owner:** start the local backend stack (databases, `dotnet`, then `.\p2e-local.ps1 start`) or tell us where it runs, and
   give the real base URL, the allowed Origin, and how the dev OTP is delivered (Notification sender is a test sender
   in LocalSRT). Needed for every live check.
2. P1 changes `lib/app/config/app_config.dart` and its tests (`test/features/auth/users_api_client_test.dart` already
   covers the old config rules; keep it passing or update it with the new rules).
3. The existing auth tests use the old base `http://127.0.0.1:4029/api/users/`; P3 and later move the client tests to
   `UsersBackendFake`.
4. Locked files: none of the files P1 touches are listed in `evidence/locked-files.md`, but `lib/app/bootstrap.dart` is
   (D-376). P1 needs only `app_config.dart`, `auth_bindings.dart` and `home_bindings.dart` for the build guard; if
   `bootstrap.dart` must change, record it and keep the edit minimal.
