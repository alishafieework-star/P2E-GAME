# Audit 4: module by module, backend request → exact Flutter component and state (2026-12-14)

Read-only. Question: when the backend asks for something, do we show **exactly** that, with which component and which of
its states? Backend DTOs: `MainCode/*/src/GeneralDLL/DTO/**`; Flutter: `D:\projects\My-Game`.

Legend: ✅ exact match exists · ⚠️ component exists, needs mapping/inputs · ❌F component or state missing in Flutter ·
❌B backend does not send it · ✗ Flutter shows something the backend never asked for (must be removed or made data-driven).

**Correction to the final review (05):** it said "no Home module needs a new widget". This audit shows that is not fully
true: skeletons, the streak popup, the streak pending state, several quest states and viewer autoplay are missing (§9).

## 0. Page level

| Backend asks | Flutter today | Must become | Status |
|---|---|---|---|
| `sections[]` in this order, possibly empty, possibly several `tagBlock`s | Fixed list `home_screen.dart:42-60`, one instance per module | List built from `sections[]`; same module type may repeat (tagBlock) | ✗ / ⚠️ |
| `skeleton {shape, card, count}` per section | **No skeletons**: every section returns `SizedBox.shrink()` while loading (`home_stories_section.dart:24` etc.); layout jumps | Placeholder per shape (`stories`, `banner`, `row`+card, `carousel`, `ranked`, `streak`, `quest`) at final size | ❌F |
| Section fails alone, retry only that section | `SectionError` row (`lib/shared/widgets/section_error.dart:7`, provisional R-009) but retry **invalidates the shared provider** (all 6 extras modules reload) | One provider per section request | ⚠️ |
| Empty page | not handled | Empty Home state (design needed) | ❌F |
| `title` (server) | ARB titles per shelf (`game_shelf_section.dart:48-52`) | Server title, ARB fallback only when `null` | ✗ |

## 1. App bar

| Backend field | Component / state | Status |
|---|---|---|
| Wallet `balances[currency 3].available` / `[2]` | `AppBarWallet.points` / `.coins` (`home_app_bar.dart:73-82`); masked (D-259); unknown → `homeValueUnknown` | ⚠️ remote repo missing |
| Wallet `isLocked` | none | ❌F (not shown in Figma; keep data only) |
| Mine `idAvatar` 1–10 | `PlayerAvatar` (character mode) / `AccountAvatar` initial | ⚠️ map 1–10 to our 10 bundled characters; >10 = server file (`player/profile/Avatars` `guidFile`) → `AccountAvatar(image:)` |
| Mine `idFrame` (Plus) | none | ❌F frames are server files (`player/profile/Frames`); Figma Home shows no frame → ignore until designed |
| Mine `level`, `levelKnown` | not on Home app bar | — |
| Inbox `Unread.count` | `bell.hasUnread` switches artwork (`:85-90`) | ⚠️ count > 0 only; number not shown (Figma shows a dot) ✅ |
| Add coins | `addCoins` no-op (`:110`) | ⚠️ route to Shop coins (no server data needed) |

## 2. Stories (`stories` → `studio-story/Row`)

| Backend field | Component / state | Status |
|---|---|---|
| `advertising[]` then `following[]` | `HomeStoryTile` row (`widgets/home_story_tile.dart:16`) from one flat list | ⚠️ two groups + divider only when both non-empty |
| `isAdvertising` | no ad mark on tile | ❌F "Ad" mark (backend: the app draws it) |
| `isPlatform`, `platformName`, `platformLogoFileId` | sample title | ⚠️ never hard-code the name |
| `name`, `logoFileId` (null → first story image) | `title`, `artwork` | ⚠️ |
| `segmentCount`, `openedCount`, per-story `opened` | `ringSegments` only; **assert 1..10** (`:25`); fixed `Rose/500` | ⚠️ add opened segments (grey); ❌F more than 10 stories → assert fails: clamp or split |
| `active` (running campaign) | `liveLabel` → `_LiveTag` "LIVE" | ✗ backend says **never write LIVE**; show an "active" style instead (design needed) |
| `campaignKind` 1 campaign / 2 event / 3 offer, `campaignEndsAt` | none | ❌F countdown/kind chip in the viewer |
| `publishedAt` | `timeLabel` string | ⚠️ client formats relative time (backend doc) |
| `title`, `text`, `imageFileId` | `headline/title`, `description`, `artwork` | ⚠️ |
| `buttonTarget` 1 None / 2 Game / 3 Campaign / 4 Studio + `buttonTargetId` | `ctaLabel`, CTA `onPressed: () {}` | ⚠️ None → no button; others → route |
| `isFollowing=false` and not platform | none | ❌F small Follow button in viewer (decision 542 ب) |
| `POST Opened` / `Tapped` | none | ❌F |
| Viewer progress | `HomeStoryProgress` static, fills segment 0; **no autoplay** | ❌F per-story timer (no server duration → client constant, provisional) |

