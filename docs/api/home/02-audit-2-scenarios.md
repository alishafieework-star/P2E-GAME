# Audit 2: Home and Welcome, backend scenarios and the required Flutter reaction (2026-12-14)

Read-only audit. No front or backend code changed. Each row: **if the backend does X → Flutter must do Y**, with evidence
(paths relative to `C:\Users\PC\source\repos\MCI\PlayToEarn\MainCode`; `SRT/` = `C:\Users\PC\source\repos\SRT\SRT.Core.Package\SRT.Core\src\SRT.Core`).
Audit 1 (`01-audit-1-analysis.md`) gives the endpoint map; this file covers behaviour at the edges.
Severity: **H** = wrong data, lost money/reward or broken session; **M** = broken module or confusing state; **L** = cosmetic.

## 0. Transport-level rules (apply to every Home call)

| # | Backend does | Flutter must | Sev | Evidence |
|---|---|---|---|---|
| T1 | Envelope `{status, data, redirectURL, message, errorCode}`, HTTP = `status` | Parse only when status 2xx **and** body is JSON | — | SRT/Domain/RequestsDomqins/ResponseData.cs:11-15 |
| T2 | Gateway: downstream service down → **502/503/504 with `text/plain`** body `"… TraceId: x"` (not JSON) | Treat as "service unavailable" for that module only; never JSON-decode; log TraceId; do not end session | H | gateway/src/Gateway.Web/Middleware/GatewayStatusMiddleware.cs:61-81 |
| T3 | Gateway: no route → **empty 404** | Treat as "not supported by this server" (hide module), not as "item missing" | M | same file :54-58 |
| T4 | Unhandled exception (DB down) in Apps → ASP.NET default 500, **not the envelope**; Notification → 500 `NOTIFICATION_INTERNAL_ERROR` | Module error state with retry; no decode assumptions | M | apps CatalogApiFilter.cs:13-14; notification NotificationApiFilter.cs:36-46 |
| T5 | 400 from model binding: `errorCode` **null**, message = binder text; runs before auth | Treat as a client bug: log, show module error, never show `message` | L | SRT/BaseConfigurations.cs:96-111 |
| T6 | No cookie / expired / revoked token → **401 `SESSION_INVALID`** | End session only for this code **and** only if the request carried the current token (already in `json_http_transport.dart:382`) | H | SRT/Authentication/CheckAuthMiddleWareAttribute.cs:129-148 |
| T7 | Auth service unreachable → **503 `AUTH_UNAVAILABLE`**, `Retry-After: 5`, cookie kept | Keep session; module "temporarily unavailable"; retry after `Retry-After` | H | same file :124-135, 326-342 |
| T8 | Bad user data from Auth → 401 `AUTH_ERROR` | Not a sign-out; retryable error (already in transport) | M | same file :221-226 |
| T9 | Non-player account → 403 `FORBIDDEN_ROLE` (Apps) / `ACCOUNT_TYPE_FORBIDDEN` (Notification) / `PLAYER_REQUIRED` (Persons) | Sign out with "account type not supported" copy; this is not a retry case | M | CheckAuthMiddleWareAttribute.cs:229-233; NotificationApiFilter.cs:84-85; persons PlayerProfile Get.cs:24 |
| T10 | Token rotation: **any** response may set a new `AuthToken`; access token lives 5 min, rotation threshold 15 s, old token accepted 30 s grace | Home sends ~7 requests at once: absorb Set-Cookie from every response (incl. errors and late responses, already done). A 401 on an older token while a newer one exists must **retry that request once** with the new token, not fail the module. The reference panel re-checks `Me` (2 s, 4 s) before treating a 401 as session end | H | AuthClient.cs:79-81; docs/reports/Backend/auth/03 line 8; panel `lib/auth/session.ts`, `inboxClient.ts:27-38` |
| T11 | Dates: `yyyy-MM-ddTHH:mm:ss`, **no zone**, host-local Tehran (Notification inbox and Missions `finalClaimableUntil` are UTC; check per field) | Parse zone-less dates as Asia/Tehran, never as device local; prefer server `secondsLeft`/`secondsToNextDay` for countdowns | H | SRT/Json/LocalDateTimeJsonConverter.cs:65-68 |
| T12 | Enums are numbers; unknown numbers can appear | Map unknown enum values to "unsupported" and hide that element, never crash | M | BaseConfigurations.cs:91-94 |
| T13 | No rate limit on Home/Wallet/Notification/Profile reads (only auth flow has the 30/15 min limit) | Still dedupe identical in-flight GETs (panel does, `dynamicRequest.ts`) and avoid refetch storms on resume | L | grep, both audits |

