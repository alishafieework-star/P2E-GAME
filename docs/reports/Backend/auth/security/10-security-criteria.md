# 10 — Security criteria for the MyGame client (Android, iOS, PWA)

Date: 2026-12-12 · Purpose: the checklist that [11-security-audit.md](11-security-audit.md) evaluates.

Basis:
- OWASP **MASVS v2** (mobile) and MASTG test ideas;
- OWASP **ASVS 4** (web/PWA: sessions, cookies, CSP, client-side storage);
- the backend contract audited in [02](../02-api-contract.md), [03](../03-session-and-data-lifecycle.md) and
  [09](../09-auth-token-foundation.md);
- the project rules (AGENTS.md, D-184/D-185, Architecture §10.4).

Each criterion has an ID, the platforms it applies to (A = Android, I = iOS, W = PWA/web), and a priority:
**P1** must hold before a public release · **P2** should hold · **P3** hardening.

## S-TOK — Session token (highest priority)

| ID | Criterion | Platforms | Prio |
|---|---|---|---|
| S-TOK-01 | The app never reads, parses, displays or logs the token value. It is an opaque credential handled by the session layer only. | A I W | P1 |
| S-TOK-02 | **Native:** the token is stored only in hardware-backed secure storage (Android Keystore, iOS Keychain), never in SharedPreferences, files, SQLite or plain memory dumps that outlive the process. | A I | P1 |
| S-TOK-03 | **iOS Keychain accessibility** is *this device only* (not migrated by backups or to a new device) and readable when the app needs it (after first unlock). | I | P1 |
| S-TOK-04 | **Reinstall purge:** a fresh install starts signed out (the iOS Keychain survives uninstall). | I | P1 |
| S-TOK-05 | **PWA:** the token stays an **HttpOnly browser cookie** owned by the browser. It is never stored in localStorage, sessionStorage, IndexedDB, Cache Storage or Dart memory. Requests use the browser's credentialed fetch on the **same origin** as the API (or a strict CORS + `credentials` setup). | W | P1 |
| S-TOK-06 | One shared HTTP layer attaches the token to **every** user request. No feature builds its own client or headers. The token is sent only to the configured API host, never to media, third-party, WebView or redirect targets. | A I W | P1 |
| S-TOK-07 | Rotation: `Set-Cookie` is absorbed from every response, including errors. Concurrent requests cannot overwrite a newer token with an older one. A lost response does not cause a false sign-out. | A I (W: browser) | P1 |
| S-TOK-08 | The cookie lifetime is honoured: session cookies (`remember=false`) are not persisted; Max-Age and Expires are enforced; expired cookies are dropped at restore. | A I | P2 |
| S-TOK-09 | 401 handling: only a real session loss (`SESSION_INVALID`) ends the session. 503 `AUTH_UNAVAILABLE` and server faults keep it. | A I W | P2 |
| S-TOK-10 | Storage failure (corrupt Keystore, locked Keychain) degrades to "signed out". It never breaks networking or crashes the app. | A I | P1 |
| S-TOK-11 | Logout, account deletion and 401 run a full teardown: server logout, cookie jar and store cleared, WebView cookies and storage cleared, account-scoped caches purged, in-flight requests cancelled, scope advanced. | A I W | P1 |
| S-TOK-12 | No Bearer or token in URLs, query strings, deep links, push payloads, analytics or crash reports. | A I W | P1 |

## S-NET — Network

| ID | Criterion | Platforms | Prio |
|---|---|---|---|
| S-NET-01 | TLS only outside dev: release builds refuse `http` for the API, media and downloads (Android network security config, iOS ATS, config validation). | A I W | P1 |
| S-NET-02 | No user-installed or debug CA trust in release; debug-only overrides are limited to local hosts. | A I | P1 |
| S-NET-03 | Certificate or public-key pinning for the API host, with a backup pin and a rotation plan (or a documented decision not to pin). | A I | P3 |
| S-NET-04 | The session client does not follow redirects automatically (or strips cookies across hosts). | A I | P2 |
| S-NET-05 | Required anti-CSRF headers (`X-Player-Auth`, `Origin`) are set centrally, and the `Origin` equals the API origin. | A I W | P1 |
| S-NET-06 | Timeouts, cancellation and retries are defined. Non-idempotent calls (payments, claims, OTP verify) are never retried automatically. | A I W | P2 |
| S-NET-07 | PWA: HTTPS with HSTS; a strict Content-Security-Policy (`connect-src` limited to the API, no `unsafe-inline` scripts where possible); `frame-ancestors` set. | W | P1 |

## S-STO — Data at rest (other than the token)

