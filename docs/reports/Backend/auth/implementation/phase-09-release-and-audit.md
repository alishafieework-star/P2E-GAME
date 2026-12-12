# Phase 9 — Release hardening and final security re-audit

Date: 2026-12-12 · Status: **done for what code can do**; live runs, iOS signing and several product decisions stay open · Read first: [phase-08-pwa.md](phase-08-pwa.md)

## What changed in P9

| Area | Change | Files |
|---|---|---|
| Android release signing (S-CODE-07) | A release build reads `android/key.properties` (gitignored: `storeFile`, `storePassword`, `keyAlias`, `keyPassword`). Without it, a release task **fails**; `-PallowDebugSigning=true` is the explicit local-demo escape. Debug and profile builds are unaffected. Verified with `gradlew --dry-run`: release fails without the key, passes with the flag, debug passes. | `android/app/build.gradle.kts` |
| Backups (S-STO-03) | Cloud backup and device transfer now exclude `sharedpref`, `file`, `database`, `root` and `external`, not only preferences. | `android/app/src/main/res/xml/backup_rules.xml`, `data_extraction_rules.xml` |
| OTP keyboard (S-STO-06) | The OTP input turns off autocorrect, suggestions and IME personalized learning. No visual change. Test added to the Design System field tests. | `packages/design_system/lib/src/components/fields/app_otp_field.dart`, `packages/design_system/test/fields/field_system_test.dart` |
| Release logging (S-CODE-03) | The remaining `debugPrint` is gated by `kDebugMode`; the app logger already redacts (P2). | `lib/core/sensors/device_tilt_service.dart` |

## Security re-audit of the auth scope

Status by criterion in [security/11-security-audit.md](../security/11-security-audit.md). Legend: closed = fixed in code and covered by a test; doc = rule written, enforced outside this repo; open = not done.

| Criterion | Now | By |
|---|---|---|
| S-TOK-01 no token read/logged | closed | P2 redaction tests; the browser transport never sees a token |
| S-TOK-03 iOS this-device-only | closed | P2 |
| S-TOK-04 reinstall purge | closed | P2 first-run purge |
| S-TOK-05 PWA HttpOnly, same origin | closed in code | P8 (browser owns cookies; live check pending) |
| S-TOK-07 rotation | closed | P2 |
| S-TOK-08 honour lifetime | closed | P2 (session cookies stay in memory) |
| S-TOK-09 only `SESSION_INVALID` ends the session | closed | P2 native, P8 web |
| S-TOK-10 storage failure = signed out | closed | P2 |
| S-TOK-11 full teardown | **open (partial)** | P7 shipped only the startup gate and the notification-tap clear; the single shared `SessionTeardown` is deferred |
| S-NET-01 TLS only outside dev | closed | P1 (release needs https; web inherits it) |
| S-NET-03 pinning | **open** | needs a decision (Q-19) |
| S-NET-04 no redirects with cookies | closed for the auth transport | P2 |
| S-NET-05 anti-CSRF headers | closed | `X-Player-Auth`; the browser sets `Origin` |
| S-NET-07 HSTS, CSP, frame-ancestors | doc | [pwa-hosting.md](../../../../api/auth/pwa-hosting.md); the edge config is the operator's |
| S-STO-01 no password/code persisted | closed | P5, P6 (RAM holder, single use) |
| S-STO-02 PII minimal and cleared | **open** | local caches not reviewed here |
| S-STO-03 backups | closed on Android | P9 |
| S-STO-04 caches purged at logout | **open (partial)** | same as S-TOK-11 |
| S-STO-05 service worker never caches the API | doc | pwa-hosting.md |
| S-STO-06 OTP keyboard | closed | P9 |
| S-STO-07 screenshot protection | **open** | product decision |
| S-PLT-02/08 notification payloads | partial | Android tap token already exists; Dart routes only in-app paths; tap dropped on sign-out (P7) |
| S-PLT-01/03/04/07 | **open** | out of the auth scope (WebView, APK installer, permissions) |
| S-AUTH-01/02/03 | closed | P3–P6 |
| S-AUTH-05 multi-account isolation | **open** | follows S-TOK-11 |
| S-CODE-01 no dev code in release | **open (partial)** | fakes are excluded at compile time (P1); fixture assets and the test APK are still bundled |
| S-CODE-02 safe default build | closed | P1 |
| S-CODE-03 release logging | closed for auth | P2, P9 |
| S-CODE-04 dependencies | **open** | no OSV/Dependabot |
| S-CODE-07 release signing | Android closed in config, **no keystore exists**; iOS **open** | P9 |
| S-RES-01 obfuscation | doc | flags are documented (P1); the release command must pass them |
| S-RES-02 Integrity / App Attest | **open** | decision (Q-22) |
| S-PRV-01 privacy manifests | **open** | |

Audit findings D-AUTH-01…18 are closed in P3–P8 except D-AUTH-05 (partial, see S-TOK-11) and D-AUTH-11 (deferred in P7). D-AUTH-19 and D-AUTH-20 were not touched.

## Gates

| Gate | Result |
|---|---|
| format, analyze (root, tests, design system), architecture, registry, agent sync | see below |
| `flutter build web --release` | pass (P8; unchanged since) |
| `gradlew :app:assembleRelease --dry-run` without key / with flag / debug | fail as designed / pass / pass |
| `flutter test --concurrency=1` | **2694 passed, 10 skipped on the full run; the only failures were 4 "did not complete" runner crashes in `game_installed_page_test.dart`, which passes alone (8/8)**. The two failures P8 saw from another session did not recur |
| Design System `field_system_test.dart` | 12/12 pass |

## Not verified (honest list)

- **No live run** against the real backend on Android, iOS or the browser: the backend was never running on this machine. Every flow is verified with a contract-faithful fake and unit/widget tests, plus a stub-API browser smoke test in P8.
- No iOS build or device check; iOS signing notes are not written.
- No release APK was built (no keystore).
- Obfuscation flags are documented, not enforced by a script.

## Owner decisions still open

Q-25 avatar model (local character/theme vs server ids 1–10); Q-01/Q-02 real base URL and Origin; Q-19 pinning; Q-22 Integrity/App Attest; Q-23 screenshot protection; whether to schedule the shared `SessionTeardown` (S-TOK-11); the publisher keystore and the iOS team.

## Follow-ups outside this scope

Game WebView hardening, the APK installer's https and receiver, transport multipart, local cache PII review, dependency scanning, privacy manifests, brand PWA icons.
