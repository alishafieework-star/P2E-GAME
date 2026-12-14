# Plan: connect Flutter Welcome, Home and notifications to the real backend (2026-12-14, proposed)

Built from audits 1–3 in this folder. Status: **proposal, waiting for owner approval**. Nothing is implemented.

**Goal (definition of done for the whole plan):**
1. Content an admin changes in the admin panel (Home layout, order, banners, stories, info sheets, streak on/off) appears
   in the Flutter app after a refresh, with no app change.
2. The player's actions reach the backend and the backend state changes: daily streak claim (Wallet coins grow), story
   opened, reel like/save, notification read/hide.
3. The session stays safe: token only in secure storage and the shared transport, full cleanup on logout, no data from
   one account visible to another.

Working rules that apply to every phase (AGENTS.md):
- One phase per session; the next phase starts only after the owner approves the previous one.
- One PR per family × feature where possible; no navigation, motion or design changes inside a connection PR.
- Check `locked-files.md` before editing; record every decision in `decisions.md`, every Figma mismatch in `errata.md`.
- Backend is read-only for us. Anything the backend must change is listed as a request, never patched.
- Before finishing each phase: `dart format`, `flutter analyze`, `flutter test`, `tool/check_architecture.dart`,
  `sync_agent_files --check` in root, `packages/design_system` and `apps/design_system_viewer`.

---

## Phase 0: decisions and test bench (no product code)

| Step | Output |
|---|---|
| 0.1 Owner answers the open questions (audit 1 §8): event slider image-only, Recommended/Multiplayer/Competition as admin `tagBlock`s, one quest vs carousel, empty-Home design, Material-Symbols → our icon map, 45 s foreground poll | Decisions D-### in `decisions.md` |
| 0.2 Live capture on hub: sign in once with the test account in the player panel (4013) and record the real responses of every Home call, Wallet, Mine, Unread, Latest | `docs/api/home/fixtures/*.json` (personal data masked) + `05-live-capture.md` |
| 0.3 Confirm the published layout (version, sections) from admin (4011, `player-front/home`) | noted in 05 |
| 0.4 Prepare the test bench: test player `ptest44232`, a 2nd test player (account-switch tests), admin `srt`, hub Gateway `:8999`, `REMOTE_API_BASE` pointing at the Gateway for a `stage`-like Flutter build | `docs/api/home/test-bench.md` |
| 0.5 Send the backend questions (audit 2 §7, audit 3 §9) to the backend developer | one list, owner forwards |

**Gate:** owner approves the decisions and the fixtures exist. Login uses part of the 30-requests/15-min limit; capture is done in one session.

---

## Phase 1: transport and session foundation (security first)

Everything later depends on this. Fixes from audit 3.

| Step | What | Audit ref |
|---|---|---|
| 1.1 | Full `SessionTeardown` on remote logout, on `SESSION_INVALID` sign-out and on account switch: abort in-flight requests, stop pollers, wipe WebView cookies/storage, advance `SessionScope`, invalidate every account provider | A3 S6, S7, N9 |
| 1.2 | Gate `accountMenuGatewayProvider` behind fake mode | A3 F10 |
| 1.3 | Single retry of a request that got 401 while a newer token is already in the jar | A2 T10, A3 S2 |
| 1.4 | Shared response classifier: 2xx JSON envelope / 304 / non-JSON 502-503-504 (gateway text) / empty 404 (no route) / 503 `AUTH_UNAVAILABLE` + `Retry-After` / 403 role codes | A2 T1–T9 |
| 1.5 | `X-Player-Auth: 1` and matching `Origin` on every service, from the transport only | A3 C6 |
| 1.6 | ETag support: send `If-None-Match`, return 304 as a normal result | A2 L1–L2 |
| 1.7 | Tehran time helper: parse zone-less dates as Asia/Tehran; countdowns from server seconds; "Tehran day changed" signal | A2 T11, K6 |
| 1.8 | Strict id/URL helpers: GUID file ids → public file URL on the API host; https-only external links; digit-only ids | A3 D4–D7 |
| 1.9 | Remove release `debugPrint` of game console | A3 F11 |

