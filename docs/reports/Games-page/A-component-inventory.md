# A — Games component inventory

Report keys (`GS-##`) are traceability handles for this phase. The product identity is `componentId`. Proposed ids are not registered in code.

Status words: **implemented**, **extend**, **proposed**, **unresolved**.

| Key | Family | `componentId` | Layer | Figma | Decision | Responsibility | Used on | Data | States | Code today |
|---|---|---|---|---|---|---|---|---|---|---|
| GS-01 | Games app bar | `app-bar.container` | 1 | `19191:20303` | Extended, provisional | Avatar, wallet, `+`, bookmark action, search action | Games tab. Search replaces the wallet cluster with `field.search` and a back action. | Account profile, balance, bookmark count | Bookmark count is data. Actions use existing press motion (D-136). | `GamesAppBar` in `AppBarContent`. Wallet geometry provisional. |
| GS-02 | Bar action | `app-bar.action` | 1 | slots of `19191:20303` | Reuse | One icon action | Bookmark, search, back, notify | Callback plus optional badge | Enabled / disabled | Implemented |
| GS-03 | Count and AD badges | `badge.base` | 1 | `19393:3202`, `19218:25179` | Reuse | Short label or count | App bar, ad headers, sponsored covers, news tags | Server label or count | None beyond the badge contract | Implemented |
| GS-04 | Hero banner | `game.hero-banner` | 3 `games`, public to Home | `19265:24561` | Reuse | Parallax artwork behind the bar | Games and Home | Hero media from the page payload | Reduced motion holds still (D-104) | `HomeHeroBanner` |
| GS-05 | Featured game row | `game.info-row` inside the existing hero | 2 for the row; hero section stays in `games` | `19265:24568` | Reuse | Icon, name, creator, play, caption | Games hero, and the current Home hero | Same game entity as the play destination | Play label is server data | `FeaturedGameHero`, `GameInfoRow` |
| GS-06 | Section header | `collection.section-header` | 1 | base `19191:20966`; badged `19218:25168` | Extended, provisional | Title, optional badge, optional text action | Every Games section | Title and action label from the module payload | Action hidden when the payload omits it, matching the hidden buttons on the studio page | `AppSectionHeader` |
| GS-07 | Shelf | `collection.shelf` | 1 | `19191:20972` and siblings | Reuse | Horizontal or paged list | Cards, reels, studios, events | Item ids only | Page indicator only when the module asks for paging | `AppShelf` |
| GS-08 | Section frame | `collection.section` | 2 | section frames | Reuse | Header, body, optional footer, error row | Games modules | Module presence and order from the backend (D-184) | Hide when empty, as Home sections do | `CollectionSection` |
| GS-09 | Page dots | `collection.page-indicator` | 1 | `19191:20961` | Reuse | Active index | Install games | Index follows the shelf | — | `AppPageIndicator` |
| GS-10 | Compact game card | `game.compact-card` | 3 `games` | instances such as `19191:21065` | Reuse | Portrait game tile | Play instantly, Recommended, Competitive, studio Most popular | Game id | `detailed` / `simple` already exist | `GameCompactCard` |
| GS-11 | Expand game card | `game.expand-card` | 3 `games` | `19191:20960` | Reuse | Paged wide game card | Install games | Game id | Action label is data | `GameExpandCard` |
| GS-12 | Text and filled actions | `button.base` | 1 | `19265:24578`, `19341:23907`, `19469:26443` | Reuse | Play, Get, Follow, Join, View All, pre-register | Rows, hero, studio, events | Label, icon, enabled, destination id | Disabled when no destination exists (Reels View All) | `AppButton` |
| GS-13 | Filter chips | `chip.filter-chip`, `chip.filter-bar` | 1 | `19341:23900`, `19391:24245`, `19191:22241` | Reuse | Single-select filters and dismissible recents | Charts, bookmarks, recent searches | Server labels. Recent queries are account history. | `selected`, `onDismiss` | `AppFilterChip` |
| GS-14 | Sponsored game card | `games.sponsored-game-card` | 3 `games` | `19288:24260` | Implemented, provisional | Landscape sponsored game | Discover games on Games and Search | Advertisement id and target game id | None drawn beyond the card | `lib/features/games/src/presentation/widgets/sponsored_game_card.dart` |
| GS-15 | Reel tile | `games.reel-tile` | 3 `games` | `19346:23884` | Implemented, provisional | Poster tile | Game reels | Reel id, game id, view count, caption, poster | Tile only. Separate player appearance at `19347:23848`. | `lib/features/games/src/presentation/widgets/reel_tile.dart` |
| GS-16 | Game action row | `games.game-action-row` | 3 `games` | `19295:23479`, `19391:24253`, `19469:26459`, `19218:25085` | Implemented, provisional | Ranked or listed game with one action | Top charts, bookmarks, studio games | Game id | Configurations below | `lib/features/games/src/presentation/widgets/game_action_row.dart` |
| GS-17 | Search field | `field.search` | 1 | `19265:24546` | Implemented, provisional | Query entry without form chrome | Search | Query text | Empty, filled, focus, and clear, with filled reference `19265:24551` | `packages/design_system/lib/src/components/fields/app_search_field.dart` |
| GS-18 | Search suggestion | `games.search-suggestion-row` | 3 `games` | `19191:22421` | Implemented, provisional | Ranked suggestion | Top searches | Suggestion target id | — | `lib/features/games/src/presentation/widgets/search_suggestion_row.dart` |
| GS-19 | Search category | `games.search-category-tile` | 3 `games` | `19228:25263` | Implemented, provisional | Category entry | Search categories | Category id, count | — | `lib/features/games/src/presentation/widgets/search_category_tile.dart` |
| GS-20 | Studio card | `game.studio-card` | 3 `games` | `19249:24727`, `19310:23433`, `19406:24488` | Extended, provisional | One studio, several layouts | Studios slider, featured-studios ad, Other studios, Game Details more-by | Studio id | Presentations below | `StudioCard` with default `moreBy` and four additional presentations |
| GS-21 | Studio hero | `games.studio-hero` | 3 `games` | `19469:26419` | Implemented, provisional | Studio identity, stats, follow | Studio page | Studio id | Follow and notify visuals below | `lib/features/games/src/presentation/widgets/studio_hero.dart` |
| GS-22 | Studio event | `games.studio-event-card` | 3 `games` | `19397:24327` | Implemented, provisional | One live event | Studio live events | Event id, game id | Action label `Join` or `Remind me` is data, not two widgets | `lib/features/games/src/presentation/widgets/studio_event_card.dart` |
| GS-23 | Follower perk | `games.follower-perk` | 3 `games` | `19397:24399`, `19400:24478` | Implemented, provisional | Perk locked until follow | Studio page | Studio id, perk copy | `locked`, `active` | `lib/features/games/src/presentation/widgets/follower_perk.dart` |
| GS-24 | Studio news | `games.studio-news-row` | 3 `games` | `19397:24416` | Implemented, provisional | News item | Studio news | News id | Tag is `badge.base` | `lib/features/games/src/presentation/widgets/studio_news_row.dart` |
| GS-25 | Coming soon | `games.coming-soon-card` | 3 `games` | `19397:24451` | Implemented, provisional | Unreleased game | Studio page | Game id | Only the pre-register visual is drawn | `lib/features/games/src/presentation/widgets/coming_soon_card.dart` |
| GS-26 | Page intro | `games.page-intro` | 3 `games` | `19391:24241`, `19347:23617` | Implemented, provisional | Title and supporting line | Bookmarks, Top charts | Server or localized title | — | `lib/features/games/src/presentation/widgets/games_page_intro.dart` |
| GS-27 | Navigator | `navigation.bar` | 1 | `19191:20682` | Reuse | Tab bar | Games tab only. Hidden on the four pushed pages. | Existing shell | — | `AppNavigationBar` |
| GS-28 | Points pill | `reward.badge` | 2 | event and coming-soon footers | Reuse | Amount and unit | Studio events, coming soon | Display-ready amount | — | `RewardBadge` |
| GS-29 | Avatar | `PlayerAvatar` | 2 | app-bar avatar | Reuse | Current player | Games bar | Profile entity | — | `player_avatar.dart` |
| GS-30 | Why Ad? surface | AppSheet plus GS-36 | 1 host, 3 body | `19474:27530` | Composition | Explain an advertisement | Discover games, Featured studios | Caller-provided copy | Integration stage | Existing AppSheet |
| GS-31 | Reels player | composition | 3 games | `19347:23848` | Composition | Play a reel | GS-15 opens it in the page stage | Reel media from mock or server | Playback behavior belongs to page stage | GS-34 and GS-35 |
| GS-32 | Game page | existing screen | route already shipped | Play and Get | Reuse | Game details | Rows, cards, hero | Game id | Existing details states | `GameDetailsScreen` |
| GS-33 | Studio Search Result Row | `games.studio-search-result-row` | 3 games | `19218:24909` | Implemented, provisional | Compact logo, name and metadata with no cover, game shelf or footer. | Games | Display-ready data | Caller state | `lib/features/games/src/presentation/widgets/studio_search_result_row.dart` |
| GS-34 | Reel Action Rail | `games.reel-action-rail` | 3 games | `19347:23861` | Implemented, provisional | Composes Like, Comment, Save and Share with count and label slots. Save targets the reel. | Games | Display-ready data | Caller state | `lib/features/games/src/presentation/widgets/reel_action_rail.dart` |
| GS-35 | Reel Game Overlay | `games.reel-game-overlay` | 3 games | `19347:23882` | Implemented, provisional | Composes game identity, caption and independent full-width CTA. | Games | Display-ready data | Caller state | `lib/features/games/src/presentation/widgets/reel_game_overlay.dart` |
| GS-36 | Ad Explanation Content | `games.ad-explanation-content` | 3 Games | `19474:27530` | Implemented, provisional | Group caller-provided explanations with a confirmation action | Why Ad? | Title, rows, action label | Caller callback | `lib/features/games/src/presentation/widgets/ad_explanation_content.dart` |
| GS-37 | Reel Header | `games.reel-header` | 3 Games | `19347:23854` | Implemented, provisional | Overlay header with title, Back and overflow artwork | Reel player | Display title and Back label | Back is active. Overflow artwork has no registered action. | `lib/features/games/src/presentation/widgets/reel_chrome.dart` |

