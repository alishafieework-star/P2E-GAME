# 12 — Auth security check on device (2026-12-14)

Android emulator, debug build against the local backend, test account only. Code reading plus the checks below.
Baseline: [11-security-audit.md](11-security-audit.md) and [../implementation/phase-09-release-and-audit.md](../implementation/phase-09-release-and-audit.md).

## Verified

| Check | Method | Result |
|---|---|---|
| Password not on disk | grep of the whole app data directory after sign-in | not found |
| Password and cookies not in logcat | grep of `adb logcat -d` | not found |
| Token at rest | file inspection | only in `FlutterSecureStorage.xml`, encrypted (Android Keystore key); no `AuthToken` in clear |
| Old token after Logout | `dev_tools/auth_api_probe/logout_replay.dart` | refused |
| Backups | manifest and rules | `allowBackup=false`, all domains excluded |
| Cleartext | network security config | release: none; debug: loopback only |
| Redirects with cookies | `json_http_transport.dart` | not followed |
| Password and OTP keyboards | code | no suggestions, no autocorrect; OTP also no learning |

## Findings

| ID | Severity | Finding | Proposal |
|---|---|---|---|
| F-01 | High | Against the real backend the account menu has no data source and shows only "Account information is unavailable", so **Logout cannot be reached**. Since D-486 every sign-in is saved, a player cannot sign out. | Keep Logout available when account data fails |
| F-02 | Medium | The phone or email stays in plain preferences (`rememberedRaw`) after Logout and is shown as "Continue as". | Owner decision: clear on Logout, or show masked |
| F-03 | Medium | No screenshot and recent-apps protection on password and code screens (S-STO-07). | `FLAG_SECURE` on those screens; iOS snapshot cover |
| F-04 | Low | An abandoned email registration keeps the typed password in memory until the process ends (`_draftPassword`). | Drop it when the auth flow is left |
| F-05 | Low | Password field does not set `enableIMEPersonalizedLearning: false`. | Set it for password fields |
| F-06 | Release blocker | No release keystore (S-CODE-07); no obfuscation in the build recipe unless the documented flags are passed. | Owner / DevOps |
| F-07 | Open decision | No certificate pinning (Q-19), no Play Integrity or App Attest (Q-22). | Decide before production |

Note: Dart strings are immutable, so a password cannot be overwritten in memory. The app clears fields and state
after use and lets the runtime reclaim them; a memory dump was not attempted.

Backend-side (not changed here): the identifier lookup tells whether a number or email is registered (rate limited);
the persisted cookie lives 10 days; player two-step sign-in is not handled by the app (D-AUTH-22).

## Fixed the same day (owner approved)

F-01 (D-488), F-02, F-04, F-05 (D-487) and F-03 (D-487, PE-022) are fixed. Verified on the emulator: the password
screen captures black, Log out from the unavailable-account page ends the session, and the phone number is gone from
preferences afterwards. The iOS snapshot cover is written but not built or tested (no macOS here).
F-06 and F-07 stay open.