**Tests:** transport unit tests (parallel rotation, stale 401 retry, late response, logout during flight, non-JSON bodies,
304); teardown test (account A → logout → account B sees nothing of A); integration test on hub: sign in, wait > 5 min,
call Mine twice in parallel → both succeed and the jar holds one token.
**Gate:** all green; owner sees the logout/account-switch demo.

---

## Phase 2: shared reads and Welcome

| Step | What | Backend |
|---|---|---|
| 2.1 | Balance repository | `GET wallet/player/wallet/My/Summary` (3 Points, 2 Coins, `available`) |
| 2.2 | Profile repository + account avatar cache (persisted per account, shown instantly, revalidated at sign-in/resume/after edit) | `GET persons/player/profile/Mine` (`idAvatar`, `level`, `levelKnown`) |
| 2.3 | Send the chosen avatar at registration (`Complete.idAvatar`) or right after login (`profile/Update` + `idAvatarSpecified`); map our avatar model to 1–10 | Persons |
| 2.4 | All Set bonus: Missions History, Welcome row (`sourceType 10`), short retry, hide if absent; Welcome Back points from Wallet | Missions, Wallet |
| 2.5 | App bar: avatar, points, coins, bell count (`inbox/Unread`) | Notification |

**Tests:** codec tests with live fixtures + broken variants (missing fields, unknown currency, Wallet down → `levelKnown=false`);
widget tests (balance unknown vs 0); live: register a new phone → All Set shows the admin's welcome amount;
Welcome Back points equal the player panel's.
**Acceptance:** admin changes `Missions:Rewards:WelcomeBonusPoints` → the next new account sees the new amount.

---

## Phase 3: Home layout engine

| Step | What |
|---|---|
| 3.1 | `HomeLayoutRepository`: `home-layout/Get`, ETag, persisted per account, 304 reuse, missing-copy re-request |
| 3.2 | Typed sections; client registry + request allow-list; unknown source/layout/card/action dropped, order kept |
| 3.3 | Home screen renders the received list (replace the fixed order in `home_screen.dart`); key `version:key` |
| 3.4 | Skeleton per `skeleton.shape`; per-section states (loading / hidden / error-with-retry / cached) |
| 3.5 | Empty Home and full-page error (per Phase 0 decision) |
| 3.6 | Refresh triggers: Home open, pull to refresh, resume after > 5 min, Tehran day change |
| 3.7 | 404 `HOME_SECTION_MISSING` → re-read layout once, then hide |

**Tests:** widget tests with many layouts (empty, one section, 30 sections, two tagBlocks, unknown source in the middle,
reordered); repository tests (200/304/error with/without cache).
**Acceptance (live):** admin reorders and publishes in `player-front/home` → pull to refresh in Flutter shows the new
order; admin hides a section → it disappears; no publish → second open gets 304.

---

## Phase 4: Home modules (one PR each, in this order)

| Module | Reads | Writes | Live acceptance |
|---|---|---|---|
| 4.1 Stories | `studio-story/Row` | `Opened`, `Tapped` | Admin approves a story (`games/stories`) → circle appears; opening it greys the segment after refresh |
| 4.2 Banners | `home-banner/List?placement=1` | — | Admin adds/removes a banner (`home/banners`) → slider changes (≤ 60 s server cache); tap routes by `linkKind`; external opens only https in system browser |
| 4.3 Daily streak | `campaigns/player/streak/State` | `Claim`, `PopupShown` | Claim → card shows claimed, coin balance in the app bar grows by the day's amount and matches the player panel; second claim → `replayed`; admin turns streak off (`home/streak`) → card off, Claim gives `STREAK_OFF`; Wallet stopped → "being confirmed", later claim pays once |
| 4.4 Mission & Quest | `missions/player/mission/Quests?page=1&pageSize=1` | — | No active quest → module hidden; admin activates one → appears |
| 4.5 Tag blocks | `apps/player/home-section/Items?id=` | — | Admin adds a block (title, tags, `card`, `layout`) → it appears with that card/layout; `sponsored` + `infoSheet` → "Why this ad?" shows the admin's text; edit the text → updated after refresh |
| 4.6 Event reels | `discover/Reels?kind=2` | `Like`, `SaveReel`, `View` | Approved event reel appears; like survives app restart (server state) |