## 3. Banners (`banners` → `home-banner/List?placement=1`)

| Backend field | Component / state | Status |
|---|---|---|
| list count 0 / 1 / n | hidden / single slide no pager / timed pager (`home_event_banner.dart`, D-453) | ✅ |
| `image` (3:2 file id) | `image` | ⚠️ build public file URL |
| `title`, `subtitle` | not used (`label = slide.id`) | ⚠️ backend: tooltip on long press; also use as semantic label |
| `linkKind` 1–4, `linkUrl`, `linkTargetId`; 0 = no link | `destination` opaque; `onOpen: () {}` (`home_event_banner_section.dart:55`) | ⚠️ 0 → not tappable; 1 → external https; 2/3/4 → routes |
| dwell time | `displayFor ?? 5 s` | ❌B no field |
| Indicator | `AppPageIndicatorStyle.timer` | ✅ |

## 4. Event reels (`eventReels` → `discover/Reels?kind=2`)

| Backend field | Component / state | Status |
|---|---|---|
| `items[]` | `ReelCard` row (`lib/shared/widgets/reel_card.dart:14`, 140×248) | ✅ |
| `coverFileId`, `caption`, `title` (game), `studioName` | `poster`, `caption`, `gameName` | ⚠️ `gameIcon` has no source in ReelRow → hide icon or resolve from `idGame` |
| `views` | `viewCount` | ⚠️ format compact |
| `likes`, `shares`, `saves`, `isLiked`, `isSaved` | viewer `likeLabel`, `commentLabel` | ✗ backend has **no comments** (doc: "comments don't exist"): remove comment count; add share/save |
| `videoFileId`, `lengthSeconds` | **no video**, static `played` | ❌F video player (owner earlier deferred video) |
| `button` (server text), `link` (`/campaigns/{id}`, `/games/{id}`) | `ctaLabel`, no-op | ⚠️ text from server; route by parsed link |
| `viewAll.reelViewer.seconds` | none | ❌F auto-advance in viewer |
| `POST Like/SaveReel/Share/View` | none | ❌F |

## 5. Daily Streak (`dailyStreak` → `campaigns/player/streak/State`)

| Backend field | Component / state | Status |
|---|---|---|
| `title`, `line` | `title` = fixed `homeStreakTitle`, `description` | ✗ use server `title` and `line` |
| `days[] {day, points, spins, state, line}` | `HomeStreakDayView {label, dateNumber, dateSuffix, rewardLabel, kind}` | ⚠️ server gives **day number**, not weekday/date; Figma shows weekday + date → derive from `today` + offset, or show "Day N" (owner) |
| day `state` 1 claimed / 2 today / 3 coming | `HomeStreakDayKind {missed, done, today, upcoming}` | ⚠️ 1→done, 2→today, 3→upcoming; **`missed` has no server source** ✗ (server restarts to Day 1 instead) |
| `points` (coins since decision 590), `spins` (Day 7) | `rewardLabel` + `PriceTag(type: coins)` | ⚠️ spins not shown → ❌F "+1 spin" mark or use server `line` |
| `enabled=false` | none | ❌F "off" state of the card |
| `claimedToday` | **local `_claimed`**, lost on rebuild | ✗ must come from server |
| `claimPending` | none | ❌F "being confirmed" state, Claim stays active |
| `restarted`, `restartedText` | none | ❌F restart line |
| `showPopup` + `POST PopupShown` | **no popup widget** | ❌F (owner: design or reuse `HomeStreakSheet`) |
| `secondsToNextDay` | none | ❌F countdown to next claim (Figma has none on the card → keep for refresh only) |
| Claim result `title`, `line`, `spinLine`, `pointsBalance`, `replayed` | confetti only (`home_streak_section.dart:35`) | ⚠️ result copy from server; balance refresh |
| Details: `howItWorks[]`, `recent[]` | `HomeStreakSheet {title, explanation, days}` | ⚠️ sheet shows server `howItWorks` lines; `recent` not shown (no design) |
| `shieldComingSoon`, `shieldText` | — | always false/"" (decision 593) ✅ ignore |