## GS-16 configurations

These are one family. They do not get new `componentId`s.

| Configuration | Where | Rank | Text | Trailing |
|---|---|---|---|---|
| `chart` | Top charts preview and `19347:23610` | Laurel and place | Title, meta | `Play` or `Get` |
| `bookmark` | `19391:24234` | None | Title, studio, meta | Action plus bookmark icon |
| `studioCatalog` | Studio games list | Plain index | Title, meta | Action plus caption (`Installed`, size) |
| `searchResult` | Search Results | None | Title and meta | Chevron and optional AD badge |

`Play`, `Get`, `Open`, and `Install` are labels on the same action slot.

## GS-20 presentations

| Presentation | Where | Games region | Footer |
|---|---|---|---|
| `moreBy` | Game Details, already built | Shelf on the cover | Existing action |
| `iconRow` | Supercell slider card | Icons only | Full-width button |
| `labeledRow` | Tepes Ovidiu | Icon plus name | Full-width button |
| `singleGame` | Miniclip, Chess.com | One game row and a 24px glyph | Full-width button |
| `sponsored` | Featured studios ad | One game row, badge on the cover | No bottom button |

## GS-21 follow slot

| Observed frame | Follow label | Notify icon |
|---|---|---|
| `19469:26442` | Follow, add icon | Notifications |
| `19469:26532` | Following, check icon | Notifications Active |

