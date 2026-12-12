# 02 — Backend API contract for Player authentication

Authority: Persons service code (BE). WEB and docs are cross-checks. Where they disagree, the code wins and the
disagreement is listed in [05](05-discrepancies.md).

## 1. Transport

- Public path: `https://<player-host>/api/persons/<action>`. Ocelot route `/api/persons/{everything}` →
  Persons `/{everything}` (prefix stripped) (`MC/gateway/src/Gateway.Web/gateway.Production.json:22-40`).
- The gateway does not check tokens; Persons checks its own (`StartAppConfigurations.cs:15-16`).
- Only GET and POST are used. Writes must be `application/json` (gateway `415 UNSUPPORTED_MEDIA_TYPE`,
  `GatewayOriginGuardMiddleware.cs:76-79`).
- `general/player-registration/*` responses carry `Cache-Control: no-store`; bodies over 16384 bytes → `413 PLAYER_REQUEST_TOO_LARGE`
  (`P/Persons.Web/Controllers/PlayerRequestFilter.cs:12-16`).
- Internal paths `/api/*/internal/...` → empty 404 at the gateway.

### Required request headers

| Header | Rule | Evidence |
|---|---|---|
| `X-Player-Auth: 1` | Required on every pre-auth Player action (list below) | `PlayerRequestContext.cs:48-51`; WEB sends it on every call [L] |
| `Origin` | **Required** on pre-auth Player actions and must be in `PlayerLoginPolicy.AllowedOrigins` (exact, case-insensitive). Missing → `403 ORIGIN_OR_CSRF_REJECTED`. The gateway also requires Origin (if sent) to equal the called host → else `403 ORIGIN_MISMATCH` | `PlayerRequestContext.cs:44-52`; `GatewayOriginGuardMiddleware.cs:58-74,93-102` |
| `Sec-Fetch-Site` | `cross-site` is rejected (pre-auth actions and Logout) | `PlayerRequestContext.cs:49`; `Auth_Controller/Set.cs:65-70` |
| `Content-Type: application/json` | On POST with a body | gateway |
| `Accept: application/json` | Sent by WEB and FL | — |
| `User-Agent` | Recorded as the device name (≤256 chars). A readable app UA is recommended | `SessionOpener.cs:26-48`; `persons/docs/ai-knowledge/general/AuthController.md:111` |
| `Authorization: Bearer` | **Ignored** for user routes (cookie only) | `SRT/Authentication/CheckAuthMiddleWareAttribute.cs:184`; `SRT/GeneralFunctions/SSO.cs:101-104` |
| Language header | None read; server messages are Persian or generic | — |
| Captcha | None | — |

Pre-auth actions guarded by `PlayerRequestContext.Read()`: ResolvePlayerIdentifier, PlayerLogin, SendPlayerLoginCode,
ChangeInitialPassword (player ticket), CheckPlayerPassword, the three reset actions, and **all** `general/player-registration/*`
including `GET Current`. `Me`, `Logout` and authenticated `player/*` routes do not run the Origin guard.

### Response envelope

`ResponseData { status:int, data, redirectURL, message, errorCode }` (`SRT/Domain/RequestsDomqins/ResponseData.cs:11-17`).
HTTP status always equals `status`. Clients (WEB `PlayerAuth.ts:35-48`, FL `users_api_client.dart:657-695`) treat success as
HTTP 2xx **and** `status` 2xx, payload in `data`.

Exceptions to the envelope:
- Model-binding failure (bad Guid/enum) → 400 with aggregated `message`, `errorCode: null` (`SRT/BaseConfigurations.cs:84-99`).
- Unexpected exception → 500, `errorCode` holds `"Error Log => ID: n"`, not a code.
- Gateway 404 for internal paths and Ocelot transport errors → no envelope.
- `Retry-After` header accompanies 429 (and `AUTH_UNAVAILABLE` 503 with 5 s).

`message` is user-ready only for `ON_BREAK`; otherwise production returns one generic Persian sentence
(`P/Persons.Web/Controllers/AccountControllerBase.cs:12,36-46`). **Clients must map `errorCode` to their own copy.**

## 2. Endpoint catalog

All under `/api/persons/`. Field names are camelCase JSON. `Guid` fields must be valid GUID strings.
Enums serialize as integers (no string-enum converter found — [I], not executed).

### 2.1 `general/auth`

