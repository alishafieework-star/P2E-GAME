# Audit 3: security of signed-in traffic (Home onward, notifications) (2026-12-14)

Read-only audit of backend and Flutter. Nothing was changed. Paths: backend relative to
`C:\Users\PC\source\repos\MCI\PlayToEarn\MainCode`; `SRT/` = `C:\Users\PC\source\repos\SRT\SRT.Core.Package\SRT.Core\src\SRT.Core`;
Flutter relative to `D:\projects\My-Game`. High-severity claims marked ✔ were re-read by hand after the automated sweep.

Severity: **H** = account takeover, leak of token or another player's data, lost money/reward; **M** = abuse or
inconsistent state; **L** = hygiene. Owner: **B** = backend must fix, **F** = Flutter must do, **B+F** = both.

## 1. How the session actually works (backend facts)

| Item | Fact | Evidence |
|---|---|---|
| Token | Signed JWT (HS256) with `kid, iss, aud, sub, utp, jti, exp, sid`; the server stores only its SHA-256 hash | authentication/docs/CheckToken.md:44; InternalAuthUOW.CheckToken.cs:28-33 |
| Transport | Cookie only: `AuthToken` (HttpOnly, SameSite=Lax, Path=/, host-only). Bearer headers are ignored on user APIs | SRT/GeneralFunctions/SessionCookieService.cs:524-555; SRT/Authentication/CheckAuthMiddleWareAttribute.cs:184 |
| Secure flag | On in Production/Preview/HTTPS; **off on Dev/LocalSRT over http** | SessionCookieService.cs:524-555 |
| Lifetime | Access token 5 min. Rotation when ≤ 15 s left **or already expired while the session is alive** | AuthSettings.cs:8,14; CheckToken.cs:35-36,72 |
| Rotation delivery | **Any** response of **any** service may carry `Set-Cookie: AuthToken=<new>` (and header `SetAuthToken: true`) | GeneralDLL/.../AuthClient.cs:79-81 |
| Concurrent rotation | Only one request wins the DB update; the others get the **same new token** within a 30 s grace window. (CheckToken.md:29 says otherwise; the code and §156 of the same doc win) | CheckToken.cs:107-146 |
| Server session length | Cookie Max-Age 10 days, renewed on rotation. **Player sessions slide to 180 idle days by default** (options 7/30/90/180) ✔ | PlayerIdleSignOut.cs:22-23; CheckToken.cs:97-100 |
| Check per request | Every service calls Authentication `CheckToken` (5 s timeout); Auth caches sessions in Redis ≤ 5 min with pending/revoked markers | AuthClient.cs:37-84; Cache.cs:20-75 |
| `AuthRemember` | `1`/`0` flag only, not a refresh token | AuthSessionCookie.cs:10-24 |
| Legacy cookie | JS-readable `TOKEN` cookie still **accepted** as fallback | SessionCookieService.cs:496-499 |

## 2. Token protection on the client (Flutter)

| # | Finding | Status | Sev | Evidence |
|---|---|---|---|---|
| F1 | Cookies at rest in `flutter_secure_storage` (Android EncryptedSharedPreferences / iOS Keychain `first_unlock_this_device`); only the three allowed names are stored | OK | — | lib/app/platform/secure_session_cookie_store.dart:18-26, 66-72 |
| F2 | `remember=false` cookies stay in memory only in production | OK | — | session_transport_factory_io.dart:11 |
| F3 | iOS Keychain survives uninstall; purged on first run after reinstall | OK | — | first_run_cookie_store.dart:35-63 |
| F4 | Android `allowBackup=false`, backup/extraction rules exclude all | OK | — | android/app/src/main/AndroidManifest.xml:19-21 |
| F5 | Cookies sent only to the exact request host; redirects not followed; image loaders send no cookies | OK | — | json_http_transport.dart:366, 423-431 |
| F6 | Cookie `Secure`/`Domain`/`Path` attributes ignored by the jar: an `http://` base would still send `AuthToken`. Release config forces https | Gap (mitigated) | L | json_http_transport.dart:478-538; app_config.dart:94-127 |
| F7 | No log of headers, cookies, bodies or URLs; logger redacts token/cookie/JWT/phone/email; debug log is a no-op in release | OK | — | core/diagnostics/app_logger.dart:6-70; agent_debug_log.dart:10 |
| F8 | Release cleartext blocked on Android (`network_security_config`), iOS default ATS. No certificate pinning; no `badCertificateCallback` | OK / decision | M | network_security_config.xml; json_http_transport.dart:30 |
| F9 | Stale manifest comment says loopback cleartext is allowed; config denies it | Doc | L | AndroidManifest.xml:8-9 |
| F10 | ✔ **`accountMenuGatewayProvider` is not gated on fake mode**: production builds point it at `config.fakeApiBase` (`http://127.0.0.1:8787`). No prod cookies go there (different host), but a local app on 8787 could answer account-menu data | **Bug** | H | lib/app/home_bindings.dart:451-456 |
| F11 | ✔ Game WebView forwards every JS console message to `debugPrint` in **release** (third-party game code can write anything into device logs) | Bug | M | lib/features/games/src/stage/html5_game_stage.dart:925-928 |
| F12 | Game WebView: `MIXED_CONTENT_ALWAYS_ALLOW`, unrestricted navigation. JS bridges expose no session/cookies. WebView cookie store is separate from the Dart jar | Hardening | M | html5_game_stage.dart:829-873 |

