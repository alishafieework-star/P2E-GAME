# Backend connection — Phase 1: authentication audit (Start → Home)

Date: 2026-12-12 · Type: read-only audit · Status: **complete for code; live backend verification pending**

Goal: a complete, evidence-based picture of the backend's Player authentication contract, from the first screen to an
authenticated Home, and of how the Flutter app differs from it, so the next phase can plan the connection without assumptions.

## Reports

| File | Content |
|---|---|
| [01-flow-map.md](01-flow-map.md) | Screens, steps, branches and transitions: reference web, backend state machine, Flutter |
| [02-api-contract.md](02-api-contract.md) | Transport, required headers, envelope, every endpoint, validation, OTP, rate limits, error codes |
| [03-session-and-data-lifecycle.md](03-session-and-data-lifecycle.md) | Tokens, cookies, rotation, session states, data ownership and storage, scenarios |
| [04-flutter-conformance.md](04-flutter-conformance.md) | Requirement-by-requirement comparison with the current Flutter code |
| [05-discrepancies.md](05-discrepancies.md) | All discrepancies with severity and evidence (Flutter, backend, web, docs) |
| [06-open-questions.md](06-open-questions.md) | Ambiguous, contradictory or unverified items, with owner |
| [07-otp-verification.md](07-otp-verification.md) | Focus: how to send the OTP code and how the server accepts or rejects it (verdict matrix, resend hazards) |
| [08-password-handling.md](08-password-handling.md) | Focus: the password is never cached and is sent once — backend needs vs Flutter, verdict per location |
| [09-auth-token-foundation.md](09-auth-token-foundation.md) | Focus: secure token storage and attachment to every request — app-wide foundation findings |
| [security/10-security-criteria.md](security/10-security-criteria.md) | Security criteria for Android, iOS and PWA (MASVS/ASVS based, prioritised) |
| [security/11-security-audit.md](security/11-security-audit.md) | Security audit of the Flutter client against those criteria, release blockers and remediation order |
| [evidence/live-observation-2026-12-12.md](evidence/live-observation-2026-12-12.md) | What was observed live in the reference web front |

## Sources and method

1. Reference web front `front_panelplayer` (Next.js). Code read in full for auth, and run locally on port 4003.
2. Backend services `persons` (Player auth and registration), `authentication` (JWT/sessions), `gateway` (Ocelot routing,
   origin guard), `notification` (OTP policy), shared `SRT.Core` (auth middleware, cookies, envelope). Code and docs read.
3. Flutter app `My-Game`: auth feature, bindings, transport, startup, session.
4. The auditor re-read the highest-impact claims directly in code: password and username rules, Origin guard, cookie-only
   auth, Flutter identifier classification, Flutter Complete body, Flutter cookie absorption.

No backend or web front source was changed. No token, password, signing key or fixture secret is recorded here.

## Summary of the state

**The Flutter app already has a real Users/Persons client** (`lib/features/auth/src/data/remote/users_api_client.dart`)
with the right base path, `X-Player-Auth`, `Origin`, a secure cookie jar, the response envelope, Retry-After and
the main phone registration and password sign-in. The connection is not a rewrite; it is a set of targeted fixes.

Main blockers and risks (details in [05](05-discrepancies.md)):

| Sev. | Count | Highlights |
|---|---|---|
| High | 5 + 1 backend | Password rule mismatch (8 vs 11, Persian letters); no username sign-in; OTP sign-in unreachable; resumed registration cannot finish; account-scoped cache/teardown missing in remote; **Origin mandatory and its production value unknown** |
| Medium | 11 + 3 backend | Username rule 3–16 vs 5–20; remember-me ignored; invented 3,500 bonus; AUTH_UNAVAILABLE treated as sign-out; avatar not sent; session opened before the journey ends; reset/email registration missing; collapsed error codes; `Current.expiresAtUtc` time zone |
| Low | 5 + 4 backend | Mobile `98…` prefix, Entry 429 lock, User-Agent, debug logs, fake backend drift |

Focused reviews added on 2026-12-12 (owner request):

| Focus | Verdict | Top items |
|---|---|---|
| OTP send and verify ([07](07-otp-verification.md)) | Wire format correct for `P-`/5 | Code entry hard-wired to one letter + 5 digits (other configs send malformed codes that burn attempts); reset not wired; never resend early (an early resend kills the valid code) |
| Password ([08](08-password-handling.md)) | Never persisted or logged | Sent **twice** at registration (Complete + PlayerLogin, forced by the backend: Q-18); create-password mirrors keystrokes into provider state |
| Auth token ([09](09-auth-token-foundation.md)) | Single shared cookie layer, secure storage, no leaks | **High:** a store read error kills all networking; rotation lost on timeout → false sign-out. Medium: any 401 clears the session, remember-off persisted, iOS reinstall restores the session, remote teardown missing, GET/POST-only transport |

Things the reference web front does wrong and must **not** be copied: see [05 §C](05-discrepancies.md#c-reference-web-front-vs-backend-do-not-copy-these-into-flutter).

## Limits

- No backend runs on this machine (no dotnet/SQL/Redis/Docker/Postman CLI; upstreams are Docker-internal). Response shapes,
  cookies and error codes come from code, not from live traffic. The request shape was confirmed live.
- Items needing a decision or a live check are in [06](06-open-questions.md). Q-01/Q-02 (base URL and Origin) block any
  real connection.

## Path abbreviations

- `MC/` = `C:\Users\PC\source\repos\MCI\PlayToEarn\MainCode\`
- `P/` = `MC/persons/src/`
- `SRT/` = `C:\Users\PC\source\repos\SRT\SRT.Core\src\SRT.Core\`
- `WEB` = `MC/Fronts/front_panelplayer/`
- `FL` = `D:\projects\My-Game\` (paths starting with `lib/`)
- Bare backend file names (e.g. `PlayerLoginService.cs`, `Registration.cs`, `Identity.cs`) are under `P/Persons.Services/Auth/`;
  controllers under `P/Persons.Web/Controllers/General/`.