| # | Method · action | Request | `data` on success | Notes / evidence |
|---|---|---|---|---|
| A1 | POST `ResolvePlayerIdentifier` | `{identifier:string}` (trim, ≤320) | `{exists:bool, identifierKind:1 Mobile\|2 Email\|3 UserName, canUseOtp:bool, otpDestination?:string (masked), otpChannel?:"sms"\|"email"}` | `Auth_Controller/Get.cs:32-45`; `PlayerIdentity.cs:5-17`; `Identity.cs:61-72` |
| A2 | POST `PlayerLogin` | method 1: `{method:1, identifier, password, remember}` (or legacy `userName` instead of `identifier`, exactly one). method 2: `{method:2, challengeId:Guid, code:"P-12345", remember}`; identifier/userName/password must be null | `LoginResult {mustChangePassword, changeTicket?, passwordChanged, loginRequired}` + `AuthToken`/`AuthRemember` cookies on success | `PlayerLoginService.cs:27-73`; `Set.cs:107-120` |
| A3 | POST `SendPlayerLoginCode` | `{identifier, requestId:Guid}` (legacy: `mobile` instead of identifier; both → 400) | `PlayerCodeResult {challengeId, codePrefix, codeDigits, expiresAtUtc (DateTimeOffset), resendAfterSeconds}` | `PlayerLoginService.cs:75-159` |
| A4 | POST `ChangeInitialPassword` | `{changeTicket:"player.…", newPassword, remember}` | `LoginResult` | `Set.cs:37-59`; `PlayerLoginService.cs:193-216` |
| A5 | POST `CheckPlayerPassword` | `{password}` | `{characters, mixedCase, number, symbol, level:"Weak"\|"Good"\|"Strong", accepted}` | Counts against the IP budget |
| A6 | POST `SendPlayerPasswordResetCode` | `{identifier, requestId}` | `{maskedDestination}` — always 200 for well-formed input, ≥1.5 s; no challengeId, no cooldown value | `Reset.cs:20-42` |
| A7 | POST `VerifyPlayerPasswordResetCode` | `{identifier, code}` | `{ticket:"reset.…"}` (10 min, single use) | `Reset.cs:86-111` |
| A8 | POST `ResetPlayerPassword` | `{ticket, newPassword, remember}` | `LoginResult` + session cookie | `Reset.cs:113-140` |
| A9 | GET `Me` | — | `UserInfo {id, securityVersion, userType:int (4 = Player), fullName, isSuperAdmin, roleGrants[]}` | Any user type; no Origin guard; records first daily login for players (`Get.cs:11-26`) |
| A10 | POST `Logout` | — | — (always 200) | Clears `AuthToken`, `TOKEN`, `ROLE_ID`, `AuthRemember`; not `PlayerPreAuth`; closes the current session only |
| A11 | POST `SendPlayerMobileVerification` | requires session; `identifier` must be null | `PlayerCodeResult` | Out of scope (post-login) |
| A12 | POST `VerifyPlayerMobile` | requires session; `{challengeId, code}` | — | Out of scope |

### 2.2 `general/player-registration`

| # | Method · action | Request | `data` | Notes |
|---|---|---|---|---|
| R1 | POST `SendCode` | mobile: `{mobile:"9xxxxxxxxx", requestId}`; email: `{identifier:"a@b.c", requestId}` | `PlayerCodeResult` | Empty requestId → `REGISTRATION_CONTACT_REQUIRED` (odd code) |
| R2 | POST `VerifyCode` | `{challengeId, code}` | — | Mobile: stores proof (600 s). Email: creates the account |
| R3 | POST `CheckUserName` | `{challengeId, userName}` | `{available, suggestions[≤3]}` | Counts against IP budget — debounce, never per keystroke |
| R4 | POST `SuggestUserNames` | `{challengeId, seed?}` | `{available:false, suggestions}` | Counts against IP budget |
| R5 | POST `SaveUserName` | `{challengeId, userName}` | — | Uniqueness rechecked |
| R6 | POST `SavePassword` | `{challengeId, password, idAvatar?}` | — | Email flow only, before VerifyCode |
| R7 | GET `Current` | — | `{found, step?:1..4, mobileMasked?, emailMasked?, userName?, challengeId?, codePrefix?, codeDigits?, expiresAtUtc?:DateTime, resendAfterSeconds, expired}` | **`expiresAtUtc` here is `DateTime`, serialized as Iran wall-clock without offset** [I] (`SRT/Json/LocalDateTimeJsonConverter.cs:7-10`) |
| R8 | POST `Complete` | `{challengeId, password, idAvatar?:1..10}` (mobile, name, family, gender, userName, email accepted but ignored) | `{registered:true, loginRequired:true}` | Mobile flow creates the Player (fullName = userName), emits `persons.player.registered`; idempotent on retry. Email flow: acknowledge only |