## 6. Mission & Quest (`missionQuest` → `missions/player/mission/Quests?pageSize=1`)

| Backend field | Component / state | Status |
|---|---|---|
| `items[0]` only | `AppShelf(paged)` + indicator for many | ⚠️ one card, no dots (until backend sends more) |
| `gameTitle`, `idGame` | `QuestGame` icon/name/creator | ⚠️ **no game icon or studio in the quest row** → resolve from `idGame` or show title only |
| `title`, `description` | not on card (game name is the title) | ⚠️ owner: which text is the headline? |
| `state` null / 1 InProgress / 2 Completed | `started` bool → Start / Continue | ⚠️ ❌F Completed state |
| `steps[]` with `stepOrder`, `rewardPoints`, `state`, `locked`, `progress`/`goalTarget` | `QuestStep {rewardPoints, completed}` → `QuestProgress` | ⚠️ map `state==Claimed/Ready` → completed; `locked` not drawn |
| `currentStepOrder`, `stepCount` | `completed` count + `progressLabel` | ⚠️ |
| `finalRewardPoints`, `finalRewardTokens` | `QuestTotal {earned, possible}` | ⚠️ tokens not shown |
| `finalState` Ready / PaymentPending / PaymentFailed / Expired | none | ❌F claim/pending/failed/expired states |
| `secondsLeft` (null = no end) | `_LiveQuestCountdown` always shows D/H/M/S, deadline clamped to 0 (`quest_home_section.dart:138`) | ❌F hide countdown when null; expired state at 0 |
| step `boost.factorTitle` | none | ❌F (×2 chip; no design on Home) |
| "View All Missions" | `() {}` | ⚠️ `viewAll.missionsTab` |

## 7. Tag blocks (`tagBlock` → `home-section/Items`)

Card fields: `idGame, title, studioName, categoryTitle, iconFileId, coverFileId, ratingAverage, hasInAppPurchases, sortOrder, featured(always false)`.

### 7.1 Card variant → component

| `card` | Component | Inputs it needs vs what the server sends | Status |
|---|---|---|---|
| `game` | `GameCompactCard(appearance: detailed)` (`lib/shared/widgets/game_compact_card.dart:15`) | `rewardAmount/rewardUnit` required but **no reward in HomeRailCard** | ⚠️ ❌B reward badge; hide reward |
| `sponsored` | `SponsoredGameCard` (`lib/shared/widgets/sponsored_game_card.dart:14`) | `adLabel` (ARB), `rating`, no `onPressed` on Home | ⚠️ wire tap; header gets `AppBadge` Ad |
| `expand` | `GameExpandCard` (`games/.../game_expand_card.dart:11`) | needs `banner` (cover), `icon`, `actionLabel` "Play Now", `rewardAmount` | ⚠️ ❌B reward; caption from `hasInAppPurchases` |
| `reel` | `ReelCard` | needs `viewCount`, `gameIcon`, `caption` → **a game is not a reel** | ⚠️ new presentation input: game name + studio over cover (panel draws exactly that); viewCount hidden |
| `rank` | `GameActionRow(presentation: chart)` (`game_action_row.dart:17`) | `rank` = `sortOrder`, metadata `categoryTitle · rating`, action "Play" | ✅ reuse |

### 7.2 Layout → container

| `layout` | Container | Status |
|---|---|---|
| `row` | `AppShelf(layout: scroll)` | ✅ |
| `carousel` | `AppShelf(layout: paged)` + `AppPageIndicator(legacy)` when > 1 | ✅ (today only for multiplayer) |
| `ranked` | vertical list (Games `GamesChartList`/`gamesChartRows`) | ⚠️ extract for Home without chart filter chips |

