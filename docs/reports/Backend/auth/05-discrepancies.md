# 05 — Discrepancies, gaps and incompatibilities

Severity: **High** = auth fails or a security/privacy rule breaks for real users; **Medium** = a user-visible wrong
behaviour or a missing contract feature; **Low** = cosmetic, robustness or documentation.
Certainty: **[C]** confirmed in code (re-read by the auditor), **[R]** reported by a sub-audit with file:line, not re-read,
**[I]** inferred.

## A. Flutter vs backend (actionable in the next phase)

| ID | Sev. | Finding | Evidence | Cert. |
|---|---|---|---|---|
| D-AUTH-01 | High | **Password rule mismatch.** BE accepts 8–128 Unicode scalars; FL requires 11–128 UTF-16 units. FL treats Persian letters as symbols (`[^A-Za-z0-9]`), BE does not (`!char.IsLetterOrDigit`) → FL can accept a password the server rejects with `PASSWORD_RULE`, and rejects valid 8–10 char passwords. | BE `PlayerLoginService.cs:281-284`; FL `password_rules.dart:7-11` | C |
| D-AUTH-02 | High | **Username identifier not supported.** BE resolves `identifierKind 3` (`^[a-z0-9_.]{3,100}$`); FL classifies anything that is not email/phone as an invalid phone, so a player cannot sign in with a username. | BE `Identity.cs:12-26`; FL `identifier.dart:55-64` | C |
| D-AUTH-03 | High | **OTP sign-in unreachable.** FL maps every existing account to `registeredWithPassword` regardless of `canUseOtp`; `SendPlayerLoginCode`/PlayerLogin m=2 have no caller. Accounts without a password cannot sign in. | FL `users_api_client.dart:366-383,165-173` | C (mapping) / R (no caller) |
| D-AUTH-04 | High | **Resumed registration cannot finish.** Resume at step 2 routes verify success to Welcome Back (`Mine` fails pre-login); resume at step 4 uses the masked mobile, so the post-Complete PlayerLogin has no identifier and the redirect can loop. | FL `remote_session_probe.dart:79-102`; `auth_otp_controller.dart:292-389`; `users_api_client.dart:270-290` | R (+C for `_loginIdentifier`) |
| D-AUTH-05 | High | **Account-scoped cache not enforced in remote.** `SessionScope.userId` is never advanced and remote logout skips `SessionTeardown` → violates D-184/D-185 cache isolation on logout/account change. | FL `auth_bindings.dart:59-97`; `dev_session_lifecycle.dart:95,189,617` | R |
| D-AUTH-06 | Medium | **Username rule mismatch.** BE `^[a-z][a-z0-9]{2,15}$` (3–16); FL `^[A-Za-z][A-Za-z0-9]{4,19}$` (5–20) with a stale comment claiming the server uses `{4,19}`. FL blocks valid 3–4 char names and lets 17–20 char names reach the server. | BE `Registration.cs:114`; FL `models.dart:35-40` | C |
| D-AUTH-07 | Medium | **Remember-me ignored on device.** BE issues a session cookie (no Max-Age) when `remember:false`; FL ignores Max-Age/session semantics and persists every whitelisted cookie, so a non-remembered session survives restarts. | BE `SessionCookieService.cs:111-142`; FL `json_http_transport.dart:306-311` | C |
| D-AUTH-08 | Medium | **Invented welcome bonus.** All Set shows `offer?.points ?? 3500` and "bonus added" copy; remote has no welcome-offer source. Server-owned value fabricated by the client (D-184). | FL `account_journey_screens.dart:518-521`; `stub_sources.dart:13-18` | R |
| D-AUTH-09 | Medium | **`AUTH_UNAVAILABLE` treated as signed out.** BE 503 means "keep session, retry"; FL `restorePlayer`/`allowsHome` turn any failure into false → user is sent back to entry/password. | BE `CheckAuthMiddleWareAttribute.cs:326-343`; FL `users_api_client.dart:330-338`; `account_journey_screens.dart:37-69` | C (FL) / R (BE) |
| D-AUTH-10 | Medium | **Avatar never sent.** BE Complete accepts `idAvatar` 1–10 (default 1); FL drops it and applies the avatar locally. | BE `Registration.cs:174,224`; FL `users_api_client.dart:259-264` | C |
| D-AUTH-11 | Medium | **Session opened before the journey ends.** FL calls SaveUserName + Complete + PlayerLogin at create-password, before avatar/notifications; app kill there → next launch restores straight to Home, skipping those steps. WEB/BE open no session at Complete. | FL `users_api_client.dart:245-280`; BE `Registration.cs:215,236` | C |
| D-AUTH-12 | Medium | **Missing remote features:** forgot/reset password, email registration (SendCode email, SavePassword), SuggestUserNames. BE supports all. | FL `stub_sources.dart`; BE §2 of [02](02-api-contract.md) | C/R |
| D-AUTH-13 | Medium | **Error codes collapsed.** `PLAYER_IDENTIFIER_AMBIGUOUS`, `ON_BREAK` (server message), `CREDENTIALS_CHANGED`, `PLAYER_CONTACT_REGISTERED`, `PLAYER_IDENTITY_TAKEN_OR_PROOF_USED`, `PASSWORD_RULE` flags are mapped to generic faults. | FL `users_api_client.dart:723-748` | R |
| D-AUTH-14 | Medium | **`Current.expiresAtUtc` time zone.** It is a `DateTime` serialized by `LocalDateTimeJsonConverter` as Iran wall-clock without offset; parsing it as UTC shifts expiry by 3.5 h. (`PlayerCodeResult.expiresAtUtc` is a `DateTimeOffset` and is safe.) | BE `PlayerRegistration.cs:39-52`; `SRT/Json/LocalDateTimeJsonConverter.cs:7-10` | I |
| D-AUTH-15 | Medium | **Forced password change may be skipped.** `createPassword` returns early when an earlier registration challenge exists in the same process. | FL `users_api_client.dart:298` | C |
| D-AUTH-16 | Medium | **Startup gate does not wait for `Me`.** Entry/Onboarding can show, then jump to Home. | FL `startup_controller.dart:59`; `session_recovery.dart:5-10` | R |
| D-AUTH-17 | Low | Mobile normalization: FL does not strip bare `98` (12 digits) or parentheses; BE does. Input `98912…` is rejected locally. | FL `identifier.dart:55-63`; BE `MobileNumber.cs:11-45` | C |
| D-AUTH-18 | Low | Entry step ignores 429 Retry-After (no lock). | FL `auth_entry_controller.dart:450-459` | R |
| D-AUTH-19 | Low | No explicit readable `User-Agent`; BE stores the UA as the device name in the player's device list. | BE `SessionOpener.cs:26-48` | I |
| D-AUTH-20 | Low | Temporary `// #region agent log` diagnostics remain in auth files (disabled in product builds). | FL `core/diagnostics/agent_debug_log.dart:10` | R |
| D-AUTH-22 | Medium | Player two-step sign-in is not handled. Live `PlayerLogin` (2026-12-14) returns `data.twoStep` (`PlayerTwoStepPrompt`); when a player enables two-step, the first step answers with a prompt instead of a session, and the app has no second-step screen. Not in `docs/api/auth` contract. | BE `PlayerLoginService.cs:225`, `ClientAccount.cs:32`; FL `users_api_client.dart` `_afterLogin` | I |
| D-AUTH-21 | Low | Fake backend diverges from BE (6-char code without prefix, 8+ password, no Retry-After, different paths) → dev tests do not exercise the real contract. | FL `lib/features/auth/src/data/fake/otp_api.dart` | R |

