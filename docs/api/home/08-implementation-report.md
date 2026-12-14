# Home and Welcome connected to the backend: implementation report (2026-12-14)

Plan `04-connection-plan.md`, phases 0–7, run in one session after the owner approved continuing to the end.
Backend unchanged. Nothing committed: the changes are in the working tree next to the uncommitted auth work.

## What works against the local backend (checked on the emulator)

| Scenario | Result | Evidence |
|---|---|---|
| Sign in (password) → Welcome Back | Real username and Points from Wallet | `evidence/01-welcome-back.png` |
| Home | Modules come from `home-layout/Get`; empty modules are hidden | `evidence/02-streak-popup.png` |
| App bar | Points, coins, avatar number and unread bell from the server | `evidence/04-…` |
| Streak popup (after no pending tour) → Claim | Coins 0 → 10 in the app bar; card shows the server's claimed state | `evidence/02-…`, `04-…` |
| Notifications | Real `player/inbox` item with server text and unread count | `evidence/03-inbox.png` |
| Admin publishes a new layout (title, info sheet) | Visible in the app after reopening it | `evidence/04-…`, `05-admin-info-sheet.png` |
| Session kept across app restart | Yes | — |

The test layout was replaced by the default order afterwards (published version 2).

## Built

- Transport and session (phase 1): one retry after a stale-token 401; full account scoping and cleanup on remote
  logout/expiry (`lib/app/lifecycle/remote_session_lifecycle.dart`); shared API client with envelope, ETag, gateway-text
  and Retry handling, GUID-only file URLs (`lib/shared/backend/`); game console log removed from release; fake account
  gateway no longer reachable outside the dev stack.
- Welcome (2): wallet balance, profile and avatar, welcome bonus from Missions.
- Home (3, 4): `features/home` layout repository with per-account cache, codec that drops unknown or broken items,
  skeletons, empty and error states, pull to refresh, resume/day refresh, retry of failed sections; stories, banners,
  event reels, daily streak (claim, popup D-492, days D-491), quest, tag blocks in all 15 `(layout, card)` pairs,
  info sheet with server icon and colour (O-006).
- Notifications (5): `player/inbox` and `player/notice-prefs`; 45 s foreground-only poll; a notice can open only a fixed
  set of app routes.
- Test tools (0): `dev_tools/home_probe/capture.dart` (records fixtures), `dev_tools/live_backend/admin.dart` (admin
  requests from a JSON step list). Passwords come from environment variables.
- Test accounts created on the local backend: `seed_home_p1`, `seed_home_p2`.

## Not verified live

- Banners, stories, reels, game blocks, quests: the local database has no content for them and no .NET SDK is installed
  to run the backend's generator. Covered by unit and widget tests only.
- All Set welcome bonus: needs a new phone registration with SMS.

## Not done (from the plan)

| Item | State |
|---|---|
| Game, campaign and mission targets (banner, story button, game cards) | Not tappable; those screens are not connected |
| Games, Mission, Store tabs and the account page | Still the dev sample, including in a signed-in real account |
| Reel like/save/share, story follow | Not wired |
| Welcome Back avatar | Shows the initial, not the server avatar |
| Claimed streak button | Label "Claimed", keeps the accent colour |
| Offline banner | Only when the layout refresh fails; no connectivity listener |
| Image disk cache; private lock-screen notifications (native) | Not done |
| Test-content fixtures for banners/stories | Not built (image upload needed) |

## Checks

`flutter analyze` clean; `tool/check_architecture.dart` passed; agent files up to date; new tests in
`test/{app,core,shared,features/home,features/notifications}`. Full suite with `--concurrency=3`: 2750 passed, 10
skipped, 0 failed. With the default concurrency it is unstable on this machine ("did not complete" in changing files,
also before this work).
Design System and viewer packages were not changed and not re-run. No golden baselines were touched.
