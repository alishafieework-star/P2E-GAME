# 08 — User password: never cached, sent once

Owner rule (2026-12-12): Flutter must never cache or retain the user's password. It is sent to the backend only once, at
the moment it is needed. This report checks the backend's requirements and the Flutter code against that rule.
**[C]** confirmed in code · **[I]** inferred.

## 1. Where the backend needs a password

| Endpoint | Uses the password for | Opens a session? | Evidence |
|---|---|---|---|
| `general/auth/PlayerLogin` method 1 | Verify against the hash | Yes; with `mustChangePassword` it returns a `changeTicket` and no session | [C] `PlayerLoginService.cs:30-63` |
| `general/auth/ChangeInitialPassword` | Set the new password (with the ticket) | Yes | [C] `PlayerLoginService.cs:193-216` |
| `general/auth/ResetPlayerPassword` | Set the new password (with the reset ticket) | **Yes, directly** | [C] `PlayerLoginService.Reset.cs:113-140` |
| `general/player-registration/SavePassword` (email flow) | Stores the hash on the draft; `VerifyCode` creates the account | No | [C] `Registration.cs:168-181,252-270` |
| `general/player-registration/Complete` (mobile flow) | Hash and create the player | **No**: always `{registered:true, loginRequired:true}` | [C] `Registration.cs:202-237` |
| `general/auth/CheckPlayerPassword` | Strength check only; nothing stored | No | [C] `Reset.cs:14-18` |

- The server never echoes or logs the password in visible code. Responses carry flags only with `no-store`; traces log
  exception type names; only hashes are stored. Not inspected: the SRT core error handler (`Response_Error_ControlInternalServerError`). [C]/[I]
- `CheckPlayerPassword` would be an **extra transmission**. Neither the web nor Flutter calls it; both compute strength
  locally. Keep it that way. [C]

### Registration needs the password twice

After `Complete` (mobile) or `VerifyCode` (email), no session exists and no login ticket is returned. Opening a session needs
one of these:
- **`PlayerLogin` method 1**, which sends the password again;
- **an OTP login** (`SendPlayerLoginCode` + `PlayerLogin` method 2), which needs no password but sends a second SMS. [I]
  This works because `Complete` sets `mobileVerifiedAt` (`Registration.cs:231`) and OTP login accepts a verified mobile
  (`PlayerLoginService.cs:89,94`).

`ResetPlayerPassword` and `ChangeInitialPassword` already open the session inside the password call. `Complete` could follow
the same pattern, but that is a backend change (Q-18).

## 2. Flutter: every place a password exists

| # | Place | Finding | Verdict | Sev. |
|---|---|---|---|---|
| 1 | Enter Password screen and controller (`auth_password_screen.dart:27-42,65-67,137-140`; `auth_password_controller.dart:26,40,109-146`) | Text read and cleared at submit; state stores only its **length**; provider is autoDispose; obscured; `AutofillHints.password`; no suggestions or autocorrect | ✅ Compliant | — |
| 2 | Repository → source → `UsersApiClient.signIn` (`repositories.dart:66-73`; `stub_sources.dart:55-65`; `users_api_client.dart:193-207`) | Passed as a call argument into a local body map only | ✅ | — |
| 3 | `UsersApiClient` fields (`users_api_client.dart:31,56-65`) | No password field: only challenge ids, ticket, identifier and flags | ✅ | — |
| 4 | **`completeRegistration`** (`users_api_client.dart:245-280`) | Sends the password in `Complete` and then again in `PlayerLogin` method 1, within one submit. Plaintext stays in Dart locals across `SaveUserName` → `Complete` → `PlayerLogin` (up to 3 × 45 s timeout) | ❌ **Violates "sent once"** (forced by the backend contract; nothing is retained) | **Medium** |
| 5 | **Create Password state** (`auth_create_password_screen.dart:46,72-73,118-120,425`) | `password` and `confirm` mirrored into Riverpod state **on every keystroke**, and given to the strength widget. Blanked at submit (`:134-135`); provider is autoDispose | ⚠️ Retained in memory beyond the field | **Low–Medium** |
| 6 | Create Password fields (`auth_create_password_screen.dart:285-297,313-317,384-420`) | Cleared on submit, disposed; obscured; no suggestions or autocorrect; **no `AutofillHints.newPassword`** (UX only) | ✅ | — |
| 7 | Between create-password and avatar / notifications / All Set (`auth_flow.dart:127,137-204`; `app_router.dart:232-245`) | `AccountJourney` has no password field; no router `extra` | ✅ | — |
| 8 | Failures and retries (`auth_create_password_screen.dart:183-187,230-267`; `json_http_transport.dart:199-283`) | No automatic retry; the user retypes after a failure | ✅ | — |
| 9 | Forced change (`users_api_client.dart:294-311`) | Old password once (login), new password once (with the ticket); session opened by the server | ✅ (but see D-AUTH-15: it can be skipped silently) | — |
| 10 | Reset | Not wired remotely. The backend design is compliant (one send, session opened) | ➖ | — |
| 11 | Persistence: SharedPreferences, secure storage, remembered accounts, Continue as, restoration (`device_preferences.dart:52-88`; `secure_session_cookie_store.dart`; `remembered_account_sessions.dart`) | Identifier label and cookies only; no `restorationId` in `lib` | ✅ | — |
| 12 | Logs, transport, exceptions (`core/diagnostics/app_logger.dart:7-38`; `json_http_transport.dart:239-242,332-339`; `sources.dart:21-27`) | Redaction of `password` / `newPassword`; body not kept; exceptions carry only the fault. Gap: the JSON-text pattern misses `currentPassword` / `current` | ✅ / ⚠️ | Low |
| 13 | Analytics and crash reporting | None installed | ✅ | — |
| 14 | Dev fake stack (`data/fake/otp_api.dart:56,150,170-171,217,397-556`; `account_password_api.dart:32,262`) | Fixture passwords in code and a **plaintext in-memory** password map; runs inside the app when `APP_ENV=dev` (the default define). Not written to disk or logged. Compile-time excluded from stage and prod | ⚠️ dev-only | Low |
| 15 | Settings password change (outside scope, spot-checked) | State holds a ticket only; fields cleared on success and disposed | ✅ | — |

The reference web keeps the password in React state across registration steps (password step → avatar → Complete). After
registration it does **not** sign in automatically: the user types the password again on the sign-in form. [C]
`RegistrationForm.tsx:122-130`; `LoginForm.tsx:186`

## 3. What compliance needs (next phase)

1. **The registration double send (item 4)** needs a decision (Q-18):
   - **Backend (preferred):** `Complete` opens the session the way `ResetPlayerPassword` does, or returns a short-lived
     one-time login ticket.
   - **Client only, option A:** after `Complete`, open the session by OTP login (no password; a second SMS).
   - **Client only, option B:** after `Complete`, send the user to Enter Password like the web (the user retypes).
   - In every option, send `SaveUserName` at the username step so the password call stands alone.
   - Do **not** move `Complete` after the avatar step to send the avatar: that would keep the password across screens.
     Send the avatar separately.
2. **Item 5:** keep only derived values in state (length, rule flags, match flag), as `AuthPasswordState` already does, and
   read the text from the controllers at submit.
3. **Item 12:** extend redaction to `currentPassword`, `current`, `code`, `ticket` and `changeTicket`.
4. **Item 14:** make `APP_ENV=dev` an explicit define rather than the default, or keep fake credentials out of the app process.
5. Keep `CheckPlayerPassword` uncalled.
