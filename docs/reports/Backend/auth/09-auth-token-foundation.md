# 09 — Auth token: secure storage and attachment to every request (app-wide foundation)

The authentication token is the base of every user request in the app, not only of sign-in. This report states what the
backend requires of every request, then audits Flutter's storage, attachment, rotation and lifecycle.
**[C]** confirmed in code · **[I]** inferred.

## 1. What the backend requires (all services)

| Rule | Evidence |
|---|---|
| Players are authenticated **only by the `AuthToken` cookie** (legacy fallback `TOKEN`). `Authorization: Bearer` is read only for internal service calls. | [C] `SRT/Authentication/CheckAuthMiddleWareAttribute.cs:184`; `SRT/GeneralFunctions/SSO.cs:91-104`; `SessionCookieService.cs:69-89` |
| The same middleware and rotation run in **all 14 services** behind the gateway (apps, campaigns, fileManagement, generalStructure, inventory, leaderboards, missions, notification, payment, persons, shop, socialNetwork, support, wallet). | [C] each has one `SetSession` and one `ClearSession` in its `AuthClient` (e.g. `wallet/.../Internal/AuthClient.cs:79-81,117-121`) |
| **Any authenticated response can rotate the token** with `Set-Cookie: AuthToken=…`. Persistence of the new cookie follows the request's `AuthRemember` (`"0"` → session cookie). The previous token stays valid for about 30 s. | [C] `SessionCookieService.cs:35-36,111-142`; grace period from Authentication config, [I] for the exact value |
| Cookie attributes: HttpOnly, SameSite=Lax, Path=/, host-only, Secure in production; remember → Max-Age 10 days; otherwise no Max-Age | [C] `SessionCookieService.cs:111-142` |
| Clearing: value `""`, `Max-Age=0`, `Expires` in the past, for `AuthToken`, `TOKEN`, `ROLE_ID` and `AuthRemember` | [C] `SessionCookieService.cs:48-55,132-133` |
| 401 `SESSION_INVALID` = session gone. **401 `AUTH_ERROR`** = any unexpected server error in the auth check (not necessarily a dead session). 503 `AUTH_UNAVAILABLE` + `Retry-After: 5` = auth service down; **keep the session**. | [C] `CheckAuthMiddleWareAttribute.cs:326-380` |
| Pre-auth Player calls: `X-Player-Auth: 1`, the `PlayerPreAuth` cookie, and an `Origin` that is in Persons `AllowedOrigins` **and** equal to the scheme, host and port the app called (gateway guard). With no Origin, the gateway passes but Persons rejects. | [C] `PlayerRequestContext.cs:44-52`; `GatewayOriginGuardMiddleware.cs:15-16,60-74` |
| Writes must be `application/json` or `multipart/form-data` (415 otherwise) | [C] `GatewayOriginGuardMiddleware.cs:76-80,133-139` |
| Public media is unauthenticated. Private identity documents are served only through ~10-minute links issued by Persons. | [C] `fileManagement/.../PrivateDocumentPolicy.cs:6-26`; other media controllers [I] |

**Client obligation in one sentence:** every user request goes to the one gateway host through **one** shared HTTP layer that
holds `AuthToken`/`AuthRemember` (plus `PlayerPreAuth` before sign-in), sends them as cookies, absorbs `Set-Cookie` from
**every** response, and never sends the token anywhere else.

## 2. Flutter today: the shared layer

