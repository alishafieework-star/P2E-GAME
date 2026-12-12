# Phase 8 — PWA (web target)

Date: 2026-12-12 · Status: **done** for the transport and the build; live sign-in in the browser is deferred (no backend here) · Read first: [phase-07-lifecycle.md](phase-07-lifecycle.md)

## What changed

| Area | Change | Files |
|---|---|---|
| Web platform | `flutter create --platforms=web`; neutral name "MyGame", dark `#0a0a0a` background, short description. The icons are still the Flutter placeholders (brand icons needed). | `web/**` |
| Transport boundary | New `SessionTransport` (ready, sessionRevision, clearSession, close) on top of `JsonHttpTransport`. `IoJsonTransport` implements it unchanged. | `lib/app/platform/session_transport.dart`, `json_http_transport.dart` |
| Browser transport | `BrowserJsonTransport`: credentials included, no `Origin` or `Cookie` forwarded, no token handling, 401 ends the session only for `SESSION_INVALID`, a browser network error is Offline, one timeout for the whole request, `clearSession` fences stale work. | `lib/app/platform/browser_json_transport.dart` |
| Factory | Conditional import: native gets the cookie jar plus secure store, web gets the browser transport; the secure store is never created on web. | `session_transport_factory*.dart`, `transports.dart` |
| Same-origin config | On web the API is `<page origin>/api/persons` with the page origin as `Origin`; native settings are unchanged. Release still needs https. | `lib/app/config/app_config.dart` |
| Web-unsafe code | 64-bit FNV hashes use `BigInt` (dart2js cannot hold the literals): missions account id and the dev fake ETag. `Platform.isAndroid` is guarded by `kIsWeb` (startup cleanup and the SMS adapter). | `missions_api.dart`, `dev_fake_stack.dart`, `account_download_cache.dart`, `one_time_code_adapter.dart` |
| Dev tools | `devIoTransportProvider` gives the native jar to the dev account tools only. | `transports.dart`, `home_bindings.dart`, `dev_session_lifecycle.dart` |
| Dependency | `http` moved from dev to runtime dependencies. | `pubspec.yaml` |
| Hosting | CSP, HSTS, proxy and service-worker rules. | `docs/api/auth/pwa-hosting.md` |
| Decision | D-470. | `docs/agents/registers/decisions.md` |

## Tests and gates

`test/app/platform/browser_json_transport_test.dart` (6, VM with `MockClient`): no Origin/Cookie forwarded and the JSON body and `X-Player-Auth` kept; `SESSION_INVALID` ends the session while `AUTH_ERROR`, `INVALID_CREDENTIALS`, empty and non-JSON 401s do not; only allow-listed response headers are exposed; offline and timeout; `clearSession` fences earlier work; nothing is sent after close. `transports_provider_test.dart` was adjusted for the new provider type.

| Gate | Result |
|---|---|
| format, analyze, architecture, registry, agent sync | pass |
| `flutter build web --release --dart-define=APP_ENV=prod` | pass |
| `flutter test --concurrency=1` | **2683 passed, 10 skipped, 2 failed on the full run**: `p6_app_bar_capture_test` (known "did not complete" runner crash; passes alone, 2/2) and `account_menu_v2_screen_test` "server content and shared balance render without source sample defaults". The second is not from P8: another session enabled the Settings Help & FAQ link (D-476, `account_destinations.dart`) and this test still expects it disabled. The help-center tests pass (12/12). P8 added no failure |

## Browser check (debug build, stub API)

A debug `flutter run -d web-server` against a local stub API that only answers `401 SESSION_INVALID` with CORS:
the app boots, shows Onboarding then Entry; the cold-start `Me` probe and `ResolvePlayerIdentifier` reached the stub as
`GET`/`POST` with `X-Player-Auth: 1`, the browser's own `Origin`, and no `Cookie` before sign-in; the failed Resolve shows the
Entry error. A startup crash found here (`Platform.isAndroid` on web) was fixed. This is **not** a sign-in run: that needs the real backend.

## Deferred and risks

- `flutter test --platform chrome` for the transport is not run; the class has no browser-only imports, so it is tested on the VM.
- Native-only features were not audited one by one for the web (push permission, the Android game installer, camera adapters, file storage of caches). They are outside the auth journey and fail as unavailable; a later phase should list them behind capability flags.
- Web is a **release-build https** target; local http works only in debug.
- Brand icons and the service-worker behaviour behind the real edge are not verified.
- Live: full sign-in and registration in the browser against the local backend (not running here).

## Hand-over to P9

Release hardening: Android signing from `key.properties`, OTP field autocorrect off, release `debugPrint` gating, backup rules, end-to-end live runs, and the final security re-audit.
