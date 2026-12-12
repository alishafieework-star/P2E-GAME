# 11 — Security audit of the Flutter client (Android, iOS, PWA)

Date: 2026-12-12 · Type: read-only · Criteria: [10-security-criteria.md](10-security-criteria.md)
Branch: `feat/games-settings-and-survey-followups` (working tree with uncommitted changes from other sessions).

Status: ✅ Met · 🟡 Partial · ❌ Not met · ➖ N/A · ❔ Unknown.
Certainty: **[C]** confirmed in code (the auditor re-read the highest-severity items) · **[I]** inferred (platform or package
behaviour, not executed).

## 1. Executive summary

The **session-token core is well designed for native apps**:
- one shared cookie layer, hardware-backed secure storage, no Bearer, no token in URLs or logs;
- Android backup and cleartext are locked down;
- SMS consent is used instead of `READ_SMS`;
- external links are https-only, and game rewards are display-only.

The weak points are **around** the token: the build configuration, release hardening, lifecycle teardown, platform entry
points and the PWA, which does not exist yet.

### Release blockers (P1, High)

| # | Finding | Criteria | Evidence |
|---|---|---|---|
| 1 | **A plain release build is a dev build.** With no `--dart-define`, `APP_ENV` defaults to `dev` and `BACKEND_MODE` to `fake`. The in-app fake HTTP server (127.0.0.1:8787/8788), the fake gateways, the fixture password and the test fixtures (APK, HTML, mp4) all ship. No `kReleaseMode` guard exists. | S-CODE-01, S-CODE-02 | [C] `lib/app/config/app_config.dart:44-56`; `lib/app/bootstrap.dart:54-66,98-100`; `pubspec.yaml` assets |
| 2 | **Android release is signed with the debug key.** No iOS distribution signing is configured. | S-CODE-07 | [C] `android/app/build.gradle.kts:36`; `ios/Runner.xcodeproj/project.pbxproj` |
| 3 | **A secure-storage read error disables all networking** for the life of the process. | S-TOK-10 | [C] [09](../09-auth-token-foundation.md) T-01 |
| 4 | **Rotation is lost on timeout or abort, and any 401 clears the session**, so players are signed out falsely. | S-TOK-07, S-TOK-09 | [C] [09](../09-auth-token-foundation.md) T-02, T-03 |
| 5 | **Remote logout and 401 skip the teardown:** WebView cookies and storage, in-flight requests, session scope, account caches and the pending notification path survive into the next account. | S-TOK-11, S-AUTH-05 | [C] `lib/app/auth_bindings.dart:59-97`; teardown only in `lib/app/lifecycle/dev_session_lifecycle.dart:44-96` |
| 6 | **The iOS token is not "this device only", and there is no reinstall purge.** The previous player's session comes back after a reinstall and travels in device backups. | S-TOK-03, S-TOK-04 | [C] `lib/app/platform/secure_session_cookie_store.dart:13-16` (no `iOptions`; plugin default `unlocked` [C] in the pub cache) |
| 7 | **The PWA cannot run, and its session design is unsafe as-is.** There is no `web/` target; the transport is `dart:io`; the cookie jar would land in localStorage. | S-TOK-05, S-NET-07, S-STO-05 | [C] §4 |

### Medium

| # | Finding | Criteria |
|---|---|---|
| 8 | **Notification-route injection:** any installed app can start the exported `MainActivity` with a `notification_payload` extra. Dart routes it after only a `/`-prefix check, and keeps it queued across accounts until the next sign-in. One route (`/shop/physical/...`) starts a server action from route parameters in `initState`. [C] `NotificationDeliveryHandler.kt:28-32`; `MainActivity.kt:96-104`; `lib/app/notification_delivery_host.dart:68-103`; `shop_physical_screen.dart:178-188` | S-PLT-02, S-CODE-06 |
| 9 | **Install-result receiver exported on Android 8–12L** (registered without a flag below API 33). During an install it trusts the `EXTRA_INTENT` it receives (intent redirection). [C] `AndroidGameInstallHandler.kt:36-40,206-231` | S-PLT-01 |
| 10 | **HTML5 game WebView:** allows every navigation and mixed content; leaves file access at the plugin default; has no origin allow-list for its JS handlers; DOM storage and database are on and never cleared in remote mode. [C] `html5_game_stage.dart:683-735,851-874`. The partner WebView allows any `http`/`https` host. [C] `partner_web_app_page.dart:72-85` | S-PLT-03, S-NET-01 |
| 11 | **TLS is not enforced in Dart.** Android network security config and iOS ATS do not govern `dart:io` sockets [I]. `REMOTE_API_BASE`/`ORIGIN` accept `http` [C] `app_config.dart:64-83`, and so does the APK `downloadUrl` [C] `game_details_codec.dart:389-395` | S-NET-01, S-PLT-07 |
| 12 | Remember-me off is not honoured (session cookies persisted). [C] [09](../09-auth-token-foundation.md) T-04 | S-TOK-08 |
| 13 | The transport is GET/POST JSON only, so future multipart/KYC/payment calls are pushed to bypass the token layer. [C] T-07 | S-TOK-06 |
| 14 | Release logs: ungated `debugPrint` of game console text and tilt; the redaction list misses `cookie`, `code`, `challengeId`, `ticket`, `username`; 27 agent-log blocks remain (no-ops in product builds). [C] `html5_game_stage.dart:925-929`; `core/diagnostics/app_logger.dart:7-10` | S-CODE-03 |
| 15 | Caches survive logout in remote mode (WebView, share and selector temp files); `Continue as` keeps the raw phone or email in plain SharedPreferences. [C] `device_preferences.dart:56-57,70-71` | S-STO-02, S-STO-04 |
| 16 | Backup: Android device-to-device transfer still includes the `file`, `database` and `root` domains; iOS support-directory stores are not excluded from backup. [C] `res/xml/data_extraction_rules.xml:4-9`; [I] transfer behaviour | S-STO-03 |
| 17 | APK integrity: the hash and signer digest come from the same server response as the URL; only the first signer is checked; `commit` does not re-verify. [C] `AndroidGameInstallHandler.kt:149-204,273` | S-PLT-07 |

