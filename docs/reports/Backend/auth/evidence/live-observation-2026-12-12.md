# Live observation — reference web front, 2026-12-12

Environment: `front_panelplayer` started with `npm ci` and `npm run dev` (APP_ENV=local, port 4003). These are the only actions
taken in that repo; no source file was changed (`.env.local`, `node_modules`, `.next-dev` are generated and ignored).
The dev proxy target `http://localhost:8999` (gateway) was not running, and no backend could be started on this machine
(see [06](../06-open-questions.md#not-verified-in-this-audit)).

## Steps and results

1. `GET /` → splash, then onboarding (3 slides). No API call during splash/onboarding.
   After finishing, localStorage holds only `player-onboarding-seen`.
2. On the login form mount: `GET /api/persons/general/player-registration/Current` → 500 (proxy could not reach the gateway).
   The error was swallowed; the form rendered normally.
3. Typed a fictional username and pressed Continue:
   `POST /api/persons/general/auth/ResolvePlayerIdentifier` → 500. UI: "service temporarily unavailable, try again".
   Captured request (XHR hook):
   - Headers: `Accept: application/json`, `Content-Type: application/json`, `X-Player-Auth: 1`
   - `withCredentials: true`
   - Body: `{"identifier":"<typed value>"}`
   - No `Authorization`, language, device or request-id header.
4. After the error, the button read "Continue with phone" for a username input (copy bug W-AUTH-05).
5. No cookies visible to JS (expected: all auth cookies are HttpOnly; none were set because the backend was unreachable).

## Conclusion

The captured request shape matches the code-derived contract in [02](../02-api-contract.md). Response shapes, cookies,
OTP metadata and error codes still need a live run against a reachable gateway (Q-11, Q-12).
