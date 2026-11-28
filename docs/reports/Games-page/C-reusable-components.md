# C — Reuse and extension

## Reuse, no API change required for the Games visuals

| `componentId` | Path | Games use | Home and other callers |
|---|---|---|---|
| `button.base` | `packages/design_system/lib/src/components/buttons/app_button.dart` | Play, Get, Follow, Join, View All, Clear, pre-register | Unchanged. Disabled stays at rest (D-136). |
| `badge.base` | `packages/design_system/lib/src/components/badges/app_badge.dart` | Bookmark count, AD, news tags, sponsored cover badge | Unchanged. |
| `chip.filter-chip`, `chip.filter-bar` | `packages/design_system/lib/src/components/chips/app_filter_chip.dart` | Chart chips, bookmark chips, dismissible recents | Shop continues to use `shop.filter-chip` (D-164), not this widget. |
| `collection.shelf` | `packages/design_system/lib/src/components/collections/app_shelf.dart` | Every horizontal module | Home shelves keep their item builders. |
| `collection.page-indicator` | `packages/design_system/lib/src/components/collections/app_page_indicator.dart` | Install games | Unchanged. |
| `collection.section` | `lib/shared/widgets/collection_section.dart` | Module frame, including the provisional error row | Home behavior kept: hide when empty. |
| `navigation.bar` | `packages/design_system/lib/src/components/navigation/app_navigation_bar.dart` | Games tab. Omitted on pushed Games pages, matching `hidden="true"` | Shell unchanged. |
| `game.compact-card` | `lib/features/games/src/presentation/widgets/game_compact_card.dart` | Four shelves | Home recommended and competition keep calling it. |
| `game.expand-card` | `lib/features/games/src/presentation/widgets/game_expand_card.dart` | Install games | Home multiplayer keeps calling it. |
| `game.hero-banner` | `lib/features/games/src/presentation/widgets/home_hero_banner.dart` | Games hero artwork | Home parallax rules (D-104, D-129, D-130) stay. |
| `game.info-row` | `lib/shared/widgets/game_info_row.dart` | Hero identity row | Missions can still use it. Games and missions must not import each other. |
| `reward.badge` | `lib/shared/widgets/reward_badge.dart` | Event and coming-soon points | Unchanged. |
| `PlayerAvatar` | `lib/shared/widgets/player_avatar.dart` | Bar avatar | Account and Home keep it. |
| `sheet.app`, `dialog.app` | `packages/design_system/lib/src/components/sheets/` | Recorded only as possible hosts for a future Why Ad? | Not changed. `AppSheet` is provisional and has no Figma node. |

Play, Get, and the compact-card press continue to open the existing game details route with that game’s id. The card does not carry a private copy of the destination.

## Extensions

| Family | Change | Protection for current callers |
|---|---|---|
| `app-bar.container` | Add `AppBarCategory.games`: avatar, wallet, bookmarks, search. Search page uses back plus `field.search` in the same bar height. | `HomeAppBar` keeps profile, help, and add coins. `DownloadableGameAppBar` keeps back, downloads, bookmark, and profile. Games bookmark count is a badge slot on the action, not a Home control. |
| `collection.section-header` | Optional badge next to the title. “Why this ad?” is the existing action label, with the action disabled until a Why Ad? design exists. | `badge == null` matches every current Home, Shop, and Game Details header. |
| `game.studio-card` | Add `iconRow`, `labeledRow`, `singleGame`, and `sponsored`. All of them take a studio id and a list of game ids. | Game Details keeps `moreBy` and its current layout. A Games-only default must not become the Game Details default. |

Shared page motion stays the horizontal slide already used for pushed pages (D-073). Sheets keep the existing sheet transition. This phase does not add a new motion curve.

## Explicit non-changes

- Home section order and the quest section stay on Home.
- Game Details media viewer is not the Reels player.
- The legal reader is not Why Ad?.
- Local `JsonBookmarkStore` is not silently redefined as a server API in this phase.