## 2. Results by criterion

### S-TOK — Session token

| ID | A | I | W | Notes / evidence |
|---|---|---|---|---|
| S-TOK-01 Never read or log the token | ✅ | ✅ | ❌ | Product paths only touch the value in the transport and stores; the other reads are dev code (ships only because of #1). Web: the design itself reads the jar (B2). |
| S-TOK-02 Hardware-backed storage | ✅ | ✅ | ➖ | `flutter_secure_storage` 9.2.4, EncryptedSharedPreferences (deprecated upstream; plan the v10 migration) |
| S-TOK-03 iOS this-device-only | ➖ | ❌ | ➖ | #6 |
| S-TOK-04 Reinstall purge | 🟡 | ❌ | ➖ | Android uninstall wipes data; iOS does not |
| S-TOK-05 PWA HttpOnly, same origin | ➖ | ➖ | ❌ | #7 |
| S-TOK-06 One layer, token only to the API host | ✅ | ✅ | ❌ | Images, reels, APK and WebViews correctly carry no cookie [C]; GET/POST-only limitation (#13); redirects followed [I] |
| S-TOK-07 Rotation | 🟡 | 🟡 | ❌ | #4 |
| S-TOK-08 Honour lifetime | ❌ | ❌ | ➖ | #12 |
| S-TOK-09 Only `SESSION_INVALID` ends the session | ❌ | ❌ | ❌ | #4 |
| S-TOK-10 Storage failure → signed out | ❌ | ❌ | ➖ | #3 |
| S-TOK-11 Full teardown | ❌ | ❌ | ❌ | #5 (complete in dev only) |
| S-TOK-12 No token in URLs, push or analytics | ✅ | ✅ | ✅ | No analytics or crash SDK; the account-link browser URL carries a one-time `ticket` (not the session) [C] `http_account_link_authorization.dart:121-142` — confirm it is short-lived and single-use |

### S-NET — Network

| ID | A | I | W | Notes |
|---|---|---|---|---|
| S-NET-01 TLS only outside dev | 🟡 | 🟡 | ❔ | Native configs are good for WebViews and platform code; Dart sockets are not covered [I]; `http` is accepted in config and in APK URLs (#11) |
| S-NET-02 No user/debug CA in release | ✅ | ✅ | ➖ | No trust anchors or debug-overrides; loopback-only debug cleartext |
| S-NET-03 Pinning | ❌ | ❌ | ➖ | None and no decision (Q-19) |
| S-NET-04 No automatic redirects with cookies | 🟡 | 🟡 | ➖ | The reel cache disables redirects; the transport and APK client follow them [I] |
| S-NET-05 Central anti-CSRF headers | ✅ | ✅ | 🟡 | Set in `users_api_client.dart:612-616`; on web the browser sets `Origin` itself; nothing asserts Origin = base origin |
| S-NET-06 No automatic retry of mutations | ✅ | ✅ | ✅ | `retryTransient` is read-only; [I] Riverpod's default provider retry is not disabled at the root scope |
| S-NET-07 HSTS, CSP, frame-ancestors | ➖ | ➖ | ❌ | No web hosting config (#7) |

### S-STO — Data at rest

| ID | A | I | W | Notes |
|---|---|---|---|---|
| S-STO-01 Passwords and codes not persisted | ✅ | ✅ | ❔ | [08](../08-password-handling.md), [07](../07-otp-verification.md) |
| S-STO-02 PII minimal and cleared | 🟡 | 🟡 | 🟡 | #15 |
| S-STO-03 Backups exclude sensitive data | 🟡 | 🟡 | ➖ | #16 |
| S-STO-04 Caches purged at logout | 🟡 | 🟡 | ❌ | #15; web stores do not exist (B6) |
| S-STO-05 Service worker never caches the API | ➖ | ➖ | ❔ | No web build yet |
| S-STO-06 Keyboard and clipboard | 🟡 | 🟡 | ❔ | Password fields correct; the **OTP field leaves suggestions and autocorrect on** [C] `app_otp_field.dart:509-535`; no secret is copied to the clipboard |
| S-STO-07 Screenshot protection | ❌ | ❌ | ➖ | No `FLAG_SECURE` and no iOS snapshot cover (P3, product decision) |

### S-PLT — Platform

| ID | A | I | W | Notes |
|---|---|---|---|---|
| S-PLT-01 Exported components | 🟡 | ➖ | ➖ | Only the launcher activity is exported; the FileProvider is private and narrow; plugin components are not exported [C, from the pub cache]; the install receiver is exported on API 26–32 (#9) |
| S-PLT-02 Deep links | 🟡 | 🟡 | 🟡 | No OS deep links configured; the router guards unauthenticated states; notification-path injection (#8); on web every URL is a deep link |
| S-PLT-03 WebViews | 🟡 | 🟡 | ❌ | #10; the reel WebView is well hardened; no token injected anywhere; web needs an iframe design |
| S-PLT-04 Minimal permissions | 🟡 | ✅ | ➖ | `PACKAGE_USAGE_STATS` (Play-restricted, PE-018); FINE location may not be needed; `REQUEST_INSTALL_PACKAGES` is only in debug, so native install cannot work in release yet |
| S-PLT-05 SMS without `READ_SMS` | ✅ | ✅ | ➖ | SMS User Consent; iOS oneTimeCode |
| S-PLT-06 External links | ✅ | ✅ | ✅ | https-only through `external_link_adapter.dart:19,33` |
| S-PLT-07 APK integrity | 🟡 | ➖ | ➖ | SHA-256 + signer + package/version checks exist; gaps in #11 and #17 |
| S-PLT-08 Push | 🟡 | ✅ | ❔ | Local notifications only (no FCM/APNs yet); Android payload injection (#8); iOS reads the payload only from the notification response |

### S-AUTH — Authentication flows

| ID | Status (A/I/W) | Notes |
|---|---|---|
| S-AUTH-01 Server decides "signed in" | ✅ | Only after `GET Me` with userType 4 |
| S-AUTH-02 Rate limits honoured | ✅ | [07](../07-otp-verification.md); the Entry step lacks a lock (low) |
| S-AUTH-03 No extra disclosure | ✅ | Mirrors the server |
| S-AUTH-04 Sensitive actions | ➖ | Account deletion and password change are fake-only for now; re-check when wired |
| S-AUTH-05 Multi-account isolation | 🟡 / 🟡 / ❌ | Remote has no multi-account; caches are disabled because `userId` is null; WebView data is shared between users; a browser has one jar per host, so the web needs a backend design (B3) |

### S-CODE, S-RES, S-PRV

| ID | Status (A/I/W) | Notes |
|---|---|---|
| S-CODE-01 No dev code in release | ❌ | #1; fixtures and the test APK bundled as assets |
| S-CODE-02 Safe default build | ❌ | #1 |
| S-CODE-03 Release logging | 🟡 | #14 |
| S-CODE-04 Dependencies | 🟡 | Lockfile committed; mostly caret ranges; no OSV/Dependabot; secure-storage v10 migration pending |
| S-CODE-05 No secrets | ✅ | None in `lib`, `tool`, `assets`, `android`, `ios` |
| S-CODE-06 Validate server and link input | 🟡 | Launch URLs validated (https or asset); notification paths not allow-listed (#8) |
| S-CODE-07 Release signing | ❌ / ❔ / ➖ | #2 |
| S-RES-01 Obfuscation | ❌ | No `--obfuscate --split-debug-info` anywhere; R8 default [I] |
| S-RES-02 Root/jailbreak / Integrity / App Attest | ❌ | No decision; relevant because rewards have value |
| S-RES-03 Rewards display-only | ✅ | `game_bridge_controller.dart:53-58` |
| S-PRV-01 Privacy manifests | 🟡 | `PrivacyInfo.xcprivacy` declares only disk space; no collected-data types; no Play Data safety document found |
| S-PRV-02 Device identifiers | ✅ | Default `dart:io` User-Agent only |

## 3. Native platform notes (Android / iOS)

- **Android:**
  - `allowBackup=false` with backup and extraction rules ✅
  - release network config forbids cleartext ✅
  - `minSdk` 26; native deps pinned ✅
  - only `MainActivity` exported ✅
  - SMS consent receiver protected by `SEND_PERMISSION` ✅
- **iOS:**
  - default ATS ✅
  - no entitlements (no associated domains, no keychain groups, no push) ✅
  - deployment target 15.0 ✅
  - `PrivacyInfo.xcprivacy` incomplete 🟡
- **Both:** no WebView debugging enabled in code ✅ [I default off in release]; no method channel exposed to WebView JS ✅
  (keep it that way — `launch(packageName)` and `commit(path)` are powerful).

## 4. PWA (Flutter web) readiness

**Today:** no `web/` folder, and the app cannot compile for the web. `bootstrap.dart` imports about 15 `dart:io` or
method-channel adapters unconditionally. Architecture v1.3 §17.3 says conditional imports are "enforced now", which is not
true in the code. No decision in `decisions.md` makes the web an MVP target. [C]

**Hard blockers (B1–B15 in the PWA sub-audit; the main ones):**

| Blocker | Why |
|---|---|
| `IoJsonTransport` and its cookie jar | A browser forbids setting `Cookie` and hides `Set-Cookie`; `HttpClient` is unsupported |
| Session lifecycle reads the token (`hasAuthCookie`, fingerprints, adopt) | HttpOnly cookies are invisible to JS |
| `flutter_secure_storage` on web | localStorage + key in browser storage → **must never hold tokens** |
| Multi-account with isolated jars | One cookie jar per host in a browser → needs a backend account-switch design or the feature off on web |
| `dart:io` file stores, `Platform.*`, method channels, inappwebview bridges | Need web implementations (IndexedDB stores, iframe `postMessage` game host, Web Push) |

**The only session design the backend allows** [C] `GatewayOriginGuardMiddleware.cs:9-14,85-87`; gateway
`Cors:AllowedOrigins=[]`, `AllowCredentials=false`; `PlayerPreAuth` SameSite=Strict:
1. Serve the PWA from the **player host itself** (the same origin as `/api`; nginx proxies `/api` to the gateway), exactly like
   the reference web front. A PWA on any other origin gets `403 ORIGIN_MISMATCH` and loses the SameSite cookies.
2. A separate **browser transport** (conditional import): credentialed same-origin fetch, `X-Player-Auth: 1`, no cookie
   handling, no `Origin` (the browser sets it), no token storage of any kind.
3. Signed-in state only from `GET Me`; a 401 ends the session only on `SESSION_INVALID`; logout = server logout (the
   server clears the cookies).
4. Hosting headers: HSTS; CSP with `connect-src 'self'`, `frame-src` limited to game origins, `frame-ancestors 'none'`,
   self-hosted CanvasKit, and `wasm-unsafe-eval` if Wasm is used [I]; `X-Content-Type-Options`; `Referrer-Policy`.
5. Service worker: cache only hashed static assets; network-only for `/api/**` and HTML (Flutter's generated service worker
   behaviour in 3.47 must be checked [I]).
6. Games and partner pages in sandboxed iframes on a **separate origin**, with `postMessage` and an exact origin check.
7. "Continue as": store only a masked label on web, or keep it in memory.

## 5. Remediation order (proposal for the implementation phase)

| Order | Items | Why first |
|---|---|---|
| 1 | Safe build defaults (#1), release signing (#2), obfuscation and symbol archive (S-RES-01) | Without these, any release build is unsafe regardless of the rest |
| 2 | Token layer: T-01 storage failure, T-02/T-03 rotation and 401 by `errorCode`, T-04 lifetime, iOS options + reinstall purge (#6) | Identity and session integrity |
| 3 | One remote `SessionTeardown` for logout, 401 and account deletion (#5), scope from `Me`, clear WebView data and the pending notification path | Data isolation between users |
| 4 | Platform entry points: notification payload nonce + route allow-list, no action from route params (#8); receiver flag (#9); WebView allow-lists (#10) | External attack surface |
| 5 | TLS in Dart (#11), APK https and signer pinning (#17), log gating and redaction (#14), OTP field keyboard flags, backup rules (#16) | Hardening |
| 6 | Owner decisions: PWA as a target + same-origin hosting (§4), pinning (Q-19), Integrity / App Attest (S-RES-02), screenshot protection (S-STO-07) | Policy |
| 7 | Web transport, web stores, web game host, hosting headers | Only after decision 6 |

## 6. Limits

- Read-only; no build, no runtime test, no merged-manifest or binary inspection.
- Inferred items are marked [I], notably: Dart sockets are outside the native network policies; plugin defaults; Flutter
  web service-worker behaviour; whether an injected intent reaches Dart in every launch mode.
- No dependency vulnerability scan was run (recommend `dart pub outdated` + `osv-scanner` on `pubspec.lock`).