## 1. Layout `GET /api/apps/player/home-layout/Get`

| # | Backend does | Flutter must | Sev | Evidence |
|---|---|---|---|---|
| L1 | ETag `"hl-{version}.2"` with quotes; 304 only on **exact** string match per header value | Store the ETag byte-for-byte, send it alone in `If-None-Match` (no `W/`, no list) | M | Apps HomeLayout Get.cs:23-26; HomeLayoutRules.cs:66-67 |
| L2 | 304 with empty body | Reuse the persisted layout for **this account**; if none is stored (cache wiped), re-request **without** `If-None-Match` (panel does this) | H | panel `lib/loadLayout.ts:19-22` |
| L3 | `version: 0`: built-in sections, `key` = source name | Render normally; keys are not numeric | L | HomeLayoutService.cs:397-403, 428 |
| L4 | `sections: []` (every section hidden) | Show the **empty Home state** (app bar stays). Needs design: not in Figma | H | HomeLayoutRules.cs:89-94; Service.cs:405 |
| L5 | Unknown `source`, unknown tagBlock `layout`/`card`, unknown `viewAll.action`, or `request` not on the client allow-list | Drop only that section; keep the order of the rest (D-184 forbids substituting another module) | H | panel `lib/homeLayout.ts:62-69` |
| L6 | Same source twice is rejected by the server except `tagBlock` (0..n) | Support many tagBlocks with different `layout`/`card` on one page | M | HomeLayoutRules.cs `Clean` |
| L7 | `stories`/`banners` pinned first in the draft, but hidden sections are omitted | Do not assume positions; render strictly in received order | M | HomeLayoutRules.cs:94 |
| L8 | Admin publishes while the user is on Home: **all `key`s change** (new row ids) | On next layout read (pull, resume, re-open): replace the whole list; widget key = `version:key`; discard section caches of the old version | M | Service.cs:186-202, 221 |
| L9 | Layout call fails (network, 5xx, 503) | Show the stored layout and its cached sections; if none, full-page error ("Home didn't load", retry, support) | H | panel `HomePage.tsx:120-130` |
| L10 | Redis down → still 200 from SQL; stale-cache risk up to 24 h if a publish's cache write failed | Nothing to do client-side; note for backend | L | Service.cs:48-60, 460-469 |
| L11 | `title` null on non-tagBlock sections | Use the client's ARB heading for that source; tagBlock without title already gets the tag names from the server | L | HomeLayoutService.cs `Heading` |
| L12 | `skeleton {shape, card, count}` | Draw exactly that placeholder for that section; unknown shape → generic row skeleton | L | HomeLayoutRules.cs `Skeleton` |
| L13 | `?page=Home` (wrong case) → 400 `HOME_LAYOUT_PAGE` | Never send `page` for Home | L | HomeLayoutRules.cs:55-61 |

## 2. Section requests (each fails alone, decision 406)

General rule for every section: **loading → skeleton; 2xx empty → hide; error and no cached data → small "couldn't load, retry" row; error with cached data → keep cached data**. A hidden or empty section is "loaded" (all-failed screen only when every call failed: panel `lib/home.ts allFailed`).

### 2.1 Stories `studio-story/Row`

| # | Backend does | Flutter must | Sev | Evidence |
|---|---|---|---|---|
| S1 | Both arrays empty | Hide the row | M | panel `stories.ts:128-137` |
| S2 | Only one array non-empty | No divider; divider only when both exist | L | same |
| S3 | Campaigns down → `active=false`, campaign fields null, still 200 | Show stories without the "active" ring/badge; never write LIVE | L | StudioStoryService.cs:478-509 |
| S4 | Same story in `advertising` and `following` | Render both; mark ad copy with the "Ad" chip | L | :391, 434 |
| S5 | `logoFileId` null | Use the first story's `imageFileId` as the circle picture | L | StudioStoryController.md (task 85) |
| S6 | `opened` per story; old server sends only `openedCount` | Grey opened segments; start at first unopened, else first | L | panel `segmentOpened` |
| S7 | Ads fixed per player for `AdWindowSeconds` (30 s) | Refetch on resume is fine; do not cache the row across sessions | L | :389-419 |
| S8 | `POST Opened/Tapped` on ended/removed story → 404 (no errorCode); repeats are idempotent | Fire-and-forget; ignore 404; may retry once on network error | L | :515-534 |
| S9 | Platform circle `isPlatform` has no studio page, `isFollowing=false` | No "Follow" button and no studio link for it; name/logo from payload (never hard-code "My Game") | M | StudioStoryController.md |

