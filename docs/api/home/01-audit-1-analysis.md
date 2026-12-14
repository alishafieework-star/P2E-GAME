# Home and Welcome: backend analysis and gap plan (2026-12-14)

Analysis only. No front or backend code was changed. Backend was read, not modified.

Sources read:
- Reference client: `MainCode/Fronts/front_panelplayer/src` (Home: `components/home/HomePage.tsx`, `lib/homeLayout.ts`,
  `lib/loadLayout.ts`; frame: `components/shop/ShopChrome.tsx`; notices: `components/notices/settings/NoticeAlertsHost.tsx`;
  Welcome: `components/auth/LoginForm.tsx`). Read from source, so the shared rate limit (30 req / 15 min) was not spent.
- Backend: Apps `HomeLayoutRules.cs`, `HomeLayoutService.cs`, `DTO/Apps/HomeLayout.cs` and `docs/ai-knowledge/player/*`;
  Campaigns `StreakController.md`; Missions `RewardController.md`, `MissionOptions.cs`; Notification `PlayerInboxController.md`,
  `NoticePrefsController.md`; Persons `PlayerProfileController.md`; Wallet `MyController.md`.
- Figma `bhvCKliwxvkI59IYMt0MpU` (read-only): Welcome `20433:179161` (All Set), `20433:178653` (Welcome Back),
  Home `20433:180049`. The "INFORMATION" sublayer `I20433:180072;20229:134778` is the **"Why this ad?"** link.

## 1. Welcome

| Screen | Data | Endpoint |
|---|---|---|
| All Set (new account) | welcome bonus amount | No dedicated endpoint. The bonus is created by Missions from the `persons.player.registered` event (`RewardSourceType.Welcome = 10`, amount `Missions:Rewards:WelcomeBonusPoints`, default 3500, `0` = off). Read it from `GET /api/missions/player/mission-reward/History` (the Welcome row, title «جایزهٔ خوش‌آمد») or show the balance. The doc says: "the app reads this row or the points balance for All Set". |
| All Set | username | `GET /api/persons/player/profile/Mine` (`userName`) — already wired |
| Welcome Back | current points | `GET /api/wallet/player/wallet/My/Summary` → `balances[]`, `currency 3` = Points, `2` = Coins, field `available` |
| Both | avatar | `Mine.idAvatar` (1–10). Pictures are bundled in the app. |

Notes:
- The bonus is credited asynchronously; right after `Complete`+`PlayerLogin` the row may still be `PaymentPending` (state 4) or
  missing for a moment. Show the row only when it exists (current Flutter rule: no offer → no row), optionally retry once.
- The panel hard-codes `+3,500` on its entry page. Flutter must not (D-184): the amount is an admin setting.

## 2. Home: how the reference client works

1. `GET /api/apps/player/home-layout/Get` first. Response `HomeLayoutView { version, sections[] }`; headers `ETag: "hl-{version}.{revision}"`
   and `Cache-Control: no-cache`. Send the stored ETag in `If-None-Match`; `304` = keep the stored copy.
2. Draw every section's `skeleton { shape, card, count }` in layout order, then fire **all section `request`s in parallel**.
   Each section fills, hides (empty) or fails on its own (owner decision 406: one section failing never breaks Home).
3. If the layout call fails, use the last stored layout; with none, show the full-page error ("Home did not load" + retry + support).
4. Pull to refresh re-reads the layout and every section.

### Section catalogue (Home page)

| `source` | `request` (built by the server, never stored as a URL) | Data | Empty → |
|---|---|---|---|
| `stories` | `/api/apps/player/studio-story/Row` | `{ advertising[], following[], platformName, platformLogoFileId }`; circle `{ idStudio, isPlatform, isAdvertising, isFollowing, name, logoFileId, segmentCount, openedCount, active, stories[] }`; story `{ id, imageFileId, title, text, buttonTarget, buttonTargetId, opened, publishedAt, active, campaignKind, campaignEndsAt }`. `POST Opened/Tapped {id}` | both arrays empty → hide |
| `banners` | `/api/apps/player/home-banner/List?placement=1` | `[{ id, image (3:2 file id), title, subtitle, linkKind 1 url/2 game/3 campaign/4 mission, linkUrl, linkTargetId }]`. Picture only; title/subtitle are a tooltip | `[]` → hide |
| `eventReels` | `/api/apps/player/discover/Reels?kind=2&page=1&pageSize=10` | `{ items: Reel[], totalCount }` | hide |
| `dailyStreak` | `/api/campaigns/player/streak/State` | `StreakState` (days, claim, `showPopup`, `nextDayAt`, `secondsToNextDay`). `POST Claim`, `POST PopupShown` | `null` → hide; `enabled=false` → card off |
| `missionQuest` | `/api/missions/player/mission/Quests?page=1&pageSize=1` | `{ items: QuestRow[] }`, first item only | no item → hide |
| `tagBlock` (0..n) | `/api/apps/player/home-section/Items?id={id}&page=1&pageSize=10` | `{ items: HomeRailCard[], totalCount }`; card `{ idGame, title, coverFileId, iconFileId, categoryTitle, studioName, ratingAverage, hasInAppPurchases, sortOrder }` | hide |