## 3. Session end, expiry mid-flow, logout

| # | Scenario | Backend does | Flutter does now | Flutter must | Sev | Owner |
|---|---|---|---|---|---|---|
| S1 | Token expires while Home is loading (7 parallel GETs) | First request rotates; others get the same new token in 30 s grace (all 200) | Absorbs Set-Cookie from every response, serialized; storage written before memory | Nothing more if all succeed | — | — |
| S2 | One request carried a token older than the grace window → 401 `SESSION_INVALID` while a newer token is in the jar | 401 | Does **not** end the session (current-token check ✔ `json_http_transport.dart:382-388,449-457`), but returns the 401 to the caller → module error row | Retry that request once with the current token | M | F |
| S3 | Real expiry (idle > policy, revoked) | 401 `SESSION_INVALID` | Clears jar + storage, `onUnauthorized` → signed out | Also run full teardown (S6) | H | F |
| S4 | Auth service down | 503 `AUTH_UNAVAILABLE`, `Retry-After: 5`, cookie kept | Not a sign-out | Show "temporarily unavailable", retry after header | M | F |
| S5 | Response arrives after timeout | May carry a rotated token | Absorbed late if session unchanged ✔ | — | — | — |
| S6 | ✔ **Remote logout / 401 sign-out skips `SessionTeardown`**: WebView cookies/storage survive; in-flight requests not aborted (results dropped by revision check); `SessionScope` never advanced in remote mode so account-scoped caches are effectively off; only profile, balance and account menu are invalidated | — | auth_bindings.dart:86-113; transports.dart:33-37 | Run the same teardown as dev: abort in-flight, stop polling, wipe WebView data, advance scope, invalidate every account provider (Home layout, sections, notifications, avatar) | **H** | F |
| S7 | Account switch | — | Same gap as S6 | Previous account's Home, bell count, avatar and notifications must never render for the next account | H | F |
| S8 | Logout fails on network | Session may stay alive server-side | Keeps presentation (D-237) | Still clear local jar; retry server logout later (confirmed_logout_store exists) | M | F |
| S9 | Admin blocks / deletes / changes role of the player | ✔ `RevokeAsync` is **best-effort: on failure only logs, no retry** — the session stays alive up to the 180-day idle limit | — | Nothing client-side can fix it; on next 401/403 sign out | **H** | B |
| S10 | Password change / "log out other devices" | Version-based revoke with retry job | — | Next request gets 401 → S3 | — | — |
| S11 | Redis marker writes fail at revoke | Old token may pass for ≤ 5 min | — | — | L | B |
| S12 | Non-player account cookie on Home | 403 `FORBIDDEN_ROLE` / `ACCOUNT_TYPE_FORBIDDEN` / `PLAYER_REQUIRED` | — | Sign out with "account not supported" | M | F |

## 4. CSRF / request origin

| # | Finding | Sev | Owner | Evidence |
|---|---|---|---|---|
| C1 | Persons checks Origin allow-list, rejects `Sec-Fetch-Site: cross-site`, requires `X-Player-Auth: 1` | — | — | PlayerRequestContext.cs:44-51 |
| C2 | **Apps, Campaigns, Notification player writes** (story Opened/Tapped, reel Like/Save/Share/View, streak Claim/PopupShown, inbox Read/Hide/ReadAll/SetKind) have **no** `X-Player-Auth` and no service Origin check; they rely on the gateway guard + SameSite=Lax | M | B | apps Discover_Controller/Set.cs; campaigns Streak_Controller/Set.cs; notification PlayerInbox_Controller |
| C3 | Gateway guard: Origin, if present, must equal the called host; writes with **neither Origin nor Referer are allowed** (native apps); bodies must be JSON/multipart; `/api/payment/test-gateway/` skips the guard **even in Production** | M | B | gateway Cors/GatewayOriginGuardMiddleware.cs:46-83; appsettings.Production.json:35-37 |
| C4 | CORS `AllowedOrigins: []`: same-origin only | — | — | CorsSettings.cs:14-52 |
| C5 | `GET player/discover/Search` writes a log row (state change on GET; cross-site navigation can plant searches) | L | B | DiscoveryService.cs:193-194 |
| C6 | Flutter native sends `Origin` equal to the API host for Persons; the same header on other services must also equal the host or the gateway answers 403 | M | F | auth README "Transport"; gateway guard |