No frame shows Following with notifications off, or Follow with notifications on. Do not treat the two toggles as proven independent.

## GS-15 appearance from the screenshot

Metadata for `19346:23884` listed no children. The rendered tile shows, from top to bottom: a play mark with `31.2K`, the large title `SIFU`, the caption `Sifu: 12-hit combo without a scratch`, then a game mark and the name `Sifu`. Those are the slots to confirm against a layer tree before build. They are not a license to invent playback.

## Proposed element ids

Families are not renumbered per occurrence. Usage ids:

| `elementId` | Family | `entityKey` |
|---|---|---|
| `games.home.app-bar` | GS-01 | none |
| `games.home.app-bar.bookmarks` | GS-02 | none |
| `games.home.app-bar.search` | GS-02 | none |
| `games.home.hero` | GS-04 | hero module id |
| `games.home.module.{moduleId}` | GS-08 | module id |
| `games.home.game.{gameId}` | GS-10, GS-11, or GS-16 | game id |
| `games.home.ad.{adId}` | GS-14 or GS-20 `sponsored` | advertisement id |
| `games.home.reel.{reelId}` | GS-15 | reel id |
| `games.home.studio.{studioId}` | GS-20 | studio id |
| `games.search.field` | GS-17 | none |
| `games.studio.hero` | GS-21 | studio id |
| `games.studio.follow` | GS-12 inside GS-21 | studio id |
| `games.studio.perk` | GS-23 | studio id |

`slotPath` examples: `badge`, `action`, `bookmark`, `follow`, `notify`, `gamesPreview`.

## Placement

Layer 1 stays in `packages/design_system`. Layer 2 stays in `lib/shared/widgets`. Layer 3 stays in `lib/features/games`. Home already consumes the games public cards. New Games widgets stay behind that same public API when Home does not need them. Search and studio widgets are not promoted to shared: only Games uses them today.
