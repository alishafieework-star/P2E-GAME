# Auth API contract for the app (D-461, provisional)

Client-facing summary of the Persons/Users player authentication API. Source of truth is the backend code; evidence and
line references are in `docs/reports/Backend/auth/02-api-contract.md`, `03`, `07`, `08` and `09`. The client never invents
fields. Anything not listed here is not part of this contract.

## Transport

- Native: `<REMOTE_API_BASE>/<action>`, where the base ends at `/api/persons`. Web (D-462): relative `/api/persons/<action>` on the
  same origin as the app.
- Only GET and POST, JSON bodies (`application/json`).
- Pre-auth player actions need `X-Player-Auth: 1`. Native also sends `Origin`, which must be allow-listed in Persons and equal
  to the called host's origin. A browser sets `Origin` itself.
- Auth is cookie-only: `AuthToken`, `AuthRemember`, and (before sign-in) `PlayerPreAuth`. Bearer headers are ignored.
  The token never appears in a body. Any response may rotate `AuthToken` through `Set-Cookie`; the client applies it from
  every response, errors included.
- `PlayerPreAuth` binds one anonymous flow (resolve, OTP, registration) and lives 900 s, not refreshed.
- Envelope: `{status, data, message, errorCode}`. HTTP status equals `status`. Success is HTTP 2xx and `status` 2xx.
  `message` is generic; the client maps `errorCode` to its own copy (only `ON_BREAK` carries a user-ready message).
  A model-binding failure is a 400 with no `errorCode`. `Retry-After` accompanies 429.

## Actions (prefix `general/`)

| Action | Request | `data` |
|---|---|---|
| `auth/ResolvePlayerIdentifier` POST | `{identifier}` | `{exists, identifierKind 1 mobile / 2 email / 3 username, canUseOtp, otpDestination?, otpChannel?}` |
| `auth/PlayerLogin` POST | password `{method:1, identifier, password, remember}`; code `{method:2, challengeId, code, remember}` | `{mustChangePassword, changeTicket?, passwordChanged, loginRequired}` + session cookies |
| `auth/SendPlayerLoginCode` POST | `{identifier, requestId}` | `{challengeId, codePrefix, codeDigits, expiresAtUtc, resendAfterSeconds}` |
| `auth/ChangeInitialPassword` POST | `{changeTicket, newPassword, remember}` | `LoginResult` |
| `auth/SendPlayerPasswordResetCode` POST | `{identifier, requestId}` | `{maskedDestination}` only (always 200) |
| `auth/VerifyPlayerPasswordResetCode` POST | `{identifier, code}` | `{ticket}` (600 s, one use) |
| `auth/ResetPlayerPassword` POST | `{ticket, newPassword, remember}` | `LoginResult` + session cookies |
| `auth/Me` GET | none | `{id, userType (4 = player), fullName, ...}` |
| `auth/Logout` POST | none | none |
| `player-registration/SendCode` POST | mobile `{mobile:"9xxxxxxxxx", requestId}`; email `{identifier, requestId}` | `PlayerCodeResult` |
| `player-registration/VerifyCode` POST | `{challengeId, code}` | none (email flow creates the account here) |
| `player-registration/CheckUserName` POST | `{challengeId, userName}` | `{available, suggestions[<=3]}` |
| `player-registration/SuggestUserNames` POST | `{challengeId, seed?}` | `{available:false, suggestions}` |
| `player-registration/SaveUserName` POST | `{challengeId, userName}` | none |
| `player-registration/SavePassword` POST (email only) | `{challengeId, password, idAvatar}` | none |
| `player-registration/Complete` POST (phone) | `{challengeId, password, idAvatar?}` | `{registered:true, loginRequired:true}`, no session |
| `player-registration/Current` GET | none | `{found, step, mobileMasked?, emailMasked?, userName?, challengeId?, codePrefix?, codeDigits?, expiresAtUtc?, resendAfterSeconds, expired}` |
| `player/profile/Mine` GET, `player/profile/SelectAvatar` POST | see Persons player profile | after sign-in |

## Flows