Out of scope but adjacent: `GET player/profile/Mine` (userName, avatar, …), `GET player/profile/Menu`, `player/security/*`
(devices, ChangePassword, logged-in reset) — `persons/docs/ai-knowledge/player/*.md`.

## 3. Validation rules (server, authoritative)

| Item | Rule | Evidence |
|---|---|---|
| Identifier | trim, ≤320; mobile → `MobileNumber.Normalize`; else lowercase; email valid; username `^[a-z0-9_.]{3,100}$`; else `400 INVALID_PLAYER_IDENTIFIER` | `Identity.cs:12-26` |
| Mobile | strip space `-()`, Persian/Arabic digits → ASCII, strip `+98`/`0098`/`98`(only if 12 chars)/leading `0`; must be `^9[0-9]{9}$` (stored 10 digits) | `P/Persons.Services/Common/MobileNumber.cs:11-45` |
| Email | lowercase, one `@`, domain ≥3 with a dot, MailAddress round-trip, ≤320; only **verified** emails resolve | `Identity.cs:28-36` |
| New username | trim + lower, `\A[a-z][a-z0-9]{2,15}\z` → **3–16 chars**, starts with a letter; no reserved list | `PlayerLoginService.Registration.cs:110-114` |
| Password | 8–128 Unicode scalars (≤256 UTF-16 units, no broken surrogates); ASCII upper **and** lower; a digit (`char.IsDigit`, Persian digits count); a symbol = any char that is **not a letter or digit** (Persian letters are letters, not symbols); not on the common list. `accepted` only with all four + not common | `PlayerLoginService.cs:261-294`; `PasswordPolicy.cs:11-20` |
| Login password field | non-empty, ≤256 UTF-16, ≤128 runes | `PlayerLoginService.cs:32-38` |
| OTP code | full `prefix + digits`, case-sensitive prefix, ≤32 chars; Persian/Arabic digits normalized by Notification | `NotificationService.cs:171-176,344-345` |
| Avatar | `idAvatar` 1–10, default 1 → else `INVALID_AVATAR` | `Registration.cs:174,224` |

## 4. OTP rules (Notification-owned, fetched by Persons)

| Setting | Value (all environments) |
|---|---|
| Prefix / digits | `P-` / 5 (e.g. `P-12345`); Persons accepts prefix 2–7 chars, 5–8 digits |
| Lifetime | 300 s (Persons window = min(lifetime, 900 s flow)) |
| Max failed attempts | 5 per challenge |
| Resend cooldown | 60 s (`OTP_RESEND_COOLDOWN` → `429 PLAYER_RATE_LIMIT` + Retry-After) |
| Sends per recipient | 5 / 3600 s |

Source: `MC/notification/src/Notification.Web/appsettings.Production.json:101-113`; `OtpGateway.cs:74-79,122-123`.
The client must read prefix, digits, expiry and resend from each response, not hard-code them.

**requestId idempotency**: same requestId + same flow + same destination → replays the same challenge; any difference →
`409 PLAYER_REQUEST_CONFLICT`; replay of a consumed/expired attempt → `400 INVALID_OR_EXPIRED_CODE`.
A deliberate resend needs a **new** requestId and invalidates older challenges in the flow (`PlayerLoginService.cs:96-104`;
`PlayerAuthRepository.cs:114-115`).

Channel selection: email identifier prefers verified email; otherwise verified mobile, then verified email.
Ineligible accounts get neutral metadata with a random challengeId and no send (`PlayerLoginService.cs:87-94,113`).
Masking: mobile `***` + last 4; email first char + `***@domain`.

## 5. Rate limits (Persons, production policy)

