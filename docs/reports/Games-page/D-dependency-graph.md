# D — Dependency graph

Arrows point from the parent to the part it composes. Data arrows are in output F.

## Games tab

```text
Games page
  ├─ app-bar.container (games)
  │    ├─ PlayerAvatar
  │    ├─ wallet (existing balance presentation)
  │    ├─ app-bar.action bookmarks → Bookmarks page
  │    └─ app-bar.action search → Search page
  ├─ game.hero-banner
  │    └─ game.info-row → Game Details
  ├─ collection.section modules (order from the server)
  │    ├─ collection.section-header
  │    │    ├─ badge.base (ads only)
  │    │    └─ button.base View All
  │    ├─ collection.shelf
  │    │    ├─ game.compact-card → Game Details
  │    │    ├─ game.expand-card → Game Details
  │    │    ├─ games.sponsored-game-card → server destination
  │    │    ├─ games.reel-tile → unresolved player
  │    │    └─ game.studio-card → Studio page
  │    ├─ collection.page-indicator (install module only)
  │    └─ chart block
  │         ├─ chip.filter-bar
  │         └─ games.game-action-row → Game Details
  └─ navigation.bar
```

Reels View All does not point at a route.

## Pushed pages

```text
Bookmarks
  ├─ app-bar.container (back)
  ├─ games.page-intro
  ├─ chip.filter-bar
  └─ games.game-action-row
       ├─ button.base
       └─ bookmark action (same game id)

Search (discover frame only)
  ├─ app-bar.container
  │    ├─ back
  │    └─ field.search
  ├─ collection.section-header Clear
  ├─ chip.filter-chip (dismiss)
  ├─ sponsored module (same as the Games tab)
  ├─ games.search-suggestion-row
  └─ games.search-category-tile

Top charts
  ├─ app-bar back
  ├─ games.page-intro
  ├─ chip.filter-bar
  └─ games.game-action-row (chart)

Studio
  ├─ app-bar back
  ├─ games.studio-hero
  │    ├─ button.base follow
  │    └─ notify icon action
  ├─ games.studio-event-card
  │    └─ reward.badge
  ├─ games.follower-perk
  │    └─ follow action (same studio id as the hero)
  ├─ games.game-action-row (studioCatalog) → Game Details
  ├─ games.studio-news-row
  │    └─ badge.base
  ├─ games.coming-soon-card
  │    └─ reward.badge
  ├─ compact shelf
  └─ game.studio-card slider → another Studio page
```

## Layer rule

A Games widget may compose Design System widgets. It may not import Shop, Missions, or Account. Shared widgets it may use are the ones that already exist for this reason: `GameInfoRow`, `RewardBadge`, `PlayerAvatar`, `CollectionSection`, `CoverImage`.

`games.follower-perk` and `games.studio-hero` both call the studio follow command. They do not own separate boolean fields.

`games.game-action-row` on Bookmarks and any future bookmark icon on Game Details call the same game bookmark command.

## Navigation already in the app

Game Details is a nested route so the navigator of the tab that opened it stays available. Bookmarks, Search, Top charts, and Studio are pushed pages. Their Figma frames hide the navigator. The transition is the shared page slide.

## Performance boundaries for a later build

| Surface | Who loads media | Who releases it | Rebuild limit |
|---|---|---|---|
| Shelves | The section, when the module enters the cache window | Dispose the shelf controller with the section | An item rebuild does not rebuild sibling modules |
| Hero | Existing hero path. Parallax is a transform (D-129, D-130) | With the page | Scroll must not rebuild the artwork every frame |
| Sponsored cards | Poster only, from the ad payload | With the shelf | The card does not fetch its own campaign |
| Reel tiles | Poster and the view count only, until a player exists | With the shelf | Do not start a video decoder for a tile |
| Studio hero wallpaper | One image for that studio id | On leaving the studio route | Follow changes update the button, not the cover |