`tagBlock` carries `layout` (`row` / `carousel` with dots / `ranked`) and `card` (`game` / `sponsored` / `expand` / `reel` / `rank`).
`viewAll` (not on stories/banners): `infoSheet {title, items[{icon, color, text}]}`, `gamesTab`, `missionsTab`, `reelViewer {seconds}`; `null` = no link.
The client must **drop unknown sources, unknown layouts/cards, unknown viewAll actions and any request path not on its own allow-list**, keeping the order of the rest.

Order and presence rules (server):
- Order is the admin's `sortOrder`. `stories` and `banners` are pinned 1st and 2nd **in the draft**, but a hidden section is
  omitted, so the client must not assume them.
- `version 0` (nothing published) = built-in order `stories, banners, eventReels, dailyStreak, missionQuest`.
- Every section can be hidden, so `sections: []` is possible. And every present section can still return empty data.
  → The fully empty Home is a real state and needs a design (not defined in Figma; see open questions).
- Max 30 sections; `key` is stable within one version only (use `version:key` as widget key).

### "INFORMATION" = "Why this ad?"

In the layout system it is a `tagBlock` with `card = sponsored` (the "AD" chip) and `viewAll.action = infoSheet`. Title and
1–8 rows (`icon` = Material Symbols name, `color` `#RRGGBB`, `text` ≤ 120) come inside the layout. There is also a
server-written `why { title, lines[4], button }` on `GET player/discover/Slot`, but that endpoint is **not** a Home layout source.

## 3. Figma Home vs what the layout can express

| Figma module | Backend today | Gap |
|---|---|---|
| App bar: avatar, points, coins, bell | `profile/Mine` (`idAvatar`, `level`), `wallet/My/Summary`, `notification/player/inbox/Unread` | not in layout (always present chrome) |
| Stories row | `stories` | ok |
| Event slider ("Royale Weekend Cup", tag, countdown, Join now) | `banners` is **image only** (text fields dropped 2026-12-01); Campaigns `player/campaign/HomeEvents` exists but is **not** a layout source | Figma card text/countdown cannot come from `banners` → erratum / ask owner |
| Discover games + "Why this ad?" | `tagBlock card=sponsored` + `infoSheet`; or `discover/Slot?slot=1` (not a source) | decide which |
| Recommended for You (+250 pts) | `game/ForYou` exists, **not a Home source**; tagBlock cards have no points badge | badge field missing |
| Event reels | `eventReels` | ok |
| Multiplayer / Competition | `home-rail/List?kind=1|2` exist, **not Home sources**; approximated by `tagBlock` (`expand` carousel / `game` row) | decide |
| Daily Streak | `dailyStreak` | ok |
| Mission and Quest (carousel dots, steps, countdown) | `missionQuest` returns pageSize=1 | only one quest |

`HomeRailController.md` still lists an older fixed Home (each block its own call); `HomeLayoutController.md` says the layout
replaced it ("does not call the older home lists"). **The layout is the authority**; the older lists are reachable only through
admin `tagBlock`s.

## 4. Caching (what the backend defines)

| Data | Backend rule | Client recommendation |
|---|---|---|
| Layout (incl. info sheets, titles, order) | ETag + `no-cache`; Redis 24 h only as a safety net, rewritten on publish | Persist per account with its ETag. On every Home open: show stored copy at once, revalidate with `If-None-Match` (304 is cheap). **No fixed 24 h TTL needed**; the ETag is the rule. |
| Tag block items | Redis 5 min per version/section/page | memory cache ~5 min; new layout version invalidates |
| Banners | 60 s server memory, cleared on admin edit | refetch on Home open / resume |
| Stories | ad choice fixed per player for `Apps:Stories:AdWindowSeconds` | refetch on open/resume; `opened` state changes after viewing |
| Streak | day changes at **Tehran midnight**; `nextDayAt` / `secondsToNextDay` given | refetch at `nextDayAt`, on resume, and after Claim |
| Top charts (Games tab) | rebuilt every night **00:00 Tehran**, `builtAt` | may keep until next `builtAt` |
| Ads / Slot | impressions counted once per Tehran day | do not cache across a Tehran day |
| Home rails | "do not cache across a Tehran day" | same |
| Profile / avatar | `idAvatar` only changes by `profile/Update` (or server reset when Plus ends) | persist per account, show instantly app-wide, revalidate `Mine` at sign-in, app resume and after profile edit (stale-while-revalidate, not forever) |
| Balance | none | refetch on Home open, resume and after any claim/purchase |

So the "midnight refresh" is real for **day-based** data (streak, charts, ad rotation, rails), not for the layout or the info
sheets, which change only when an admin publishes. A single client rule covers it: invalidate day-scoped caches when the
Tehran date changes (the server gives `nextDayAt`), and revalidate the layout by ETag.