| ID | Criterion | Platforms | Prio |
|---|---|---|---|
| S-STO-01 | Passwords and OTP codes are never persisted and are kept in memory no longer than needed ([08](../08-password-handling.md)). | A I W | P1 |
| S-STO-02 | PII (phone, email, username, address, KYC) is persisted only when needed, account-scoped, and cleared at logout. | A I W | P2 |
| S-STO-03 | Backups exclude sensitive data (Android `allowBackup` and extraction rules; iOS file protection and excluded-from-backup flags). | A I | P1 |
| S-STO-04 | Caches (HTTP, image, video, WebView, temporary files, downloaded APKs) hold no private data after logout and use app-private directories. | A I W | P2 |
| S-STO-05 | PWA: service worker caches only public static assets. **API responses and authenticated pages are never cached by the service worker.** | W | P1 |
| S-STO-06 | Keyboard and clipboard: secret fields disable suggestions and autocorrect, and do not copy secrets to the clipboard. | A I W | P2 |
| S-STO-07 | Screenshots and app-switcher snapshots hide sensitive screens (OTP, password, KYC, wallet) where the product requires it. | A I | P3 |

## S-PLT — Platform interaction

| ID | Criterion | Platforms | Prio |
|---|---|---|---|
| S-PLT-01 | Android components (activities, receivers, services, providers) are not exported unless needed; exported ones are protected. | A | P1 |
| S-PLT-02 | Deep links and app links are verified (Android App Links `autoVerify`, iOS Universal Links) and validated against an allow-list. They never carry a token and never trigger sensitive actions without confirmation. | A I W | P1 |
| S-PLT-03 | WebViews: navigation allow-list; no mixed content; no file access; JavaScript bridges limited to trusted origins; no session token injected; data cleared at logout. | A I | P1 |
| S-PLT-04 | Permissions are minimal, requested in context and justified (SMS, camera, location, notifications, storage, package installs). | A I | P2 |
| S-PLT-05 | SMS OTP autofill uses consent or OS APIs (Android SMS User Consent / iOS oneTimeCode), not `READ_SMS`. | A I | P2 |
| S-PLT-06 | `url_launcher` and external links are validated (scheme allow-list) and never include secrets. | A I W | P2 |
| S-PLT-07 | Native installs (APK) verify integrity (hash or signature) and come from HTTPS sources. | A | P2 |
| S-PLT-08 | Push notifications carry no secrets; push token registration is bound to the session and unbound at logout. | A I W | P2 |

## S-AUTH — Authentication flows (client side)

| ID | Criterion | Platforms | Prio |
|---|---|---|---|
| S-AUTH-01 | The server owns authentication. The client never decides "signed in" without the server (`GET Me`, userType = player). | A I W | P1 |
| S-AUTH-02 | Rate-limit and lockout responses (429, Retry-After) are honoured. There is no client loop that retries OTP or password calls. | A I W | P1 |
| S-AUTH-03 | Error messages do not reveal account existence beyond what the server already reveals. | A I W | P2 |
| S-AUTH-04 | Re-authentication or step-up for sensitive actions (password change, account deletion, payments) follows the server contract. | A I W | P2 |
| S-AUTH-05 | Multi-account and account switching isolate cookies, caches and UI state per account. | A I W | P1 |

## S-CODE — Code and build quality

| ID | Criterion | Platforms | Prio |
|---|---|---|---|
| S-CODE-01 | Release builds contain no dev tools, fake backends, fixture credentials, debug logs, or test endpoints (compile-time exclusion). | A I W | P1 |
| S-CODE-02 | The default build configuration is safe: a missing `--dart-define` must not produce a dev build with fakes. | A I W | P1 |
| S-CODE-03 | Logs: release logging is off or redacted (tokens, cookies, passwords, codes, tickets, PII). | A I W | P1 |
| S-CODE-04 | Dependencies are pinned, maintained and free of known vulnerabilities; native SDK levels are current. | A I W | P2 |
| S-CODE-05 | No secrets in the repo or binary (API keys, signing keys, map keys with broad scope). | A I W | P1 |
| S-CODE-06 | Input from the server and deep links is validated before use (URL schemes, ids, sizes). | A I W | P2 |
| S-CODE-07 | Release signing is configured (not the debug key); `debuggable=false`. | A I | P1 |

## S-RES — Resilience (hardening, optional)

| ID | Criterion | Platforms | Prio |
|---|---|---|---|
| S-RES-01 | Dart obfuscation and split debug info in release (`--obfuscate --split-debug-info`); R8/ProGuard for Android. | A I | P3 |
| S-RES-02 | Root, jailbreak and tamper detection, or Play Integrity / App Attest, if the reward economy requires it (decision). | A I | P3 |
| S-RES-03 | Game reward and score callbacks are display-only; the server is authoritative. | A I W | P1 |

## S-PRV — Privacy

| ID | Criterion | Platforms | Prio |
|---|---|---|---|
| S-PRV-01 | No analytics or crash SDK collects PII or identifiers without consent; data-safety and privacy manifests are accurate (Play Data safety, iOS `PrivacyInfo.xcprivacy`). | A I W | P2 |
| S-PRV-02 | Device identifiers (User-Agent, device name) sent to the server are limited to what the product needs. | A I W | P3 |
