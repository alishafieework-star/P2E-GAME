# Final review: test content and backend-driven presentation (2026-12-14)

Owner questions: (1) during testing we must create and change backend content ourselves, using the backend's test-data
tools; (2) every Home component, module and state already exists in Flutter, but **what** is shown, **how** (variant,
single or timed slider, its timing) and sometimes **colour** is decided by the backend. Were these covered?

Short answer: (2) was covered only partly in audits 1–3 (order, presence, empty states, tagBlock `layout`/`card`,
`viewAll`, info-sheet colour). It was not checked field by field against the existing Flutter variants, and the plan
assumed manual admin edits for test content. This review closes both gaps and amends the plan (`04-connection-plan.md`, "Revision 2").

## 1. Test content: who can create what

Tool: `MainCode/Fronts/front_panelgeneratedata` (desktop app + CLI `dotnet run --project src/GenerateData.Cli -- <command>`).
Every command is idempotent, never moves a clock, is blocked on Production, and never logs passwords or tokens.

| Home content | Source of test data | How |
|---|---|---|
| Test accounts (players 1–5, dev1–2, operator, viewer, reviewer, sponsor) | `test-accounts` | CLI |
| Published games, studios, logos, photos, releases | Games tab steps 1–3 (dataset `_testdata/games-100`), or developer «تولید بازی» | app |
| Public and **admin tags** (feed `tagBlock`s) | «داده‌های پایه» → تگ ادمین, and Games card «تگ ادمین» (attach an admin tag to N games) | app |
| **Banners** (Home placement 1) | «داده‌های پایه» → بنرها (count, % active; cycles Home/Mission/Store) | app |
| **Stories** (developer and sponsor, advertising flag, approved or pending) | Developers / Sponsors tab → تولید استوری | app |
| Games header (Games tab) | Games card #6 «هدر بازی‌ها» | app |
| **Daily streak / wheel / tiles**, player4 with today claimed | `homeA` | CLI |
| **Quests and missions** (incl. sponsored quest) for one player | «مأموریت‌ها» tab cards (direct SQL, marker `generatedata:missions`) | app |
| Campaigns in every state, events, offers | `step6campaigns` | CLI |
| **Notifications** (TicketAnswered, TicketClosed) | `step5` support tickets, then an operator answer | CLI + admin |
| Notifications (survey, app step, identity) | `step4` surveys/apps, `step5kyc` | CLI |
| Login lock reset after rate limit | «عضویت» → «ریست محدودیت لاگین» | app |
| **Home layout (order, visibility, titles, tagBlock layout/card, viewAll, info sheet)** | **No generator.** Admin panel `player-front/home` (4011), or the admin API `admin/home-layout/SaveDraft` → `Publish` (also `Restore`, presets) | admin |
| **Event / game reels** | **No generator.** Developer upload + admin `ReelReview` | admin |
| Streak on/off, streak amounts | Admin `home/streak` (settings `Campaigns:Home:*`) | admin |
| Welcome bonus amount | Admin runtime setting `Missions:Rewards:WelcomeBonusPoints` | admin |

Not reachable without moving a clock (tool README): streak Day 2–7, Day 7 extra spin, restart after a missed day.
Those states are covered by widget tests with recorded payloads, not live.

**Decision for the plan:** we drive content ourselves with a small, repo-local test harness (Phase 0.6, below):
- run the generator commands above for base data;
- for what has no generator (layout, reels), call the **admin APIs** with the admin session, from a script that never stores
  the password (read from a local environment variable);
- every live acceptance test first **sets** the content it needs (publish layout X, add banner Y), then checks Flutter,
  then **restores** the previous layout (`admin/home-layout/Restore`), so tests are repeatable.

## 2. Presentation the backend decides, field by field

Status: ✅ backend gives it and Flutter has the component; ⚠️ Flutter has it but keyed differently / needs mapping;
❌B backend does not send it; ❌F Flutter has no variant for it.