| Part | Implementation | Evidence |
|---|---|---|
| Port | `JsonHttpTransport` (GET/POST, JSON body, abort hook) | `lib/shared/backend/json_transport.dart` |
| Implementation | `IoJsonTransport`: one `HttpClient`, a host-keyed jar limited to `AuthToken`, `AuthRemember`, `PlayerPreAuth`; cookies attached per host; `Set-Cookie` absorbed on every status (including 401 and 5xx) before the 401 check; credential writes serialized; late responses after logout dropped by revision and epoch | `lib/app/platform/json_http_transport.dart:177-329` |
| Provider | `jsonHttpTransportProvider` (keepAlive); 401 → `SessionStatus.expired` | `lib/app/platform/transports.dart:16-32` |
| Persistent store | `SecureSessionCookieStore`: `flutter_secure_storage` 9.2.4, one key `p2e.player.session.cookies`, JSON host → {name: value} | `secure_session_cookie_store.dart:10-63`; `pubspec.lock` |
| Users API client | Uses the shared transport; adds `x-player-auth: 1` and `origin` | `users_api_client.dart:596-620` |
| Leaks | No Bearer or manual Cookie header anywhere in `lib`; no token in URLs; the transport logs only exception types; `AppLogger` redacts JWT, Bearer, `authtoken=`, `playerpreauth=`, `authremember=` and token/cookie keys; no crash or analytics SDK | [C] `app_logger.dart:6-47`; `json_http_transport.dart:332-339` |
| Android backup | `allowBackup=false`; backup and data-extraction rules exclude shared prefs | [C] `android/app/src/main/AndroidManifest.xml`; `res/xml/backup_rules.xml`; `data_extraction_rules.xml` |
| Cleartext | Release network security config forbids cleartext; debug and profile allow only `127.0.0.1`, `localhost`, `10.0.2.2` | [C] `android/app/src/*/res/xml/network_security_config.xml` |

### Every network path and whether it carries the token

| Path | Through the shared transport? | Stage/prod today |
|---|---|---|
| Users/Persons auth, cold-start `Me`, `player/profile/Mine`, Logout | ✅ Yes | **Real** |
| Games, shop, missions, notifications, account menu/password/deletion/KYC, player hub, addresses, etc. (`lib/features/**/data/http_*.dart`) | ✅ Yes, but bound only to `config.fakeApiBase` | **Stubs** (`home_bindings.dart:205-267,387-394`) — the shared layer is proven only against the Users API |
| Add/switch account | Second `IoJsonTransport` with its own memory jar, adopted into the main jar | Fake only |
| Images (`NetworkImage` / `Image.network`, about 30 sites), reel MP4 cache, APK download | ❌ Bypasses, no cookie | Real; correct only while media stays public or presigned |
| HTML5 game, partner web app and reel WebViews | ❌ Separate WebView jar, no token injected | Real |
| `url_launcher` / Custom Tabs | External browser, no token | Real |

## 3. Findings

