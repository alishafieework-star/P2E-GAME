# 04 — Flutter conformance with the backend contract

Baseline: FL working tree on branch `feat/games-settings-and-survey-followups`, 2026-12-12 (uncommitted changes present).
Status: ✅ matches · ⚠️ partial · ❌ does not match · ➖ not implemented in remote mode.

## 1. Configuration and transport

| Requirement (BE) | FL today | Status | Evidence |
|---|---|---|---|
| Base `https://<player-host>/api/persons/` | `REMOTE_API_BASE` + `/` + action; `BACKEND_MODE=remote` requires base and origin | ✅ (value unknown) | `lib/app/config/app_config.dart:54-151`; `users_api_client.dart` |
| `X-Player-Auth: 1` | Sent | ✅ | `users_api_client.dart:612-616` |
| `Origin` in AllowedOrigins and equal to called host | Sent from `REMOTE_API_ORIGIN` when non-empty | ✅ mechanism; ⚠️ value must match server allow-list | `users_api_client.dart:615`; `app_config.dart:72-85` |
| Cookie-only auth (`AuthToken`, `AuthRemember`, `PlayerPreAuth`) | Host-keyed jar with exactly these names, persisted in secure storage | ✅ | `lib/app/platform/session_cookie_store.dart:2`; `secure_session_cookie_store.dart:10-63` |
| Apply `Set-Cookie` from every response (rotation) | `_absorb` runs on every response | ✅ | `json_http_transport.dart:247,295-329` |
| Honour Max-Age / session cookies | Only `expires` and empty value are checked; `Max-Age` ignored; session cookies persisted | ❌ | `json_http_transport.dart:306-311` |
| Path / Secure attributes | Ignored (host-only jar) | ⚠️ acceptable for one host | `json_http_transport.dart:285-293` |
| 401 → signed out | Clears jar + `onUnauthorized` → `SessionStatus.expired`, only when the request carried a session | ✅ | `json_http_transport.dart:250-253`; `transports.dart:20-32` |
| 503 `AUTH_UNAVAILABLE` keeps the session | Not distinguished; cold-start `Me` failure = signed out | ❌ | `users_api_client.dart:330-338` |
| Timeouts | 45 s for login/OTP, 8 s default | ✅ | `users_api_client.dart:42,697-704`; `json_http_transport.dart:214` |
| Retry-After exposure | Header exposed and parsed | ✅ | `json_http_transport.dart:258`; `users_api_client.dart:707-718` |
| Readable `User-Agent` | Not set explicitly (dart:io default) | ⚠️ | — |
| Only GET/POST | Yes | ✅ | `lib/shared/backend/json_transport.dart` |

## 2. Endpoints

| BE endpoint | FL usage | Status | Notes |
|---|---|---|---|
| ResolvePlayerIdentifier | Used; phone sent as `9xxxxxxxxx` | ⚠️ | `canUseOtp`, `identifierKind` read, but every existing account mapped to password (D-AUTH-03); username not classifiable (D-AUTH-02) |
| PlayerLogin m=1 | Used | ✅ | — |
| PlayerLogin m=2 | Implemented, unreachable | ❌ | `sendLoginCode` has no callers (`users_api_client.dart:165-173`) |
| SendPlayerLoginCode | Implemented, unreachable | ❌ | idem |
| ChangeInitialPassword | Used | ⚠️ | Skipped silently if a registration challenge exists in-process (`users_api_client.dart:298`) |
| SendPlayerPasswordResetCode / Verify / Reset | Stub "not configured" | ➖ | `stub_sources.dart:67-86,117-136` |
| Me | Used for cold start and the Home gate | ✅ | `users_api_client.dart:341-352` |
| Logout | Used | ⚠️ | No SessionTeardown / scope advance in remote (D-AUTH-05) |
| SendCode (mobile) | Used, stable requestId until 2xx | ✅ | `users_api_client.dart:385-396` |
| SendCode (email) | Stub | ➖ | `stub_sources.dart:145-151` |
| VerifyCode | Used | ✅ | — |
| CheckUserName | Used, debounced | ✅ | Debounce value must respect the 30 req/IP/15 min budget |
| SuggestUserNames | Not used | ⚠️ | Suggestions only from CheckUserName (D-161) |
| SaveUserName | Used at create-password | ✅ | — |
| SavePassword | Not used (email flow absent) | ➖ | — |
| Complete | Used, **without `idAvatar`** | ❌ | `users_api_client.dart:259-264` |
| Current | Used for resume | ⚠️ | Resume steps 2 and 4 broken (D-AUTH-04); `expiresAtUtc` time-zone pitfall (D-AUTH-14) |
| `player/profile/Mine` | Used for userName at Welcome Back | ✅ | — |
| Wallet summary | Not used; bonus invented | ❌ | D-AUTH-08 |

## 3. Validation rules