| What | Backend field (source) | Flutter today | Status |
|---|---|---|---|
| Module presence and order | `sections[]` order (layout) | Fixed order in `home_screen.dart` | ⚠️ replace with layout list (Phase 3) |
| Module title | `section.title` (null → client copy; tagBlock without title → tag names) | ARB titles per shelf | ⚠️ server title first, ARB fallback |
| Placeholder shape | `skeleton {shape, card, count}` | per-section skeletons | ⚠️ map shapes: stories, banner, row, carousel, ranked, streak, quest |
| Game block arrangement | tagBlock `layout`: `row` / `carousel` (dots) / `ranked` (column) | `AppShelf` row, paged carousel, charts list | ⚠️ exists; selected today by `GameShelfKind`, must be selected by `layout` |
| Game card variant | tagBlock `card`: `game` / `sponsored` / `expand` / `reel` / `rank` | compact game card, sponsored card, `GameExpandCard`, reel card, chart row | ⚠️ all five exist across Home and Games; build a `(layout, card)` → widget registry. **Any of the 15 pairs is valid** (server `Clean` accepts every combination), so each pair must render, e.g. `rank` in a `row` |
| "Ad" chip on header | `card == sponsored` | Discover header chip | ⚠️ derive from `card` |
| View All / View More | `viewAll.action`: `infoSheet` / `gamesTab` / `missionsTab` / `reelViewer`; `null` hides it | 5 links pressable, no route (D-240) | ⚠️ wire per action |
| Info sheet ("Why this ad?") | `viewAll.infoSheet {title, items[{icon, color, text}]}` 1–8 rows | `HomeWhyAd {title, paragraphs}` | ⚠️ model change: rows with icon + colour |
| **Server colour** | `items[].color` `#RRGGBB` (the only Home colour field) | none | ⚠️ needs a scoped server-colour exception (register as override/decision; invalid → theme default) |
| **Server icon** | `items[].icon` Material Symbols name | AppIcon registry only (rule 8) | ❌F mapping table name → `AppIconId`; unknown → no icon. Owner decision |
| Reel viewer auto-advance | `viewAll.reelViewer.seconds` 3–60 (default 8) | reel viewer exists | ⚠️ pass dwell from server |
| **Banner slider: single vs multi** | count of `home-banner/List` items | D-453: one slide → no pager, no autoplay | ✅ |
| **Banner slider timer** | **no per-slide or per-slider duration in the banner API** (`id, image, title, subtitle, linkKind, linkUrl, linkTargetId`); the player panel has no server dwell either | D-453 expects `HomeEventSlide.displayFor`, else provisional 5 s | ❌B ask backend for `displaySeconds` (per banner or per section); until then the 5 s client default stays (already recorded as provisional in D-453) |
| Banner look | image only, 3:2 (owner 2026-12-01: text fields removed) | D-453: whole image is the button, no text | ✅ |
| Banner action | `linkKind` 1–4 + `linkUrl`/`linkTargetId` | `destination` opaque key | ⚠️ map kinds to routes |
| Games-tab header slider (not Home) | `headerMode` `rotate`/`slider`, `headerSeconds` 3–30 | Games hero | ⚠️ for the Games-page phase |
| Story ring | `segmentCount`, `openedCount`, per-story `opened` | `ringSegments` | ⚠️ add opened state |
| Story "active" / campaign timer | `active`, `campaignKind`, `campaignEndsAt` (zone-less Tehran) | `liveLabel` | ⚠️ never write LIVE (backend doc); show `active` style + countdown from `campaignEndsAt` |
| Advertising story | `isAdvertising` + divider when both groups exist | ad story tile | ⚠️ |
| Platform circle name/logo | `platformName`, `platformLogoFileId`, circle `name`/`logoFileId` | sample | ⚠️ never hard-code "My Game" |
| Streak card texts and state | `title`, `line`, `restartedText`, `days[] {day, points, spins, state 1/2/3, line}`, `enabled`, `claimedToday`, `claimPending`, `shieldComingSoon`, `shieldText` | `HomeStreak` (description, rewardLabel, days with 4 statuses) | ⚠️ remap: server has 3 day states (claimed/today/later) and no "missed" state; amounts are **coins** since decision 590 |
| Streak popup | `showPopup` + `PopupShown` | streak sheet | ⚠️ |
| Streak countdown | `secondsToNextDay` | — | ⚠️ |
| Quest card | `title`, `description`, `gameTitle`, `finalRewardPoints/Tokens`, `state`, `currentStepOrder`, `stepCount`, `steps[]`, `secondsLeft` (null = no timer) | quest card with timer | ⚠️ timer only when `secondsLeft` is not null |
| Quest carousel | `pageSize=1` → one quest | Figma shows dots | ❌B (or keep one; owner decision) |
| Event slider text/countdown in Figma | not in banners | not built (D-453) | ✅ consistent with D-453 |
| Recommended `+250 pts` badge | not in `HomeRailCard` | `RewardBadge` | ❌B badge hidden until backend sends it |
| Rating | `ratingAverage` (unrounded) | rating label | ⚠️ format 1 decimal, hide ≤ 0 |
| Download / web / in-app line | `hasInAppPurchases` (tagBlock); `instant`, `sizeBytes` (discover) | `GameAccess` | ⚠️ |