## B. Backend internal / deployment risks (affect the client, not ours to change)

| ID | Sev. | Finding | Evidence |
|---|---|---|---|
| B-AUTH-01 | High | **Origin is mandatory for native clients**, contrary to backend docs saying Flutter needs no Origin. The app must send an `Origin` that is in Persons `AllowedOrigins` **and** equals the host it calls. Production config holds placeholder hosts (`*.p2e.example.com`). | `PlayerRequestContext.cs:44-52`; `GatewayOriginGuardMiddleware.cs:58-102`; `persons/docs/ai-knowledge/general/AuthController.md:112` |
| B-AUTH-02 | Medium | Rate-limit IP may be the nginx container IP for every player (gateway trusts XFF only from loopback) → one shared 30 req/15 min budget. | gateway `ClientIpPolicy`; `Handlers/RequestFromHeaderHandler.cs:20-23` |
| B-AUTH-03 | Medium | `PlayerPreAuth` 900 s hard lifetime, not refreshed: slow users fail mid-registration. | `PlayerRequestContext.cs:18-24` |
| B-AUTH-04 | Medium | AuthToken cookie 10 days vs 180-day idle server session. | `Persons.Web/appsettings.json:9-14`; `MultiSessions.md:56-62` |
| B-AUTH-05 | Low | Inactive account: Resolve returns `exists=true, canUseOtp=false` for mobile/username but `exists=false` for email. | `Identity.cs:66` |
| B-AUTH-06 | Low | Email resend may create a new attempt without the saved draft; VerifyCode then returns 200 without creating the account [I]. | `Registration.cs:77-98,252-270` |
| B-AUTH-07 | Low | Empty registration requestId returns `REGISTRATION_CONTACT_REQUIRED` (misleading). | `Registration.cs:16-17,45` |
| B-AUTH-08 | Low | Generic Persian `message` for most errors; only `ON_BREAK` is user-ready. | `AccountControllerBase.cs:12,36-46` |

