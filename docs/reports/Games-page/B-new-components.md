# B — Components that need to be built

Nearest rejected or insufficient families are in the comparison ledger. None of these ids exist in code today.

| Key | `componentId` | Why it is new | Nearest existing | Earlier matrix |
|---|---|---|---|---|
| GS-14 | `games.sponsored-game-card` | Landscape sponsored row. Compact and event cards have other anatomy and other jobs. | `game.compact-card`, `game.event-offer-card` | No advertisement row in the Shop/Leaderboard/Missions matrix. |
| GS-15 | `games.reel-tile` | Story poster with a count and caption. No playback surface is included, because none is designed. | `game.media-tile` | None. |
| GS-16 | `games.game-action-row` | Game list with a server action. Player rank rows and info rows do not own Play/Get plus bookmark. | `LeaderboardRankRow`, `game.info-row` | `GameBoardTileCard` in the matrix is a leaderboard game-board tile, not this row. |
| GS-17 | `field.search` | Domain-agnostic query field. It does not take a game or studio model, so it is layer 1 even though Games is the first caller. | `text-field.general` | Matrix had no search field. |
| GS-18 | `games.search-suggestion-row` | Suggestion, not a game action. | GS-16 | None. |
| GS-19 | `games.search-category-tile` | Games category. Mission and shop tiles stay with their owners. | `MissionCategoryTile`, `shop.category-card` | None for Games. |
| GS-21 | `games.studio-hero` | Page hero with stats and follow. The studio card is a slider item. | `game.studio-card` | None. |
| GS-22 | `games.studio-event-card` | Event with a game row, countdown, and its own action. | `game.event-offer-card` | None. |
| GS-23 | `games.follower-perk` | Perk whose locked and active visuals differ, and whose Follow writes the studio follow flag. | `AppBanner` | None. |
| GS-24 | `games.studio-news-row` | Studio news. | Shop and mission rows | None. |
| GS-25 | `games.coming-soon-card` | Pre-register card. Second state is not drawn. | `game.event-offer-card` | None. |
| GS-26 | `games.page-intro` | Title plus supporting line shared by two pushed pages. | `collection.section-header` | None. |

Extensions that also need implementation work, without a new family id:

| Family | Work |
|---|---|
| `app-bar.container` | Generated `games` category from the live bar. Home rows in the generator stay as they are. |
| `collection.section-header` | Optional badge. Home and Game Details omit it. |
| `game.studio-card` | Four new presentations beside the existing `more-by`. |

Not accepted as build items:

| Item | Reason |
|---|---|
| A second copy of Home cards, shelves, or the hero | The existing families cover them. |
| A Reels player or a Reels View All page | No design. |
| A Why Ad? layout | No design. The legal page is not a stand-in. |
| A new game details screen | `GameDetailsScreen` already exists. |
| Per-label buttons for Play, Get, Open, and Install | One action slot. |
| A new bookmark store inside each card | One entity, many readers. |

## Audit additions

| Key | Component ID | Closest existing family | Rationale |
|---|---|---|---|
| GS-33 | `games.studio-search-result-row` | StudioCard | Compact logo, name and metadata with no cover, game shelf or footer. |
| GS-34 | `games.reel-action-rail` | App bar action and button | Composes Like, Comment, Save and Share with count and label slots. Save targets the reel. |
| GS-35 | `games.reel-game-overlay` | GameInfoRow and AppButton | Composes game identity, caption and independent full-width CTA. |
| GS-36 | `games.ad-explanation-content` | AppSheet and AppButton | AppSheet owns the shell. This widget owns the caller-provided title, rows and confirmation. |