Fixed 900 s windows (`P/Persons.Web/appsettings.Production.json:125-142`; `PlayerLoginLimits.cs:12-53`):
30 requests / IP · 10 / IP+identity · 30 / account · 20 sends / IP. Five password failures in a bucket lock the principal 30 s.
Redis failure → `503 PLAYER_LIMITS_UNAVAILABLE` (fail closed).
The client IP comes from `X-Player-Client-IP` set by the gateway, which trusts `X-Forwarded-For` only from loopback
(gateway `ClientIpPolicy`). Behind a Docker nginx all players may share one IP budget — **unverified** ([06](06-open-questions.md) Q-05).

## 6. Error codes

| Code | HTTP | Meaning / where |
|---|---|---|
| INVALID_LOGIN_REQUEST | 400 | Malformed PlayerLogin body |
| INVALID_LOGIN_METHOD | 400 | method not 1/2 |
| INVALID_CREDENTIALS | 401 | Unknown user, wrong password, **inactive account**, superseded proof (uniform) |
| PLAYER_RATE_LIMIT | 429 + Retry-After | IP/pair/send budgets, account lock, 5th failure, OTP too many attempts, resend cooldown |
| PLAYER_BUSY | 429, Retry-After 1 | Password-hash concurrency full |
| PLAYER_LIMITS_UNAVAILABLE | 503 | Redis down |
| INVALID_OR_EXPIRED_CODE | 400 | Wrong/expired/consumed code or flow |
| INVALID_CODE_REQUEST | 400 | Bad send body |
| INVALID_PLAYER_IDENTIFIER | 400 | Identifier fails parsing |
| PLAYER_IDENTIFIER_AMBIGUOUS | 409 | Identifier matches two accounts |
| PLAYER_OTP_UNAVAILABLE | 403 | OTP send for an ineligible/unknown account |
| PLAYER_REQUEST_CONFLICT | 409 | requestId reused with different data |
| OTP_UNAVAILABLE | 503 | Notification options/result invalid |
| AUTH_DEPENDENCY_UNAVAILABLE | 503 | Other dependency failure |
| SESSION_UNAVAILABLE | 503 (409 when Authentication returns 409) | Opening a session failed |
| CREDENTIALS_CHANGED | 409 | securityVersion changed during the flow |
| ON_BREAK | 409 | Responsible-play break; localized `message` |
| INVALID_PASSWORD_GRANT | 400 | Bad change ticket |
| PASSWORD_RULE | 400 | `data` = password check flags |
| PASSWORD_UNCHANGED | 400 | New = old |
| PLAYER_REQUIRED | 403 | Non-player session on player-only action |
| ORIGIN_OR_CSRF_REJECTED | 403 | Origin / X-Player-Auth / Sec-Fetch-Site guard |
| CLIENT_IP_UNAVAILABLE | 503 | Missing client IP header |
| PLAYER_REQUEST_TOO_LARGE | 413 | Body > 16 KiB |
| REGISTRATION_CONTACT_REQUIRED | 400 | Registration send without contact/requestId |
| INVALID_REGISTRATION_REQUEST | 400 | Step out of order / missing data |
| PLAYER_CONTACT_REGISTERED | 409 | Mobile or verified email already registered |
| PLAYER_IDENTITY_TAKEN_OR_PROOF_USED | 409 | Username taken or proof already used |
| INVALID_AVATAR | 400 | idAvatar outside 1–10 |
| RESET_CONTACT_REQUIRED / RESET_CODE_INVALID / RESET_TICKET_INVALID | 400 | Reset flow |
| SESSION_INVALID | 401 | No/invalid session (auth middleware) |
| AUTH_ERROR | 401 | Unexpected auth error |
| AUTH_UNAVAILABLE | 503 + Retry-After 5 | Authentication service down — **not** a sign-out |
| FORBIDDEN_ROLE | 403 | Wrong userType on a typed route |
| ORIGIN_MISMATCH | 403 | Gateway origin guard |
| UNSUPPORTED_MEDIA_TYPE | 415 | Gateway, non-JSON write |

`MUST_CHANGE_PASSWORD` (403) exists in the middleware but cannot fire (`AuthClient.cs:155`).
Codes WEB maps that BE does not emit (WEB `PlayerAuth.ts:5-31`): `PLAYER_MOBILE_REGISTERED`, `PLAYER_EMAIL_REGISTERED`,
`PASSWORD_LENGTH_11_TO_128`, `COMMON_PASSWORD`, `INVALID_PASSWORD_UNICODE` — legacy, harmless.