Flutter: keep sending `X-Player-Auth: 1` and the matching `Origin` on **every** service, from the shared transport only, so a future server-side check does not break Home.

## 5. Authorization (can a player touch another player's data?)

| Case | Result | Evidence |
|---|---|---|
| Inbox Read/MarkUnread/Hide/Unhide with another player's id | Safe: `id && idPlayer` filter → 404 ✔ | notification NoticeService.cs:1025, 1040 |
| UndoReadAll with another player's key | Safe | NoticeService.cs:1062-1067 |
| `Latest` | Safe: session player only, hidden excluded | NoticePrefsService.cs:261-266 |
| Streak Claim | Idempotent: unique (idPlayer, day), Wallet `payKey` | HomeService.cs:203-257 |
| Mission reward claims | Owner checked | ClaimService.cs:64 |
| Home section Items | Only sections of the published layout; draft ids 404 | HomeLayoutService.cs:67-71 |
| Reel Share | **No per-player dedupe**: share count can be inflated | DiscoveryService.cs:564-571 (M, B) |
| AdTap | Checks placement exists, not that it is live | DiscoveryService.cs:264-273 (L, B) |

No IDOR found on Home or notification endpoints. The player id always comes from the session.

## 6. Incomplete or hostile data from the server

| # | Field | Server guarantees | Flutter must | Sev |
|---|---|---|---|---|
| D1 | Notification `title`/`text`/`context` | Plain `{{var}}` substitution, **no HTML encoding**; some variables come from admin/partner text; cut to 160/1000/200 chars | Render as **plain text only**, never HTML/Markdown/linkify; bidi-isolate; ellipsize | M |
| D2 | Notification `target` | Enum kind + `id`/`subId` strings (≤ 64), built by the server; **no URL** | Map `target.kind` to a fixed client route table; validate ids as digits; unknown kind → mark read only. Never accept a free-form path | H |
| D3 | Current Flutter notification `deepLink` | — | `AppLocations.isInApp` only checks a leading `/` (no `//`) ✔: any in-app route with any query can be pushed, including account/deletion/shop pages | Replace with the target-kind allow-list (D2) | H |
| D4 | Banner `linkUrl` (kind 1) | https only, host required, no userinfo, ≤ 500 chars | Re-check https+host on the client; open only in the **external** browser; never in an in-app WebView with session cookies | M |
| D5 | Banner/story/reel targets (game, campaign, mission ids) | Ids only; reel `link` built by server as `/campaigns/{id}` or `/games/{id}` | Parse with a strict pattern, route through the table; never push the raw string | M |
| D6 | InfoSheet `icon` / `color` | `^[a-z0-9_]{1,40}$`, `^#[0-9a-fA-F]{6}$` | Map icon to registry, unknown → none; parse color strictly, invalid → theme default | L |
| D7 | Image ids (`coverFileId`, `logoFileId`, …) | Public FileManagement files; private files need a per-file token; `nosniff`, SVG under CSP sandbox | Build URLs only from GUID-shaped ids on the configured API host (panel regex in `lib/files.ts`); never load an absolute URL from a field meant to be an id; do not render SVG from the network | M |
| D8 | FileManagement per-file `tokenAuth` in the **query string** | Can land in error records and Referer | Never log those URLs; keep them in memory only | M (B: move to header) |
| D9 | Missing/null fields, unknown enums, wrong types | Not guaranteed (no schema) | Decode defensively per field; a bad item drops that item, a bad section drops that section, never the page | M |
| D10 | Very large payloads (lists) | Server clamps page sizes (≤ 20/50/100) | Still cap rendered items; never trust `totalCount` for allocation | L |
| D11 | Numbers for balance/points | Ints from Wallet | Display only; never compute rewards or balance locally | — |

## 7. Notifications (special focus)