## C. Reference web front vs backend (do not copy these into Flutter)

| ID | Sev. | Finding | Evidence |
|---|---|---|---|
| W-AUTH-01 | Medium | Mobile Complete sends `avatar`, BE reads `idAvatar` → chosen avatar ignored (default 1). | WEB `PlayerAuth.ts:62`, DTO `PlayerAuthDto.ts:28-33`; BE `PlayerRegistration.cs:5-17` |
| W-AUTH-02 | Medium | ForgotPassword hard-codes `P-`/5, has no countdown, never renews requestId, ignores Retry-After, title always "email". | WEB `ForgotPassword.tsx:24-80` |
| W-AUTH-03 | Low | WEB password rule 8–128 with Persian letters counted as symbols (BE disagrees on symbols). | WEB `lib/playerAuth.ts:21-26` |
| W-AUTH-04 | Low | WEB sends the typed mobile form (e.g. `09…`) to Resolve/PlayerLogin; relies on server normalization (works). | WEB `lib/playerAuth.ts:13-16` |
| W-AUTH-05 | Low | Username-first registration drops the typed username; Continue button says "phone" for usernames; no session check on `/`. | WEB `LoginForm.tsx:125-136,200` |
| W-AUTH-06 | Low | README and Postman mock are stale (Complete fields, `/api/users` prefix, missing endpoints, ≥15-char password). | WEB `README.md:39-68`; `postman/mocks/users/player-panel.cjs` |
| W-AUTH-07 | Low | Non-player session is redirected without Logout; cookie stays. | WEB `lib/auth/session.ts:8-11` |

## D. Documentation contradictions inside the backend

| ID | Topic | Docs say | Code does |
|---|---|---|---|
| DOC-01 | Password | 11–128 (`PlayerRegistration.API_REFERENCE.md:24`, `PlayerLogin.API_REFERENCE.md:61`); 6–128 (`FLUTTER_HTTPONLY_AUTH_CURSOR.md:129`) | 8–128 + four checks |
| DOC-02 | Email registration | `REGISTRATION_CONTACT_REQUIRED` | Accepted |
| DOC-03 | Origin for Flutter | Not needed | Required at Persons |
| DOC-04 | `FLUTTER_HTTPONLY_AUTH_CURSOR.md` | ClientLogin, `/api/users/...`, always-persistent rotation | PlayerLogin, `/api/persons/...`, AuthRemember controls persistence |
| DOC-05 | Device list | "no my-devices page" (`AuthController.md:110`) | `PlayerDevices.md` adds one |
