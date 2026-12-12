# 06 — Open, contradictory or unverified items

Each item needs an owner or backend answer, or a live check against a running environment, before the
implementation phase relies on it.

| ID | Question | Why it matters | Who / how to close |
|---|---|---|---|
| Q-01 | What are the real `REMOTE_API_BASE` and `Origin` values for stage and prod, and is that Origin in Persons `PlayerLoginPolicy.AllowedOrigins`? Config holds `*.p2e.example.com` placeholders. | Every pre-auth call fails with `403 ORIGIN_OR_CSRF_REJECTED` otherwise (B-AUTH-01). | Backend/DevOps |
| Q-02 | Is a native app expected to send the player web origin (e.g. `https://player.<host>`), or will the backend add a dedicated app origin or a different guard? Backend docs say "no Origin needed". | Determines the FL `REMOTE_API_ORIGIN` contract. | Backend owner |
| Q-03 | Authoritative password policy: code says 8–128 + four checks, docs say 11–128. Which one will production keep? | D-AUTH-01, DOC-01. | Backend owner |
| Q-04 | Authoritative username rule for registration: code `3–16`, web comment "owner decision 505"; FL uses 5–20. | D-AUTH-06. | Product owner |
| Q-05 | Does production nginx reach the gateway from a trusted address so per-player IP limits work? | B-AUTH-02: shared 30 req/15 min budget would block sign-in at scale. | DevOps |
| Q-06 | Desired remember-me semantics on mobile: should "remember: false" end the session at app close? Should the checkbox exist at all on mobile? | D-AUTH-07; Figma/flow decision D-139. | Product owner |
| Q-07 | Is OTP login (no password) a required product path for the app? Web offers it when `canUseOtp`. | D-AUTH-03. | Product owner |
| Q-08 | Are email registration and forgot-password in the app's MVP scope? | D-AUTH-12. | Product owner |
| Q-09 | Where does the welcome bonus come from (wallet summary, a campaign endpoint)? Is a bonus actually credited at registration? | D-AUTH-08 (`persons.player.registered` event exists; wallet effect not audited). | Backend owner |
| Q-10 | Should the session open only after the journey (avatar, notifications) like the web, or is the FL early login intentional? | D-AUTH-11; D-139 says signedIn only from All Set/Welcome Back. | Product owner |
| Q-11 | `Current.expiresAtUtc` wire format: confirm whether it carries an offset. | D-AUTH-14 (inferred from converter). | Live call |
| Q-12 | Enum wire format: confirm `identifierKind` and `userType` are integers. | Parsing. | Live call |
| Q-13 | Email resend during registration: does the draft (username, password) carry to the new attempt? | B-AUTH-06. | Backend owner / live test |
| Q-14 | Cookie 10-day Max-Age vs 180-day idle session: intended? | B-AUTH-04. | Backend owner |
| Q-15 | Is a specific `User-Agent` format required for the devices page? | D-AUTH-19. | Backend owner |
| Q-16 | Push (FCM/APNs) device registration at sign-in: out of scope for auth phase? Not found in auth endpoints. | Notification work (OD-6). | Product owner |

| Q-17 | Password reset: the server returns no prefix, digit count or cooldown. What resend countdown and code format should the app assume, and should the backend return them? | [07 §3.3](07-otp-verification.md#33-password-reset) | Backend owner |
| Q-18 | Registration needs the password twice (Complete, then PlayerLogin). Will the backend open the session in Complete (like ResetPlayerPassword) or return a one-time login ticket? Otherwise, choose OTP login or a manual sign-in after registration. | Owner rule "send once"; [08 §3](08-password-handling.md#3-what-compliance-needs-next-phase) | Backend + product owner |
| Q-19 | Certificate pinning for the gateway: required? | [09](09-auth-token-foundation.md) T-10 | Owner / security |
| Q-20 | Will all player APIs stay cookie-only (no Bearer) for the mobile app long-term? | [09 §1](09-auth-token-foundation.md#1-what-the-backend-requires-all-services) | Backend owner |

| Q-21 | Is the PWA an MVP target? If yes, will it be served from the player host (same origin as `/api`), which is the only setup the gateway allows? | [11 §4](security/11-security-audit.md#4-pwa-flutter-web-readiness) | Owner + DevOps |
| Q-22 | Play Integrity / App Attest for reward and claim endpoints? | S-RES-02 | Owner + backend |
| Q-23 | Screenshot protection on OTP, password, KYC and wallet screens? | S-STO-07 | Owner |
| Q-24 | How should "add another account" work on the web, where a browser has one cookie jar per host? | [11 §4](security/11-security-audit.md#4-pwa-flutter-web-readiness) | Owner + backend |

## Not verified in this audit

- **No live backend.** This machine has no `dotnet`, SQL Server, Redis, Docker daemon or Postman CLI, and gateway
  upstreams are Docker-internal (`p2e-gateway:80`). All backend behaviour is from code reading. Live observation was limited
  to the web front with the dev proxy failing (see [evidence/live-observation-2026-12-12.md](evidence/live-observation-2026-12-12.md)).
- The logged-in `player/security/*` actions (change password, logged-in reset, devices) were not code-read.
- Notification template activation and real SMS delivery.
- SQL collation for username uniqueness.

## Added during implementation

| ID | Question | Why it matters | Who / how to close |
|---|---|---|---|
| Q-25 | **Avatar model.** The app's Pick Avatar screen chooses a local character (12) and theme (6) drawn on the device. The server stores one avatar id (built-in 1–10, or an uploaded catalog id) and `POST player/profile/SelectAvatar {id}` selects from that catalog. Which one is the truth? Options: (a) the app maps its choices to server ids 1–10 (needs a mapping and matching art); (b) the app fetches `GET player/profile/Avatars` and shows the server catalog; (c) the app keeps local avatars and the server keeps the default. Today (c) applies: nothing is sent. | A player's avatar shown to others (leaderboards, social) comes from the server. | Owner + designer + backend |