| # | Topic | Fact / risk | Flutter must | Sev |
|---|---|---|---|---|
| N1 | Channel | No push, no SignalR, no WebSocket (`Push (ساخته نشده)`) | Foreground polling over the same authenticated transport | — |
| N2 | Current client | `HttpNotificationRepository` uses the **invented** `v1/notifications` contract and is wired **only in fake mode**; production has no inbox and no polling | Rebind to `player/inbox/*` and `player/notice-prefs/*` | H (functional) |
| N3 | Polling auth | Each poll is an authenticated request that may rotate the token | Polls go through the shared transport (never a separate client/isolate with its own jar) so rotation reaches everyone | H |
| N4 | Poll after logout | Current coordinator stops on sign-out ✔ (`notification_delivery_coordinator.dart:93-98,137-151`) | Keep: cancel timer **before** clearing the jar; drop any response whose session revision changed; reset `lastId` baseline per account | H |
| N5 | Background polling | Coordinator comment says it keeps polling in background while the OS allows | Stop in background (no push contract, battery, and the session check costs a CheckToken each time); resume poll on foreground | M |
| N6 | 401 during poll | — | Same rules as S2/S3; never show a "signed out" banner from a poll alone without the current-token check | M |
| N7 | Lock-screen content | Local notifications post server `title`/`subtitle` as-is; Android has no `setVisibility`/public version; iOS sets body directly | Use `VISIBILITY_PRIVATE` with a generic public version ("New notification"); wallet/security kinds always generic on lock screen | M |
| N8 | Notification tap | PendingIntent immutable with a token extra ✔ | Route only through the target-kind table (D2); require signed-in **same account** before opening; otherwise open sign-in then the inbox, not the target | H |
| N9 | Cross-account leakage | Inbox JSON cache is account-scoped by `sha256(userId)`, but scope is not advanced in remote mode (S6) | Fix S6; clear system notifications and badge on logout (coordinator does `cancelAll` + badge 0 ✔) | H |
| N10 | `Latest` truncation | Max 10 newest; older skipped | Bell from `Unread`; reload list after any non-empty `Latest` | M |
| N11 | Quiet hours / pause | `quietNow`, `pausedNow` from server | Suppress sound/vibration/banner; wallet/security `urgent` may pass if prefs allow | L |
| N12 | Undo actions | Every undo is a server call (`Unhide`, `UndoReadAll`, …); keys scoped to player | Never undo only in local memory | M |

## 8. Gateway and infrastructure (backend, for the owner to forward)

| # | Finding | Sev | Evidence |
|---|---|---|---|
| G1 | ✔ **Service-to-service auth endpoints are reachable from the internet**: gateway maps `/api/authentication/{everything}`, and Authentication's internal controller is routed at `client/auth/*` (CheckToken, RegisterNew, Logout, RevokeUser, sessions, policy). Not an `internal` path, so the gateway's block does not catch it. Protected only by service id + secret | **H** | authentication/src/Authentication.Web/Controllers/Internal/Auth/Base.cs:9; gateway.Production.json:8-19 |
| G2 | Internal-path blocking itself is sound (decoding, dot segments) | — | GatewayInternalPathMiddleware.cs:19-97 |
| G3 | Catch-all routes expose every non-internal controller (admin, devops, SDK); each relies on its own auth attribute | M | gateway.Production.json |
| G4 | `CheckAuthMiddleWare` skips auth for any path starting with `/auth`, `/registration/checkAuthentication`, `/registration/identity`, `/registration/SaveUsername` | M | CheckAuthMiddleWareAttribute.cs:60-63 |
| G5 | No rate limit on any authenticated player endpoint | M | grep: gateway, apps, campaigns, missions, notification |
| G6 | Error records keep the full query string and `X-Service-Secret` header | M | HttpDiagnosticEnvelope.cs:17-20, 46, 56-58 |
| G7 | `authStatus` cookie set on 401 without HttpOnly | L | CheckAuthMiddleWareAttribute.cs:358-368 |
| G8 | Trusted proxies only 127.0.0.1/::1 in Production; effect behind a separate nginx container unknown | L | deployment not checked |
| G9 | Legacy JS-readable `TOKEN` cookie still accepted | M | SessionCookieService.cs:496-499 |

## 9. Priority list

Flutter (before or with the Home connection):
1. **S6/S7/N9** full session teardown on remote logout, 401 sign-out and account switch.
2. **F10** gate `accountMenuGatewayProvider` behind fake mode.
3. **D2/D3/N8** replace path-based notification deep links with a target-kind allow-list; check account on tap.
4. **N2–N5** real notification contract over the shared transport, foreground-only polling.
5. **S2** single retry after a stale-token 401.
6. **N7** private lock-screen notifications.
7. **F11/F12** remove release `debugPrint` of game console; restrict game WebView navigation and mixed content.
8. **D1/D4–D9** plain-text rendering, strict id/URL parsing, defensive decoding.

Backend (questions to forward; Flutter cannot fix them):
1. **G1** move `client/auth/*` under an `internal` path or block it at the gateway.
2. **S9** retry revocation on admin block/delete/role change.
3. **C2/C3** `X-Player-Auth`/Origin checks on Apps, Campaigns, Notification writes; remove the Production skip for `test-gateway`.
4. **G5** rate limits on player endpoints; **G6** redact query strings and `X-Service-Secret`; **G9** retire the `TOKEN` cookie.
5. Confirm the 180-day idle player session is intended.

## Not verified

NoticePrefs `Set*` controllers (assumed same as inbox), player self-delete revocation, nginx topology, whether Dart
`HttpClient` honours Android network security config in this Flutter version, reel video WebView JS handlers.