| Rule | BE | FL | Status | FL evidence |
|---|---|---|---|---|
| Mobile normalization | `+98`, `0098`, `98` (12 chars), `0`; Persian/Arabic digits; `^9\d{9}$` | `0098`, `+98`, `0`; Persian/Arabic digits; `^9\d{9}$` — bare `98…` not stripped | ⚠️ minor | `domain/identifier.dart:28-65` |
| Identifier classes | mobile, email, username | mobile, email | ❌ | `domain/identifier.dart` |
| Email | lowercase whole address | domain lowercased, local part kept | ⚠️ server lowercases anyway | `domain/identifier.dart` |
| New username | `^[a-z][a-z0-9]{2,15}$` (3–16) | `^[A-Za-z][A-Za-z0-9]{4,19}$` (5–20); comment claims server uses `{4,19}` | ❌ | `domain/models.dart:35-40` |
| Password length | 8–128 Unicode scalars | 11–128 UTF-16 units | ❌ | `presentation/password/password_rules.dart:7` |
| Password digit | `char.IsDigit` (Persian digits count) | `[0-9]` | ⚠️ stricter | `password_rules.dart:8` |
| Password symbol | not letter or digit (Persian letters are **not** symbols) | `[^A-Za-z0-9]` (Persian letters count) | ❌ client may accept what server rejects | `password_rules.dart:11` |
| Common-password list | Server-side | Not checked (server `PASSWORD_RULE`) | ⚠️ acceptable; `CheckPlayerPassword` exists | — |
| OTP format | `P-` + 5 from server; prefix 2–7, digits 5–8 accepted | Segmented UI only for one letter + `-` and 5 digits; else plain field; prefix added by data layer | ✅ for current config | `domain/player_sms_code.dart:21-25,306-370` |
| Resend countdown | `resendAfterSeconds` | Used | ✅ | `auth_otp_controller.dart:122,143-152` |
| 429 handling | Retry-After | Password and OTP lock; Entry does not | ⚠️ | `auth_entry_controller.dart:450-459` |
| Avatar | `idAvatar` 1–10 | Local only | ❌ | `account_journey_screens.dart:263-280` |

## 4. Error-code mapping

FL maps codes through `faultFor` (`users_api_client.dart:723-748`) into a small fault set
(`rateLimited`, `invalidPassword`, `invalidCode`, `blocked`, `server`, …), then to UI (`auth_messages.dart:23-48`).

| BE code | FL handling | Status |
|---|---|---|
| PLAYER_RATE_LIMIT, PLAYER_BUSY, any 429 | rateLimited + Retry-After | ✅ |
| INVALID_CREDENTIALS | invalidPassword | ✅ |
| INVALID_OR_EXPIRED_CODE | invalidCode (shake) | ✅ |
| PASSWORD_RULE | invalidPassword (no per-rule detail from `data`) | ⚠️ |
| PLAYER_IDENTITY_TAKEN_OR_PROOF_USED, PLAYER_CONTACT_REGISTERED | blocked (generic) | ⚠️ needs specific copy |
| PLAYER_IDENTIFIER_AMBIGUOUS | blocked/server generic | ❌ needs "use username or mobile" |
| PLAYER_OTP_UNAVAILABLE | not reachable today | ➖ |
| ON_BREAK | generic (server `message` not shown) | ❌ |
| AUTH_UNAVAILABLE, SESSION_UNAVAILABLE, PLAYER_LIMITS_UNAVAILABLE, OTP_UNAVAILABLE | server toast | ⚠️ (should keep session, retry) |
| ORIGIN_OR_CSRF_REJECTED, ORIGIN_MISMATCH | blocked | ⚠️ configuration error, should be loud in non-prod |
| CREDENTIALS_CHANGED | server | ⚠️ should restart the flow |
| INVALID_AVATAR | n/a (avatar not sent) | ➖ |
| Model-binding 400 with null errorCode | server | ✅ |

## 5. Session lifecycle

| Topic | Status | Evidence |
|---|---|---|
| Cold-start restore via `Me` | ⚠️ works, but not part of the startup gate → Entry/Onboarding can flash before Home | `remote_session_probe.dart:39-70`; `startup_controller.dart:59` |
| Account-scoped cache in remote | ❌ `SessionScope.userId` never set in remote | `lib/shared/session/session.dart`; `dev_session_lifecycle.dart` only |
| Remote logout teardown | ❌ no SessionTeardown | `auth_bindings.dart:59-97` |
| Remember-me | ❌ `remember:false` cookie persisted and restored | `json_http_transport.dart:295-329` |
| Continue as | ✅ same as WEB (identifier only, no session reuse) | `device_preferences.dart:56-88` |
| Add / switch account | ➖ dev only | `home_bindings.dart:576-666` |
| Registration session timing | ⚠️ session opened at create-password, before avatar/notifications; kill there → next launch goes straight to Home | `users_api_client.dart:270-279` |