### 7.3 All 15 pairs (server accepts every pair)

| card \ layout | row | carousel | ranked |
|---|---|---|---|
| game | ✅ Recommended today | ⚠️ compact card full-width per page | ⚠️ compact card in a column |
| sponsored | ✅ Discover today | ⚠️ | ⚠️ |
| expand | ⚠️ width 320 in a row | ✅ Multiplayer today | ⚠️ |
| reel | ⚠️ (7.1) | ⚠️ | ⚠️ |
| rank | ⚠️ row of chart rows (panel: 300 px) | ⚠️ | ✅ Top charts style |

Today the pair is chosen by `GameShelfKind` (`game_shelf_section.dart:73`: only multiplayer is paged/expand). It must be
chosen by `(layout, card)`. Widths per pair need a decision (panel values are a reference, not Figma).

### 7.4 Header and View All

| Backend | Component | Status |
|---|---|---|
| `title` | `AppSectionHeader.title` | ⚠️ server text |
| `card == sponsored` | `AppSectionHeader.badge: AppBadge` | ⚠️ derive |
| `viewAll` null | no action label | ⚠️ today always shown |
| `infoSheet {title, items[{icon, color, text}]}` | `HomeWhyAdSheet {title, paragraphs}` | ❌F rows with icon + colour (model + widget change); action label "Why this ad?" vs "View all": owner (panel uses "View all" text for every action) |
| `gamesTab` / `missionsTab` | `() {}` | ⚠️ tab switch |
| `reelViewer {seconds}` | none | ❌F |

## 8. Notifications on Home

| Backend | Component | Status |
|---|---|---|
| `Unread.count` | bell artwork switch | ✅ after rebinding |
| `Latest` new items while foreground | in-app banner (`notification_delivery_*`, fake only) | ⚠️ rebind; respect `quietNow`/`pausedNow` |
| List row `timeText`, `isToday`, `context`, `isRead`, `target` | inbox screen (fake contract) | ⚠️ server `timeText` instead of client time; group by `isToday` |

## 9. Missing in Flutter (must be built, not only mapped)

| # | Item | Needed for |
|---|---|---|
| M1 | Skeletons per `skeleton.shape` | every section |
| M2 | Per-section providers (retry one section) | every section |
| M3 | Empty Home state | `sections: []` |
| M4 | Streak: server claimed state, pending state, off state, restart line, popup, Day-7 spin mark | dailyStreak |
| M5 | Quest: completed, final reward ready/pending/failed/expired, no-countdown variant, locked step | missionQuest |
| M6 | Story: ad mark, opened segments, >10 segments, active style (no LIVE), campaign countdown, follow button, Opened/Tapped calls, viewer autoplay | stories |
| M7 | Reel: game-card-as-reel presentation, viewer autoplay with server seconds, like/save/share/view, remove comments | eventReels, tagBlock `reel` |
| M8 | Info sheet rows with server icon + colour | tagBlock viewAll |
| M9 | Action routing table (banner `linkKind`, story `buttonTarget`, reel `link`, viewAll, notification `target`) | all |

## 10. Shown by Flutter but never asked by the backend (✗) — must go

1. "LIVE" tag on stories.
2. Comment count in reels.
3. Streak `missed` day and client-held `claimed` state.
4. Fixed titles (streak, shelves) when the server sends `title`.
5. Always-visible View More / View All when `viewAll` is null.
6. Quest countdown when `secondsLeft` is null.
7. Reward badge on game cards (no field).

## 11. Owner decisions needed (new)

1. Streak day labels: server sends day numbers only; Figma shows weekday and date.
2. Streak popup and "active story" style: no Figma design.
3. Quest headline: `title` of the quest or the game name.
4. Header action text for `infoSheet` ("Why this ad?") vs other actions ("View all").
5. Card widths for the new `(layout, card)` pairs.

## 12. Plan impact

Phase 3 gains M1–M3 and the `(layout, card)` registry (§7). Phase 4 module PRs gain M4–M9 and the removals in §10, each with
a widget test per server state listed in §2–§7. Phase 6 acceptance adds: streak pending (stop Wallet), streak off,
quest without end time, story with 11+ stories, banner with `linkKind` 0, tagBlock with each of the 15 pairs.
