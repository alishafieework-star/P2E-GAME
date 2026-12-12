# Phase 1 — Safe build configuration

Date: 2026-12-12 · Status: **done** (live check deferred with P0) · Read first: [phase-00-baseline.md](phase-00-baseline.md)

## Scope

A plain `flutter build ... --release` must never be a dev build with the in-app fake stack, and the remote URLs must be
https with a matching Origin. Closes audit findings S-CODE-02, the config part of S-CODE-01, T-09, S-NET-01 (config side)
and S-NET-05 (Origin = base origin).

## What changed

| File | Change |
|---|---|
| `lib/app/config/app_config.dart` | New compile-time constants `kAppEnvironmentName` (default `prod` in a release build, `dev` otherwise), `kBackendModeName`, `kDevEnvironment`, `kUseFakeBackend`. `AppConfig.fromValues(..., {release})`: a release build rejects `APP_ENV=dev` and `BACKEND_MODE=fake`; `prod` and every release build require https for `REMOTE_API_BASE` and `REMOTE_API_ORIGIN`; `REMOTE_API_ORIGIN` must equal the origin of `REMOTE_API_BASE`. `fromEnvironment()` passes `release: dart.vm.product`. |
| `lib/app/auth_bindings.dart`, `lib/app/home_bindings.dart`, `lib/app/bootstrap.dart` | The three copies of the compile-time `APP_ENV` / `BACKEND_MODE` expressions (which defaulted to `dev`) now read the shared constants. No behaviour change in debug builds. |
| `test/app/config/app_config_test.dart` | 11 new tests: release and fake matrix, https rules, local http gateway in non-release builds, Origin equals base origin (scheme, port, default port), malformed values, compile-time constants. |
| `test/features/auth/users_api_client_test.dart` | The old stage case used an Origin different from the base host (the old contract); it now uses the real rule. |
| `docs/api/auth/build-config.md` | Release and local commands, the rules, `--obfuscate --split-debug-info`. |

`lib/app/bootstrap.dart` appears in the locked-files list from the standardization work (D-376, snapshot 2026-12-06). The edit
is limited to replacing two constant definitions with references; the file was already modified by other sessions.

## Tests and gates

| Gate | Result |
|---|---|
| `dart format --set-exit-if-changed lib test tool` | pass (1173 files, 0 changed) |
| `flutter analyze lib test` | pass, no issues |
| `dart run tool/check_architecture.dart` | pass |
| `dart run tool/registry/check.dart` | pass |
| `dart run tool/agents/sync_agent_files.dart --check` | pass |
| `flutter test` on `test/app/config`, `users_api_client_test`, `player_auth_security_test`, `integration_contract_test`, `foundation_test`, `bootstrap_test` | **53 / 53 pass** |
| `flutter test --concurrency=2` (whole suite) | see "Full suite" below |

## Full suite

`flutter test --concurrency=2` finished green: **2493 passed, 10 skipped, 0 failed** (4 min 59 s, exit 0). It ran on the same working
tree that crashed at baseline, with no other `flutter test` running in parallel. The P0 baseline failures (10 capture tests
and a VM crash on `settings_phase03_routes_test.dart`) did not recur, which supports the P0 reading that they were caused by
concurrent runs. Rule from now on: never run two `flutter test` processes at the same time in this workspace.

## Residual risk

- The fixture assets and the test APK are still bundled in every build (S-CODE-01 part 2). A release now refuses `dev`/fake, so
  the in-app fake server does not start, but the files remain in the package. Moving them is outside the auth connection.
- The `release` flag relies on `dart.vm.product`. Profile builds are not release builds and keep the local-http allowance.
- An `https` check at config level does not enforce TLS for Dart sockets by itself; P9 adds the platform and review side.

## Findings closed

S-CODE-02 (safe default build), T-09 (https and Origin checks in config), S-NET-05 (config part).

## Open items and hand-over to P2

1. Live check (deferred with P0): give a stage or local base URL and origin that satisfy the new rules (Origin equals the
   called origin and is allowed by Persons). For the machine-local backend use `http://localhost:<gateway port>/api/persons`
   with the same origin.
2. P2 changes `lib/app/platform/json_http_transport.dart`, `secure_session_cookie_store.dart`, `session_cookie_store.dart`,
   `transports.dart`, `core/diagnostics/app_logger.dart`. The existing test `json_http_transport_test.dart` asserts that a
   `Set-Cookie` without `Max-Age` is persisted; P2 changes that on purpose (session cookies stay in memory), so that test is
   updated, not weakened.
3. About 30 tests construct `IoJsonTransport(cookies: store)` against dev servers. P2 keeps their behaviour by making
   `persistSessionCookies` default to `true` and turning it off only in `jsonHttpTransportProvider`.