### 2.2 Banners `home-banner/List?placement=1`

| # | Backend does | Flutter must | Sev | Evidence |
|---|---|---|---|---|
| B1 | `[]` | Hide the slider | M | HomeBannerService.cs:43 |
| B2 | 1 card | No dots/auto-advance (count follows payload, D-184) | L | — |
| B3 | Image only; `title`/`subtitle` are for tooltip / long-press | Draw picture only (Figma's text card is an erratum to log) | M | HomeBannerController.md |
| B4 | `linkKind` 1 = https `linkUrl`; 2/3/4 = `linkTargetId` | 1: open external browser only for `https`; 2 game, 3 campaign, 4 mission. Unknown kind → not tappable | M | :177-185 |
| B5 | Target game/campaign/mission deleted or unpublished: **not checked** server-side | Destination screen must handle its own 404 ("no longer available") and go back | M | :165-200 |
| B6 | Server caches 60 s per instance; window `showFrom ≤ now < showUntil` | Refetch on Home open and resume; never keep across days | L | :19, 36-43 |

### 2.3 Event reels `discover/Reels?kind=2&page=1&pageSize=10`

| # | Backend does | Flutter must | Sev | Evidence |
|---|---|---|---|---|
| R1 | Empty page | Hide | M | DiscoveryService.cs:545-551 |
| R2 | `pageSize` missing/0 → **1 item** | Always use the `request` string exactly as given (it carries pageSize) | M | :621-622 |
| R3 | Reel's game unpublished still returned | CTA opens the game; game page handles 404 | L | :549-550 |
| R4 | Like/Save/Share/View on an ended reel → 404 ("ریل تمام شده است.") | Revert optimistic like/save, show short message, remove reel from viewer | M | :605-615 |
| R5 | `View` counted once per player | Send once per reel when it fills the screen | L | :573-580 |

### 2.4 Daily streak `campaigns/player/streak/State`

| # | Backend does | Flutter must | Sev | Evidence |
|---|---|---|---|---|
| K1 | `enabled=false` (data still filled) | Show card in "off" state per `line`; no Claim button; no popup | M | HomeService.cs:130-150 |
| K2 | Claim while off → **409 `STREAK_OFF`** | Show server message, reload State | M | :199-200 |
| K3 | Second claim same Tehran day → 200 `replayed=true`, `pointsBalance=null` | Treat as success, no double animation; refresh balance from Wallet | M | :203-204, 239-263 |
| K4 | Wallet down → **503 `STREAK_CLAIM_UNCONFIRMED`**; State then `claimPending=true`, `claimedToday=false`, `showPopup` still true | Show "reward is being confirmed", keep Claim enabled; next Claim the same day pays it once. Do not show "claimed" | H | :134, 240-249 |
| K5 | Pending claim when Tehran day ends: Claim/State only look at today; **no retry worker found** | Backend question (Q3). Client cannot fix it; do not hide the risk | H | :121, 203 |
| K6 | Day changes at Tehran midnight by **server** clock; `nextDayAt` zone-less Tehran, `secondsToNextDay` | Count down from `secondsToNextDay` (not device time); at zero reload State; also reload on resume | H | :157-158 |
| K7 | `showPopup=true` | Show popup once, then `POST PopupShown` (returns new State); never re-show in the same session even if the call fails | M | :142, 180-193; panel `HomePage.tsx:246-251` |
| K8 | `restarted=true` with `restartedText` | Show the restart line; after Day 7 → Day 1 with `restarted=false` is normal | L | :162-175 |
| K9 | Claim result `pointsBalance` (may be null) | Update header from it when present, else re-read Wallet | M | HomeService.cs (claim result) |

### 2.5 Mission & Quest `missions/player/mission/Quests?page=1&pageSize=1`

| # | Backend does | Flutter must | Sev | Evidence |
|---|---|---|---|---|
| Q1 | `items: []` | Hide the module (owner rule) | M | MissionPlayerService.cs:166-168 |
| Q2 | `state` null (not started) / 1 / 2 | Button: Start / Continue / Claim-or-done per steps | M | Missions.cs:482-507 |
| Q3 | `secondsLeft` null = no end | Hide the countdown entirely (Figma shows one) | M | same |
| Q4 | `gameTitle` null when Apps is down | Hide the game line, keep the quest | L | same |
| Q5 | Step `paymentPending` / `paymentFailed` | Pending: "being paid"; failed: fixed failed copy, no button (decision 455 ب) | H | RewardController.md task 62 |
| Q6 | Ended quest returns only when requested by `idQuest` | Not relevant to Home list | — | :148-156 |
| Q7 | Only one quest per Home (`pageSize=1`) vs Figma carousel | Open question (audit 1, Q3) | M | — |

### 2.6 Tag blocks `apps/player/home-section/Items?id=…`

| # | Backend does | Flutter must | Sev | Evidence |
|---|---|---|---|---|
| G1 | Section id from an **old layout version** → **404 `HOME_SECTION_MISSING`** | Do not show an error row: re-read the layout (ETag) once, then rebuild. Only if still 404, hide the section | H | HomeLayoutService.cs:67-71 (verified) |
| G2 | Tags off → 200 empty | Hide | M | :86-89 |
| G3 | Cached 5 min per version/section/page/size | Client memory cache ≤ 5 min is safe | L | :27, 72 |
| G4 | `ratingAverage` unrounded double, 0/null = no rating | Format to 1 decimal; hide stars when ≤ 0 or null | L | :113 |
| G5 | `card=sponsored` | Show the "Ad" chip; info sheet only from `viewAll.infoSheet` | M | panel `HomePage.tsx:299-318` |
| G6 | `layout=carousel` with 1 item | No dots | L | — |
| G7 | `viewAll.infoSheet.items[].icon` = Material Symbols name, `color` `#RRGGBB` | Map the name to our Figma icon registry; unknown name → no icon (AGENTS rule 8 forbids `Icons.*`); `color` is a scoped server-color exception to register | M | HomeLayoutRules.cs `CleanViewAll` (infoSheet) |
| G8 | `viewAll.reelViewer.seconds` 3–60 | Auto-advance with that dwell | L | HomeLayoutRules.cs `CleanViewAll` (reelViewer) |

## 3. App bar, profile and avatar

| # | Backend does | Flutter must | Sev | Evidence |
|---|---|---|---|---|
| P1 | Wallet `Summary` for a brand-new player creates zero balances on read (200) | Show `0`, never "—" for a new account | M | wallet OwnerDirectory.cs:35-81 |
| P2 | `balances[]`: 1 Money, 2 Coin, 3 Point, 4 Token; use `available` | Points = currency 3, Coins = 2; unknown currencies ignored | H | WalletEnums.cs:15-25 |
| P3 | `isLocked=true` | Balances still shown; actions that spend are disabled (server will refuse) | M | wallet WalletContracts.cs:6-24 |
| P4 | Wallet down → 5xx | Keep last known balance for this account if any, else "—"; never 0 | H | — |
| P5 | `Mine.idAvatar` is an int, never null; **>10 = catalog (Plus) avatar** | Render 1–10 from bundled art; >10 needs the avatar catalog (not covered yet) → fallback to initial | M | persons PlayerProfileUOW.cs:23-27 |
| P6 | **Plus ended → server resets avatar on next `Mine` read** | Avatar cache is stale-while-revalidate: refresh `Mine` at sign-in, resume, after profile edit, after Plus change | M | AvatarCatalog.cs:98-110 |
| P7 | Wallet down → `levelKnown=false`, `level=1` | Hide the level, don't show "1" | M | PlayerProfile.cs:28-48 |
| P8 | Registration `Complete` with `idAvatar` null → avatar 1; out of range → 400 `INVALID_AVATAR` | Send the chosen avatar in `Complete`, or `profile/Update` with `idAvatarSpecified=true` after login | H | PlayerLoginService.Registration.cs:224, 232 |
| P9 | `Update` avatar >10 without Plus → 409 `PLUS_REQUIRED`; invalid → 400 no errorCode | Map 409 to "Plus required"; revert selection | M | PlayerProfileUOW.cs:182-184 |
| P10 | Docs say 1–10, code accepts up to 10000 | Client limits to its own catalog; backend doc mismatch to report | L | PlayerProfileController.md:78 vs UOW:182 |

## 4. Notifications (bell)

| # | Backend does | Flutter must | Sev | Evidence |
|---|---|---|---|---|
| N1 | No push / SignalR / WebSocket | Foreground polling only; nothing in background | H | PlayerInboxController.md "Push (ساخته نشده)" |
| N2 | `Latest?afterId=0` → only `lastId`, no items | First call after sign-in/resume sets the baseline silently | H | NoticePrefsService.cs:261-269 (verified) |
| N3 | >10 new since `afterId` → **newest 10 only**, oldest first; the rest are skipped | Never treat `items` as the full list: after any non-empty result reload `Unread` and the inbox; announce only the newest one | H | :270-272 (verified) |
| N4 | No notices → `lastId=0` | Keep baseline 0; next real notice arrives | L | :266 |
| N5 | Hidden notices excluded; Latest ignores retention, Unread applies it | Bell number always from `Unread`, never from counting `Latest` | M | :265 vs NoticeService.cs:953 |
| N6 | `quietNow` / `pausedNow` | No sound/vibration/banner, but still update the bell | M | NoticePrefsController.md |
| N7 | `urgent=true` (wallet/security) | May alert even in quiet hours if prefs allow | M | same |
| N8 | Poll interval | 45 s while foreground + immediately on resume; stop when backgrounded or signed out; `lastId` scoped per account | M | panel `NoticeAlertsHost.tsx:8, 46-49` |

## 5. Welcome

| # | Backend does | Flutter must | Sev | Evidence |
|---|---|---|---|---|
| W1 | Welcome reward is created **asynchronously** from `persons.player.registered`; may not exist right after login | All Set: if no row yet, retry a few times (e.g. 3 × 1 s); still none → hide the bonus row (never show a made-up amount) | H | missions EventHandlers.cs:152-168 |
| W2 | `WelcomeBonusPoints = 0` → no row at all | Hide the row | M | ClaimService.cs:115-118 |
| W3 | History has **no sourceType filter**; default window = last 30 days | Request `History?category=2` (Platform) and pick `sourceType==10 && sourceId==0` | M | Missions.cs:651-660 |
| W4 | Row state 4 PaymentPending | Still show "+N pts"; balance may not include it yet | M | ClaimService.cs:113-140 |
| W5 | Row state 5 PaymentFailed (after `PayoutFailHours`) | Do not show "added to your balance"; this is a support case | H | RewardController.md |
| W6 | Welcome Back: Summary currency 3 `available` | Show it; on failure hide the pill (panel does) | M | panel `LoginForm.tsx:319-325` |
| W7 | Avatar on both screens | From the account avatar cache / `Mine.idAvatar` | L | — |

## 6. Client-side scenarios without a backend rule (proposals)

| # | Scenario | Proposal |
|---|---|---|
| C1 | Logout / account switch | Wipe in-memory section data, poll baseline and layout reference; persisted layout and avatar are keyed by account id |
| C2 | Offline at cold start with persisted layout | Show layout + per-section cached data with an offline banner; actions (claim, like) disabled |
| C3 | Pull to refresh | Re-read layout (ETag) and all sections; keep data during reload; one toast if all fail |
| C4 | Resume after > 5 min | Same as pull-to-refresh, silently |
| C5 | Tehran date changes while app open | Invalidate day-scoped data (streak, banners, stories, rails, ads) |
| C6 | 2.0× text scale / RTL | Skeleton sizes from `skeleton.shape` must also scale; carousels mirror |

## 7. Backend questions found in this audit

1. **K5:** a streak claim stuck Pending at Tehran midnight is never retried (no worker found). Is the reward lost?
2. **T4:** Apps has no global exception handler; 500s are not in the envelope. Will the backend add one?
3. **L10:** a failed Redis write at publish can serve the old layout up to 24 h.
4. **P10:** avatar range 1–10 (doc) vs 1–10000 (code) on `profile/Update`.
5. **W3:** a `sourceType` filter (or a `welcome` endpoint) would make All Set reliable after 30 days and for paging.
6. **N3:** `Latest` silently drops notices beyond 10; acceptable for alerts only.
7. **B5 / R3:** banner and reel targets are not checked for publish state.

## 8. Flutter conformance today (spot checks)

| Rule | Status |
|---|---|
| T6/T8 session end only on `SESSION_INVALID` with current token | **Done** (`lib/app/platform/json_http_transport.dart:382-446`) |
| T10 retry once after a stale-token 401 | **Missing**: the 401 is returned to the caller; parallel Home calls will show error rows |
| T2/T4 non-JSON bodies | Transport returns raw text; each repository must check content before decoding (**to verify per repository**) |
| L1/L2 ETag | Transport keeps response `etag` and accepts request headers; 304 handling **missing** (no layout repository yet) |
| Everything in §1–§5 | **Missing**: Home repositories are `not_configured`; notifications use an invented `v1/notifications` contract |