- **Sign in with password:** Resolve → `PlayerLogin` m=1 → (`mustChangePassword` → `ChangeInitialPassword`) → `Me` → Home.
- **Sign in with a code** (only if `canUseOtp`, D-464): Resolve → `SendPlayerLoginCode` → `PlayerLogin` m=2 → `Me` → Home.
- **Forgot password:** `SendPlayerPasswordResetCode` → `VerifyPlayerPasswordResetCode` → `ResetPlayerPassword` (opens the session).
- **Phone registration:** `SendCode` → `VerifyCode` → `SaveUserName` → `Complete` → `PlayerLogin` m=1 → avatar → notifications → All Set.
- **Email registration:** `SendCode` → `SaveUserName` → `SavePassword` → `VerifyCode` (creates the account) → `PlayerLogin` m=1.
  A resend creates a new attempt without the draft: save the name and password again for the new challenge.
- The password is sent twice at registration (D-463); it stays in memory only, in a single-use holder.

## OTP rules

- Send the full code: `codePrefix` + digits (example `P-12345`). The prefix is case-sensitive; Persian and Arabic digits and
  outer whitespace are normalized by the server, nothing else.
- Prefix and digit count come from the response (current config `P-`, 5 digits; Persons accepts a 2-7 character prefix and 5-8
  digits). Never send a malformed code: it burns an attempt. Never send without a known prefix.
- 5 failed attempts kill the challenge (429 + `Retry-After`); a new code is needed. Life 300 s; resend cooldown 60 s.
- A resend needs a new `requestId`. Never resend before `resendAfterSeconds`: an early resend invalidates the still-valid code.
  The same `requestId` replays the same challenge (a network retry sends no new SMS).
- Reset send reveals nothing (no challenge, format or cooldown): the client runs its own countdown and assumes `P-`/5 only
  as a documented fallback.

## Validation (server authority)

- Password: 8-128 Unicode scalars, ASCII upper and lower letters, a digit, a symbol (any character that is not a letter or
  digit), not common. `PASSWORD_RULE` returns the rule flags in `data`.
- New username: `^[a-z][a-z0-9]{2,15}$` after trim and lowercase. Username sign-in (kind 3) is `^[a-z0-9_.]{3,100}$` (D-465).
- Mobile: space, `-`, `(`, `)` removed; Persian and Arabic digits to ASCII; `+98`, `0098`, `98` (12 chars) or a leading `0`
  stripped; must match `^9[0-9]{9}$`.
- Avatar `idAvatar` 1-10.

## Errors the client must map

`INVALID_CREDENTIALS`, `INVALID_OR_EXPIRED_CODE`, `RESET_CODE_INVALID`, `RESET_TICKET_INVALID`, `RESET_CONTACT_REQUIRED`,
`PLAYER_RATE_LIMIT` (+ `Retry-After`), `PLAYER_BUSY`, `PLAYER_IDENTIFIER_AMBIGUOUS`, `PLAYER_OTP_UNAVAILABLE`,
`PLAYER_REQUEST_CONFLICT`, `PLAYER_CONTACT_REGISTERED`, `PLAYER_IDENTITY_TAKEN_OR_PROOF_USED`, `INVALID_REGISTRATION_REQUEST`,
`PASSWORD_RULE`, `PASSWORD_UNCHANGED`, `INVALID_AVATAR`, `CREDENTIALS_CHANGED`, `ON_BREAK`, `ORIGIN_OR_CSRF_REJECTED`,
`ORIGIN_MISMATCH`, `PLAYER_REQUIRED`, `SESSION_INVALID`, and the 503 family (`AUTH_UNAVAILABLE`, `AUTH_DEPENDENCY_UNAVAILABLE`,
`OTP_UNAVAILABLE`, `PLAYER_LIMITS_UNAVAILABLE`, `SESSION_UNAVAILABLE`).

Session rule: only `SESSION_INVALID` (or a 401 answering a request that carried the current token) ends the session.
`AUTH_ERROR` and every 503 are retryable and keep it.

## Rate limits

Per IP per 900 s: 30 requests, 10 per IP + identity, 20 sends. `CheckUserName` and `SuggestUserNames` count against them, so
debounce and never call per keystroke.