Conclusion: no Home module needs a **new** widget. What is missing in Flutter is the **selection layer**: today the
variant is chosen by the screen (shelf kind, fixed order); it must be chosen by server fields `(source, layout, card,
viewAll, counts, timers)`. Three things are missing in the **backend**: banner dwell time, quest carousel, reward badge on
game cards.

## 3. Corrections to audits 1–3

| Audit | Correction |
|---|---|
| 1 §3 | Event slider row: Flutter already matches the image-only backend (D-453). The remaining gap is only the **timer duration**. |
| 1 §6 | Add: `(layout, card)` → widget registry; info sheet model; server colour exception; streak day-state remap. |
| 2 §2.2 | Add B7: banner autoplay uses the D-453 provisional 5 s because the API has no duration; one banner never autoplays. |
| 2 §2.6 | Add G9: every `(layout, card)` pair is valid server-side and must render. |
| 2 §2.4 | Add K10: server day states are 1 claimed / 2 today / 3 later; Flutter's `missed` status has no server source. |
| 3 §6 | D6 confirmed as the only Home colour field; must be registered as a scoped exception. |

## 4. Plan changes ("Revision 2" in `04-connection-plan.md`)

1. **Phase 0.6, test-content harness:** a repo-local, dev-only tool (outside the app, e.g. `tool/live_backend/`) that
   - runs or documents the generator commands for base content;
   - signs in as admin/operator from environment variables and calls `admin/home-layout` (SaveDraft, Publish, Restore),
     banners, stories approval, streak settings;
   - defines named **content fixtures** (e.g. `empty-home`, `all-sources`, `30-sections`, `every-card-layout-pair`,
     `single-banner`, `many-banners`, `streak-off`) that a live test applies and then restores.
2. **Phase 3** adds the variant registry: `(source)` → module; for tagBlock `(layout, card)` → existing widgets; a widget
   test renders all 15 pairs.
3. **Phase 4** adds: info-sheet rows with server colour (register the exception) and icon mapping; banner dwell fallback;
   streak 3-state remap; story `opened`/`active`/countdown; quest timer only when sent.
4. **Phase 6** acceptance uses the harness fixtures instead of manual admin clicks, and adds:
   E11 publish `every-card-layout-pair` → Flutter shows each block in its variant;
   E12 one banner vs five banners → no pager vs timed pager;
   E13 edit info-sheet colour/text → Flutter shows it;
   E14 apply `empty-home` → empty state; restore → full Home.
5. **Backend requests** gain: banner `displaySeconds`, quest list size for the Home carousel, reward badge on game cards.
