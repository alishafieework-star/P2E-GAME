# 01 — Screen and flow map (Start → Home)

Scope: from first launch to an authenticated Home. Home internals are out of scope.
Sources: reference web front `front_panelplayer` (abbrev. **WEB**), Persons backend (**BE**), Flutter app (**FL**).
Path abbreviations are in [README.md](README.md#path-abbreviations).

Legend: **[C]** confirmed in code, **[L]** observed live on 2026-12-12, **[I]** inferred, not executed.

## 1. Reference web flow (WEB)

```
/ (EntryScreen)
 ├─ Splash (always, 3.3 s; 0.6 s reduced motion)                         [C] EntryScreen.tsx:36-59
 ├─ Onboarding (3 slides, once per browser, localStorage player-onboarding-seen) [C][L]
 └─ LoginForm
     mount: GET general/player-registration/Current  (resume unfinished registration)  [C][L]
     A. Identifier ("email, mobile or username")
        POST general/auth/ResolvePlayerIdentifier {identifier}                [C][L]
        ├─ exists ───────────────► B. Sign-in (password | OTP)
        ├─ !exists, kind=1 mobile ─► SendCode{mobile} ─► R-mobile
        ├─ !exists, kind=2 email ──► SendCode{identifier} ─► R-email
        └─ !exists, kind=3 username ► "enter a mobile" sub-state ─► Resolve(mobile) ─► B or R-mobile
     B. Sign-in for an existing account
        password: PlayerLogin{method:1, identifier, password, remember}
        OTP (only if canUseOtp): SendPlayerLoginCode ─► PlayerLogin{method:2, challengeId, code, remember}
        forgot: SendPlayerPasswordResetCode ─► VerifyPlayerPasswordResetCode ─► ResetPlayerPassword
        result:
          mustChangePassword ─► C. ChangeInitialPassword{changeTicket,newPassword,remember}
          loginRequired      ─► back to B (password) with notice
          success            ─► Welcome Back (Me + wallet summary, errors swallowed)
                                 ─► router.replace(/dashboard or invite path)
     R-mobile: code ─VerifyCode─► username (CheckUserName ×n, SaveUserName) ─► password (local only)
               ─► avatar ─Complete{challengeId,password,avatar}─► alerts ─► done ─► back to A (must sign in)
     R-email:  username ─► password (local) ─► avatar ─SavePassword{challengeId,password,idAvatar}─►
               code ─VerifyCode (creates account)─► alerts ─► done ─► back to A
/dashboard  gate (ShopChrome): GET general/auth/Me
            player → render; null/401/non-player → "/"; other errors → message + Retry (stay signed in)
```

Key WEB facts (all [C], WEB report):
- There is no middleware and no "already signed in" redirect on `/`. A signed-in user sees splash and login again.
- Registration never creates a session. After "All set" the user returns to step A and signs in.
- Remember-me is a checkbox on step B only; it has no client-side effect (server cookie lifetime).
- "Continue as" uses localStorage `player-last-identifier`; normal logout does not clear it.
- Logout: `POST general/auth/Logout`, then `/`.

## 2. Backend flow and state (BE)

| Flow | Server sequence | Session opened? |
|---|---|---|
| Password login | ResolvePlayerIdentifier → PlayerLogin m=1 | Yes, `AuthToken` cookie, unless `mustChangePassword` (then `changeTicket`, no session) |
| OTP login | Resolve → SendPlayerLoginCode → PlayerLogin m=2 | Yes |
| Initial password | PlayerLogin → `changeTicket` → ChangeInitialPassword | Yes (`LoginResult`) |
| Reset | SendPlayerPasswordResetCode → VerifyPlayerPasswordResetCode (`ticket`) → ResetPlayerPassword | Yes (`LoginResult` + cookie) |
| Mobile registration | SendCode{mobile} → VerifyCode (proof, 600 s) → CheckUserName/SuggestUserNames (optional) → SaveUserName → Complete{challengeId,password,idAvatar?} | **No**: `{registered:true, loginRequired:true}`; client must call PlayerLogin m=1 |
| Email registration | SendCode{identifier=email} → SaveUserName → SavePassword → VerifyCode (creates the account) → Complete (acknowledge only) | **No** |

Registration step enum `PlayerRegistrationStep`: Mobile=1, Otp=2, UserName=3, Password=4 (`P/GeneralDLL/DTO/Users/SystemEnums/PlayerAuth.cs:8`).
Authority comes from the verified attempt plus the `PlayerPreAuth` flow cookie, not from the step number (`Registration.cs:239-249`).
Every anonymous step must finish within the 900 s `PlayerPreAuth` lifetime, which is not refreshed (`PlayerRequestContext.cs:18-24`).

## 3. Flutter flow (FL)

```
/startup (splash, onboardingSeen load, startupSessionRecovery)
 ├─ !onboardingSeen → /entry/onboarding
 └─ entry → /entry  (AuthEntryScreen)
       phone/email classify (no username class)
       Resolve → existing account → /entry/password        (always; see D-AUTH-03)
               → new phone       → SendCode → /entry/verify → /entry/username → /entry/create-password
                                   (SaveUserName + Complete + PlayerLogin here) → /entry/avatar
                                   → /entry/notifications → /entry/all-set
               → new email       → "not configured" in remote mode
       /entry/password → PlayerLogin m=1 → mustChangePassword → /entry/create-password (ChangeInitialPassword)
                                        → success → /entry/welcome-back
       forgot password → "not configured" in remote mode
 All Set "Start Playing" / Welcome Back "Let's Play" → GET Me (+ player/profile/Mine) → SessionStatus.signedIn → /home
Cold start: RemoteSessionRestore → GET Me → signedIn, else GET Current → resume step (lock)
```

Evidence: `lib/app/router/app_router.dart:71-262, 905-913`; `lib/app/startup/startup_controller.dart:56-90`;
`lib/features/auth/src/presentation/auth_entry_controller.dart:319-426`; `lib/app/startup/remote_session_probe.dart:39-102`;
`lib/features/auth/src/presentation/account_journey_screens.dart:37-69, 238-366`.

## 4. Flow-level differences (summary; details in [05](05-discrepancies.md))

| Topic | WEB | BE | FL |
|---|---|---|---|
| Username as identifier | Yes (kind 3) | Yes `^[a-z0-9_.]{3,100}$` | **No** (invalid phone) |
| OTP login for existing account | Yes when `canUseOtp` | Yes | **Unreachable** (always password) |
| Email registration | Yes | Yes | Stub in remote |
| Forgot / reset password | Yes | Yes | Stub in remote |
| Avatar sent to server | Yes (`avatar` / `idAvatar`) | `idAvatar` 1–10 | **No** |
| Session after registration | No (user signs in) | No | Auto PlayerLogin after Complete, before avatar |
| Session check on entry | No | n/a | Yes (cold-start `Me`), not part of the startup gate |
| Welcome offer value | wallet summary | wallet service | Invented `3500` fallback |
