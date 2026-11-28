# Games comparison ledger

Every candidate was checked against the pre-Games inventory in `docs/reports/components/00-pre-games-baseline.md` and against families already found on these Games frames. One decision per family.

| Candidate | Checked | Same | Different | Decision | Effect on current callers |
|---|---|---|---|---|---|
| Games app bar `19191:20303` | `HomeAppBar`, `DownloadableGameAppBar`, `AppBarContent` | Avatar, wallet, 48px actions, `app-bar.action` | Home actions are profile, help, add coins. Downloadable bar has back and downloads, no wallet or search. Games adds bookmark with count and search. | **Extend** `app-bar.container` with a `games` category. | Home category stays unchanged. |
| Hero `19265:24560` | `FeaturedGameHero`, `HomeHeroBanner` `game.hero-banner`, `GameInfoRow` | Parallax banner, overlapping bar, identity row, small play action, caption | Sample art and copy differ. That is data. | **Reuse** | Home hero stays on the home feed. Games passes its own hero entity. |
| Section header | `AppSectionHeader` `collection.section-header` | Title plus trailing text action | Ad sections add an AD badge beside the title and the label “Why this ad?”. | **Extend** with an optional badge slot. Null badge keeps Home and Game Details. | Default call sites unchanged. |
| Horizontal shelves | `AppShelf` `collection.shelf`, `CollectionSection` | Horizontal, server-sized list | Item widget changes per section. | **Reuse** | Home shelves unchanged. |
| Compact cards | `GameCompactCard` `game.compact-card` | Instances are named `Game Compact Card`, 120×204 | None found on these frames. | **Reuse** | Home recommended and competition shelves stay valid. |
| Expand cards | `GameExpandCard` `game.expand-card` | Instances named `Games Expand Card`, 370×226, paged | Install games uses the existing paged pattern Home already uses for multiplayer. | **Reuse** plus existing `collection.page-indicator`. | No Home change. |
| Play / Get / Follow / Join / View All | `AppButton` `button.base` | Small and text buttons already exist | Label, icon, and enabled state are data. | **Reuse** | None. |
| AD badge and bookmark count | `AppBadge` `badge.base` | Small badge | Count versus word label. | **Reuse** | None. |
| Chart and bookmark chips | `AppFilterChip` / `AppFilterBar` | Single-select text chips | Games labels are product data. | **Reuse** | Shop’s separate `shop.filter-chip` stays shop-only (D-164). |
| Recent-search chips | `AppFilterChip` | Icon, label, dismiss | API already has `leadingIcon` and `onDismiss`. | **Reuse** | None. Geometry still needs a measurement check (output G). |
| Sponsored game card `19288:24260` | `GameCompactCard`, `GameInfoRow`, `EventOfferCard` | Game image, name, publisher, rating | 276×104 landscape row with a badge. Compact card is a 120px portrait tile. Event card is a banner plus reward. | **New** `games.sponsored-game-card` | None. |
| Reel tile | Compact card, media tile `game.media-tile` | Image and a game name | Portrait story tile with a view count and caption. No matching family. Player page absent. | **New** `games.reel-tile` | None. |
| Chart, bookmark, and studio game rows | `LeaderboardRankRow`, `GameInfoRow`, `MissionGameRow` | Row with an image and two text lines | Leaderboard row is a player, points, and rank. These rows are a game, a server action label, and optional bookmark or caption. | **New** `games.game-action-row` | Leaderboard stays in `leaderboard_board.dart`. |
| Laurel | `LeaderboardPodiumPlayer` | Decorative rank mark | Podium is a three-place stage, not a 32px inline mark. | Slot of the action row. Not its own family. | None. |
| Search field | `AppTextField` `text-field.general` | Text entry | No floating label, error, or password chrome. It replaces the wallet area of the bar. | **New** `field.search`, layer 1 | Text field API unchanged. |
| Search suggestion row | Action row, filter chip | Opens a query | Rank numeral, icon, title, trailing icon. No game action. | **New** `games.search-suggestion-row` | None. |
| Category tile | `MissionCategoryTile`, `ShopCategoryCard` | Icon and title | Subtitle is a game count. Mission tile is a mission category. Shop card is a shop category. | **New** `games.search-category-tile` | Those features stay owners of their tiles. |
| Studio card | `StudioCard` `game.studio-card` | Cover, logo, name, mark, tagline, games, button | Game Details puts the game shelf on the cover (`more-by`, node `18530:1911` on the old file). The new card puts games under the identity and has three body layouts, plus a sponsored layout with a cover badge and no bottom button. | **Extend** the same `componentId` with a presentation axis. | `more-by` remains the Game Details default. |
| Studio hero | `StudioCard`, account headers | Studio name and logo | Full-width hero, three stats, follow and notify. | **New** `games.studio-hero` | Studio card is not stretched into a page hero. |
| Follow / Following | `AppButton` | Label and icon change | Two observed visuals of one action. | **State** of the hero slot, rendered with `button.base`. | Game Details bookmark is a different entity. |
| Notify icon | `app-bar.action` icon buttons | Icon swap | Only seen beside Following. Independence from Follow is not shown. | **State** on the same slot. | None. |
| Live event card | `EventOfferCard` `game.event-offer-card` | Image, title, points | Adds a game identity row, a countdown, and a separate Join / Remind me button. | **New** `games.studio-event-card`. Points pill reuses `reward.badge`. | Game Details events keep the current card. |
| Follower perk | `AppBanner`, mission reward tiles | Title, status, action | Locked card has a Follow action. Active card drops the button, shows a check, and is shorter. | **New** `games.follower-perk` with states `locked` and `active`. | None. |
| Studio news row | Shop and mission list rows | Thumbnail, tag, time, title | Studio news has no shop or mission action. | **New** `games.studio-news-row` | None. |
| Coming soon | `EventOfferCard`, expand card | Image, title, reward | Adds a date line and a pre-register button. Only one state is drawn. | **New** `games.coming-soon-card` | None. |
| Page intro title | Section header | Title text | 30px title plus supporting line, no action. Used by Bookmarks and Top charts. | **New** `games.page-intro` | Section header keeps its action layout. |
| Why Ad? | `AppSheet` `sheet.app`, `AppDialog` `dialog.app`, legal reader | A future explanation surface | No Why Ad? frame. Cited node is the legal page. | **Unresolved** shell only. | Do not restyle the legal reader. |
| Reels player | `game.media-viewer` | Full-screen media | Viewer is a still gallery with a horizontal drag (D-126, D-128). Reels behavior is unspecified. | **Unresolved** | Media viewer unchanged. |
| Game destination of Play / Get | `GameDetailsScreen` | Game id route already exists under the current tab. | Install and instant play already branch inside that feature. | **Reuse** the route. Action label stays server data. | No second game page. |
| Bookmark page versus account library | `AccountGamesBody` bookmarks list | Both show saved games | Account library is an account surface. The cited page is a Games page with filters and row actions. | Games page uses `games.game-action-row`. Account list stays account-owned until a later promotion. | Do not fork a second bookmark store. |

`New` is used only where the nearest family has a different responsibility or anatomy. Presentation differences of one studio, one game, or one follow flag stay on the existing family.

## Component-stage audit additions

| Candidate | Closest existing family | Decision |
|---|---|---|
| Game search result | GS-16 | Add the `searchResult` variant for AD badge and chevron at `19218:24941`. |
| Studio Search Result Row | StudioCard | GS-33 at `19218:24810`. Compact logo, name and metadata with no cover, game shelf or footer. |
| Reel Action Rail | App bar action and button | GS-34 at `19347:23861`. Composes Like, Comment, Save and Share with count and label slots. Save targets the reel. |
| Reel Game Overlay | GameInfoRow and AppButton | GS-35 at `19347:23882`. Composes game identity, caption and independent full-width CTA. |
| Ad Explanation Content | AppSheet and AppButton | GS-36 at `19474:27530`. AppSheet owns the shell. This widget owns the caller-provided title, rows and confirmation. |
