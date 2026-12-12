# 03 — Authentication, session and data lifecycle

## 1. Tokens

- JWT issued by the Authentication service (`MC/authentication/src/Authentication.Services/Share/JwtTokenService.cs:39-61`):
  HS256 with `kid`; claims `sub` (userId), `utp` (int UserType), `jti`, `sid`, `iss=playtoearn-auth`, `aud=playtoearn-internal`.
  Signing keys were not inspected and are not reproduced.
- Access token lifetime 5 min; rotation threshold 15 s; grace window 30 s (`Authentication.Web/appsettings.json:13-27`).
- Player server sessions slide on idle: default 180 days (options 7/30/90/180) (`authentication/docs/MultiSessions.md:56-62`;
  `persons/docs/PlayerDevices.md:29-34`). Max 5 sessions per player; least-recently-used is evicted.
- **The token never appears in a response body** (`LoginResult` has no token field). Clients cannot and must not read it.
- **There is no refresh endpoint.** Every authenticated call runs `CheckToken`; if Authentication returns a newer token,
  Persons re-sets `AuthToken` in that response (`AuthClient.cs:80-85`). The previous token stays valid 30 s.
  → A client must apply `Set-Cookie` from **every** response, not only from login.

## 2. Cookies (host-only, no Domain attribute)

| Cookie | Set by | Attributes | Lifetime |
|---|---|---|---|
| `AuthToken` | PlayerLogin / ChangeInitialPassword / ResetPlayerPassword success; any rotated response | HttpOnly, SameSite=Lax, Path=/, Secure in Production/Preview/HTTPS | `remember:true` → Max-Age = `SessionLifetimeDays` (10 days); `remember:false` → session cookie (no Max-Age) |
| `AuthRemember` | With AuthToken | HttpOnly, SameSite=Lax, Path=/, value `1`/`0` | Same as AuthToken; keeps rotation persistent or not |
| `PlayerPreAuth` | Any pre-auth Player call, only when missing/invalid | HttpOnly, **SameSite=Strict**, Path=/, Secure when required | Max-Age 900 s, **not refreshed**; server stores only its SHA-256 as the "flow" |
| `authStatus` | Auth middleware on 401 | JS-readable, 5 min, value `not Authentication` | Informational |

Evidence: `SRT/GeneralFunctions/SessionCookieService.cs:35-55,111-142`; `P/Persons.Services/Auth/AuthSessionCookie.cs:10-25`;
`P/Persons.Services/Auth/PlayerRequestContext.cs:10,18-26`; `SRT/Authentication/CheckAuthMiddleWareAttribute.cs:357-368`.

Consequences for a native client:
1. It needs its own cookie jar holding at least `AuthToken`, `AuthRemember`, `PlayerPreAuth`.
2. It must honour `Max-Age`/`Expires`; a `remember:false` session cookie should not survive an app restart
   (FL currently persists it — [05](05-discrepancies.md) D-AUTH-07).
3. A whole anonymous flow (resolve → OTP → registration steps) must complete inside 15 min of its first call, or
   challenges and tickets fail with `INVALID_OR_EXPIRED_CODE` / `RESET_TICKET_INVALID`.
4. The 10-day cookie vs 180-day idle server session: a remembered device unused for >10 days loses its cookie even
   though the server session lives on [I].

## 3. Session states and transitions

| Event | Server | Client obligation |
|---|---|---|
| Successful login (m=1/m=2), ChangeInitialPassword, ResetPlayerPassword | Opens session (rechecks isActive, !mustChangePassword, securityVersion, break), records device UA/IP, sign-in alert | Store cookies; confirm with `GET Me` (userType 4) before treating as signed in |
| `mustChangePassword` | `changeTicket` (600 s, flow-bound), no session | Show change-password; send ticket |
| `loginRequired` | No session | Ask for password sign-in |
| Registration Complete | Account created, no session | Sign in with PlayerLogin m=1 |
| Authenticated request with expired/invalid session | `401 SESSION_INVALID` | Clear local session, go to sign-in |
| Authentication service down | `503 AUTH_UNAVAILABLE` (Retry-After 5) | **Keep** the session, show retry |
| Wrong user type | `403 FORBIDDEN_ROLE` / `PLAYER_REQUIRED` | Treat as not a player; call Logout |
| Credentials/username/mobile/email change elsewhere | securityVersion bump, revocation outbox | Next call gets 401 → sign-in |
| Logout | Ends the current session only; always 200 | Clear jar and account-scoped data |
| Responsible-play break | `409 ON_BREAK` with localized message | Show server message |

## 4. Data ownership and caching

| Data | Owner | Where the client gets it | Client storage today |
|---|---|---|---|
| Session token | Authentication/Persons | `Set-Cookie` only | WEB: browser jar. FL: `SecureSessionCookieStore` (flutter_secure_storage) |
| Identity (`id`, `userType`, `fullName`) | Persons session snapshot | `GET general/auth/Me` | WEB: none. FL: memory |
| userName, avatar, profile | Persons | `GET player/profile/Mine` | FL: memory/profile providers |
| OTP metadata | Notification via Persons | `PlayerCodeResult` per send | memory |
| Registration progress | Persons (`PlayerRegistrationProgress`) | `GET Current` | WEB: sessionStorage mobile. FL: memory + resume lock |
| Last identifier ("continue as") | Client | — | WEB: localStorage plain. FL: SharedPreferences plain |
| Onboarding seen | Client | — | WEB: localStorage. FL: device preferences |
| Welcome bonus / balance | Wallet | `GET /api/wallet/player/wallet/My/Summary` (WEB) | FL: invented 3500 fallback |

Account-scoped cache (D-184/D-185): FL remote mode never advances `SessionScope.userId`, and remote logout skips
`SessionTeardown` — see [05](05-discrepancies.md) D-AUTH-05.

## 5. Scenarios

| Scenario | WEB | FL (remote) | Backend expectation |
|---|---|---|---|
| First run | Splash → onboarding → login | Splash → onboarding → entry | — |
| Returning, valid cookie | Shows login again on `/`; `/dashboard` works | Entry/onboarding may flash, then `Me` restores Home | `Me` 200 |
| Returning, expired cookie | `/dashboard` → `/` | `Me` 401 → stays at entry | 401 `SESSION_INVALID` |
| Interrupted registration | `Current` resumes | `Current` resumes, but steps 2 and 4 cannot finish (D-AUTH-04) | Flow cookie must still be valid (≤900 s) |
| Token rotated mid-session | Browser applies Set-Cookie | Transport absorbs Set-Cookie for whitelisted names | New `AuthToken` in any response |
| Auth service outage | Retry, stays signed in | `Me` failure treated as signed-out on cold start; "Let's Play" recovers to entry (D-AUTH-09) | 503 `AUTH_UNAVAILABLE` |
| Logout | Clears cookie server-side; keeps last identifier | Clears jar/store; no teardown | 200 |