| ID | Sev. | Finding | Evidence | Cert. |
|---|---|---|---|---|
| T-01 | **High** | **A secure-store read error kills all networking for the process.** `readAll` catches only `FormatException`; a `PlatformException` from `_storage.read` (Keystore or Keychain failure, or a background read while the iPhone is locked) fails `_restore`. `_ready` is a one-time future and `send` awaits it **outside** its `try`, so every later request throws a raw `PlatformException` that callers (who catch only `AppFailure`) do not handle. | `secure_session_cookie_store.dart:23-31`; `json_http_transport.dart:186-197,212` | C (triggers: I) |
| T-02 | **High** | **Token rotation lost on timeout or abort → false sign-out.** If the server rotates but the client never reads the response headers (8 s default timeout, user abort, `cancelInFlight`, socket error), the new token is lost. After the ~30 s grace period the next call gets 401, and the transport clears the session. Realistic on slow mobile networks. | `json_http_transport.dart:214,243-253,108-122` | C mechanism / I frequency |
| T-03 | Medium | **Any 401 clears the session**, including `AUTH_ERROR` (a server-side fault) and a stale parallel request that finishes after a newer token was absorbed. | `json_http_transport.dart:250-253` vs server `:345-380` | C |
| T-04 | Medium | **"Remember me = off" is not honoured.** `Max-Age` and session-cookie semantics are ignored; every whitelisted cookie is persisted and restored at cold start. `PlayerPreAuth`'s 900 s lifetime is not enforced locally. | `json_http_transport.dart:186-197,306-311` | C |
| T-05 | Medium | **iOS Keychain survives reinstall** and there is no first-run purge, so a previous player's session silently returns. No `IOSOptions`: default accessibility is when-unlocked (not this-device-only), so the token travels in encrypted device backups and migrations. | `secure_session_cookie_store.dart:14-16` | C (platform behaviour) |
| T-06 | Medium | **Remote logout and 401 skip the session teardown** (Architecture §10.4): WebView cookies and storage are not cleared, `SessionScope` is not advanced, and no `userId` is published from `Me`. The 401 path also does not invalidate the profile, balance or account menu as logout does. The teardown exists only in the dev lifecycle. | `auth_bindings.dart:59-97`; `transports.dart:24-28`; `dev_session_lifecycle.dart:44-95` | C |
| T-07 | Medium | **The transport supports GET/POST JSON only.** Real features need multipart (KYC, files), possibly PUT/DELETE and binary downloads. Without extending the shared layer, features will be pushed to bypass it and lose the token or the rotation. | `json_transport.dart`; `json_http_transport.dart:229,239-242` | C |
| T-08 | Medium | **Every non-auth feature is a stub in stage/prod**, so attachment and rotation are unproven for wallet, missions, shop and the rest. When wired, they must use `jsonHttpTransportProvider` + `REMOTE_API_BASE`. | `home_bindings.dart:205-267` | C |
| T-09 | Low–Med | `REMOTE_API_BASE` and `REMOTE_API_ORIGIN` accept `http`, and nothing checks that the Origin equals the base's origin (the gateway requires it). | `app_config.dart:64-83` | C |
| T-10 | Low–Med | No certificate pinning (MASVS-NETWORK-2). A policy decision. | absent in `lib` | C |
| T-11 | Low | Redirects are followed by the cookie-bearing client; `Set-Cookie` from a redirect target is stored under the original host. | `json_http_transport.dart:247` | I (SDK behaviour) |
| T-12 | Low | The jar is keyed by host only (no port). In dev, remote auth plus a fake catalog on the same host would share the token. | `json_http_transport.dart:225,285-287` | C |
| T-13 | Low | The "Continue as" identifier (plain SharedPreferences) survives logout; on iOS it is included in backups. It is PII, not a token. | `device_preferences.dart:56-88` | C |
| T-14 | Low (token) / Med (integrity) | The HTML5 stage allows mixed content and any navigation; the JS reward bridge is open to any loaded origin. No token is exposed. | `html5_game_stage.dart:707-727,869-874` | C |
| T-15 | Low | The APK `downloadUrl` may be `http` (sha256 is checked). | `game_details_codec.dart:389-395`; `android_game_installer.dart:152` | C |

## 4. What the foundation needs (next phase, by priority)

1. **T-01:** make storage failures non-fatal. Catch store errors in `readAll` and `_restore`, delete the corrupt key, start
   signed out, log the type only. Map any failure in `send` to an `AppFailure`.
2. **T-02 / T-03:** a 401 ends the session only when `errorCode` is `SESSION_INVALID`, or the 401 answered a request sent with
   the **current** jar token. Treat `AUTH_ERROR` and 503 `AUTH_UNAVAILABLE` as retryable. Read and absorb headers even if the
   caller has given up on the body.
3. **T-04 / T-05:** keep cookies without Max-Age/Expires in memory only; store an expiry with persisted cookies and drop
   expired ones on restore. Set the iOS accessibility to *after first unlock, this device only*. Clear the secure store on
   the first run after install (marker in SharedPreferences).
4. **T-06:** route remote logout, 401 and account deletion through the existing `SessionTeardown` (WebView data cleanup,
   scope advance, cache purge). Publish `userId` from `Me` at sign-in so account-scoped caches work.
5. **T-07 / T-08:** extend the shared port (multipart, other methods, bytes) on the same client and jar **before** wiring
   KYC, files or payments. Bind every real repository to `jsonHttpTransportProvider` + `REMOTE_API_BASE`.
6. **T-09:** require `https` outside dev, and assert that `REMOTE_API_ORIGIN` equals the origin of `REMOTE_API_BASE`.
7. T-10 to T-15 as policy and hardening items (pinning decision, no redirects, purge the identifier at logout, WebView
   navigation allow-list).