Each module: hidden when empty, error row only for itself, strict decoding, no client-made content (D-184).
**Tests:** codec tests from live fixtures + variants; widget tests per variant (all 5 cards × 3 layouts for tag blocks).

---

## Phase 5: notifications

| Step | What |
|---|---|
| 5.1 | Replace the invented `v1/notifications` client with `notification/player/inbox/*` and `player/notice-prefs/*`; update `docs/api/notifications/README.md` |
| 5.2 | Bell: `Unread` on Home open, page change, resume, and after any non-empty `Latest` |
| 5.3 | Poller: `Latest?afterId=` every 45 s **foreground only**; baseline with `afterId=0`; `lastId` per account; stops before teardown |
| 5.4 | Inbox list, read, mark unread, hide/unhide, read all + undo (each undo is a server call) |
| 5.5 | Tap routing by `target.kind` allow-list (Ticket, Review, SurveyHistory, AppStep, Mission, RankReward, Identity); unknown → read only; same-account check |
| 5.6 | Local alert: sound/vibration/banner per prefs, `quietNow`/`pausedNow`; lock-screen private version |

**Tests:** poller unit tests (baseline, >10 new, logout mid-poll, 401 during poll, background); routing table tests (hostile
targets); live: admin answers the test player's support ticket → within 45 s the bell count rises and a local alert shows;
open → ticket page; count drops on the server (`Unread`) and in the player panel.

---

## Phase 6: end-to-end acceptance on hub (the demo)

One scripted run, recorded (screen video + network log), against the real backend:

| # | Scenario | Pass when |
|---|---|---|
| E1 | Admin reorders/hides Home sections and publishes | Flutter shows the new order after pull to refresh |
| E2 | Admin adds a tag block with an info sheet, then edits the text | Block and new text appear |
| E3 | Admin adds and removes a banner; approves a story | Slider and stories follow |
| E4 | Player claims daily streak | App bar coins = player panel coins; State `claimedToday`; Wallet history shows «جایزهٔ روز N» |
| E5 | Admin turns streak off | Card off; no claim |
| E6 | Admin answers a support ticket | Bell rises ≤ 45 s; tap opens the ticket; read updates the server |
| E7 | Stop the Campaigns container | Only the streak card shows its error; rest of Home works; restart → retry works |
| E8 | Idle > 5 min, then refresh | No error; token rotated once |
| E9 | Logout, sign in as player 2 | Nothing of player 1 (Home, avatar, bell, notifications) is visible |
| E10 | New registration | All Set shows the admin's welcome amount; chosen avatar is the one in `Mine` |

**Gate:** owner watches the recording and accepts.

---

## Phase 7: hardening and documentation

- Game WebView: restrict navigation, drop mixed content (audit 3 F12) — separate PR, owner approval.
- Remove the provisional contracts and fake-only paths that the real API replaced.
- Final `docs/api/home/README.md` contract, registers updated, backend request list status.

---

## Testing strategy (all phases)

| Level | Where | Runs in CI |
|---|---|---|
| Codec/unit | `test/features/<feature>/data` with fixtures from Phase 0 and broken variants | yes |
| Transport/session | `test/app/platform` | yes |
| Widget | variable layouts, every state, Light/Dark, RTL, 1.0×/2.0×, compact width (D-044) | yes |
| Live integration | `integration_test/*_live_test.dart` against hub, opt-in via `--dart-define=LIVE_BACKEND=…`, signs in once per run | no (manual on hub) |
| Manual E2E | Phase 6 script | no |

Live tests never store the test password in the repo; it comes from the local environment.

## Backend dependencies (not blocking, but they limit what Flutter can show)