## 5. Notifications

- No SignalR hub, WebSocket endpoint or push exists (`Push (ساخته نشده)` in `PlayerInboxController.md`: no device-token table, no
  FCM provider). Gateway only enables `UseWebSockets` and allows a SignalR header; no service maps a hub.
- The reference client **polls**:
  - `GET /api/notification/player/notice-prefs/Latest?afterId={lastId}` every **45 s** while visible, and on return to foreground.
    `afterId=0` returns only `lastId` (baseline, no alert for old items). Response `{ items[{id, kind, title, category, urgent}], quietNow, pausedNow, lastId }`, max 10.
  - `GET /api/notification/player/inbox/Unread` → `{ count }` for the bell, on every page change and on resume; and after Latest reports new items.
- Inbox: `player/inbox/List|Read|MarkUnread|Hide|Unhide|ReadAll|UndoReadAll|Kinds|SetKind`; prefs: `player/notice-prefs/Get|Set*`.

## 6. Flutter today vs needed

| Area | Flutter now | Needed |
|---|---|---|
| Home body | Fixed order in `home_screen.dart` (Stories, Event banner, Discover, Recommended, Reels, Multiplayer, Competition, Streak, Quest) | Layout-driven list from `home-layout/Get`; render by `source`; hide empty; per-section failure |
| Home data | `RemoteHomeExtrasRepository`, `RemoteGamesRepository`, `RemoteQuestsRepository` all return `not_configured` | One `HomeLayoutRepository` (ETag, persisted) + one section loader per source |
| Models | `HomeExtras` is one aggregate (stories, events, sponsored, reels, streak, whyAd) | Per-section DTOs as in §2; sealed `HomeSection` type; unknown → dropped |
| Why this ad | `WhyAdCache` in memory, from the aggregate | from `viewAll.infoSheet` (layout cache); icon names are Material Symbols — **AGENTS rule 8 forbids `Icons.*`**: needs an icon mapping decision |
| Balance | `RemoteBalanceRepository` = `not_configured` | `wallet/My/Summary` |
| Profile/avatar | `RemoteProfileRepository` = `not_configured`; avatar choice stays in memory (`ProfileSelection`, D-140); model is `mode/theme/character` | read `Mine.idAvatar`; **send the chosen avatar** (`Complete` accepts `idAvatar`, or `profile/Update` with `idAvatarSpecified`); map 1–10 to bundled art; persist per account |
| Welcome offer | `RemoteWelcomeOfferSource` stub | Missions reward History (Welcome row) |
| Notifications | `HttpNotificationRepository` calls an invented `v1/notifications/*` contract (`docs/api/notifications/README.md`) | Rebind to `player/inbox/*` and `player/notice-prefs/*`; 45 s `Latest` poll while foreground + resume; bell from `Unread` |
| Transport | cookie session already works; response `etag` header is kept | confirm request headers can carry `If-None-Match` and 304 is not treated as an error |
| Images | — | public files: `/api/file-management/general/Thumbnail|Preview/{guid}` |

## 7. Plan (proposed order, one PR each)

1. **Shared reads:** wallet balance, `Mine` profile + avatar cache, Unread count. Unblocks the App bar and Welcome Back.
2. **Welcome:** All Set bonus from Missions History; Welcome Back points from wallet; send the chosen avatar to the server.
3. **Layout core:** `HomeLayoutRepository` (ETag/304, persisted per account), allow-list, skeletons, full-page error, empty Home state, pull to refresh.
4. **Sections, one by one:** stories → banners → dailyStreak (+Claim/PopupShown) → missionQuest → tagBlock (5 cards × 3 layouts, viewAll, infoSheet) → eventReels.
5. **Notifications:** rebind inbox to the real contract, foreground poll of `Latest`, resume refresh. Retire the invented `v1/notifications` doc.
6. **Day boundary:** one Tehran-day clock that invalidates day-scoped caches at `nextDayAt`.
7. Record decisions (D-###) and errata (Figma event card vs image-only banner) in the registers.

## 8. Open questions for the owner

1. Event slider: Figma shows text, tag and countdown; the backend banner is image only. Keep image-only (backend rule) or ask backend for `campaign/HomeEvents` as a layout source?
2. Recommended / Multiplayer / Competition / Discover: accept admin `tagBlock`s as their only source (no `+250 pts` badge), or ask backend to add `ForYou`, `home-rail` and `Slot` as layout sources?
3. Mission & Quest: one quest (backend `pageSize=1`) or the Figma carousel?
4. Fully empty Home (no sections, or all empty): what should it show? Not in Figma.
5. Info sheet icons are Material Symbols names: allow a mapping to our Figma icon set (unknown name → no icon), since `Icons.*` is banned?
6. Poll interval for notifications: keep the reference 45 s in foreground, nothing in background (no push yet)?