1. Event slider text/countdown (banner is image-only).
2. Recommended / Multiplayer / Competition are not Home layout sources.
3. Streak claim stuck Pending after Tehran midnight is never retried.
4. Security: `client/auth/*` reachable via gateway; revoke not retried; no `X-Player-Auth`/rate limit on player writes.
5. No push: notifications stay foreground-polling until the backend adds device tokens and FCM.

## Rough size

| Phase | Size |
|---|---|
| 0 | 1 session |
| 1 | 1–2 sessions |
| 2 | 1 session |
| 3 | 1 session |
| 4 | 3–4 sessions (one per 1–2 modules) |
| 5 | 1–2 sessions |
| 6 | 1 session |
| 7 | 1 session |

---

## Revision 2 (2026-12-14, after the final review `05-final-review.md`)

- **Phase 0.6, test-content harness (new):** dev-only tool outside the app (`tool/live_backend/`). Uses the backend test-data
  tool (`front_panelgeneratedata`: `test-accounts`, `homeA`, `step5`, `step6campaigns`, base data banners and admin tags,
  developer stories, Missions tab) for base content, and the admin APIs (`admin/home-layout` SaveDraft/Publish/Restore,
  banners, story approval, streak settings) for what has no generator. Credentials only from local environment variables.
  Named content fixtures (`empty-home`, `all-sources`, `30-sections`, `every-card-layout-pair`, `single-banner`,
  `many-banners`, `streak-off`) are applied by each live test and restored afterwards.
- **Phase 3 (added):** server-selected variant registry. Module by `source`; tagBlock widget by `(layout, card)` using the
  existing Home/Games cards; all 15 pairs covered by a widget test. Titles from the server, ARB fallback.
- **Phase 4 (added):** info sheet rows with server icon (mapping table) and server colour (scoped exception in the
  registers); banner autoplay keeps the D-453 provisional 5 s until the backend sends a duration; streak day states remapped
  to the server's 3 states, coin amounts; story `opened`, `active` and campaign countdown; quest timer only when `secondsLeft` exists.
- **Phase 6 (added):** acceptance runs on harness fixtures, plus E11 every `(layout, card)` pair, E12 one vs many banners,
  E13 info-sheet text/colour edit, E14 empty Home and restore.
- **Backend requests (added):** banner `displaySeconds`, more than one quest for the Home carousel, reward badge on game cards.

## Revision 3 (2026-12-14, after audit 4 `06-audit-4-modules.md`)

- Phase 3 adds: skeleton per `skeleton.shape` (M1), one provider per section so retry reloads only that section (M2),
  empty Home (M3), `(layout, card)` registry for all 15 pairs (audit 4 §7).
- Phase 4 module PRs add the missing states M4–M9 and remove what the backend never asks for (audit 4 §10), with one
  widget test per server state.
- Phase 6 adds: streak pending (Wallet stopped), streak off, quest without end time, story with 11+ stories, banner with
  `linkKind` 0, each of the 15 tagBlock pairs.
- Owner decisions added: audit 4 §11.

## Revision 4 (2026-12-14, owner decisions D-490–D-493)

- D-490: items in audit 4 §10 are left as they are; no removal work in Phase 4.
- D-491: streak day labels (weekday, date) are derived by Flutter from `today` + day offset.
- D-492: Phase 4.3 adds the streak popup (our design on the existing modal pattern, provisional), shown on `showPopup`,
  then `PopupShown`; it waits for the Home tour to finish. Tests: tour pending → no popup; tour finished → popup once.
- D-493: Mission & Quest heading stays the Figma copy.

## Revision 5 (2026-12-14, after audit 5 `07-audit-5-network-behaviour.md`)

- Phase 1: connectivity signal, GET de-duplication, `Retry-After`, captive-portal rejection, per-request deadlines, no
  auto-retry for non-idempotent POSTs.
- Phase 3: persisted per-account section cache, offline banner, automatic retry of failed sections on reconnect, resume
  revalidation.
- Phase 4: per-action network rules (audit 5 §B2).
- Images: disk cache for public immutable files.
- Tests: fault-injecting fake transport; live airplane-mode Claim and stopped-service checks.
- Owner decisions D-490–D-494 are applied throughout.
