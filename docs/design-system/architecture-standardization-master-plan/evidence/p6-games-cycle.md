# P6 — games feature cycle (D-392 applied)

Figma access: none in this step (the Master brand progress gradient was read earlier in P4/FAM-04). 48 call-site rows; files were uncommitted but the owner confirmed no other agent works on them.
The audit rows are coarse class-name matches; each class was read before deciding.

## Migrated (Before/After in `evidence/p6-games-before-after/p6-games-progress-before-after.png`)
- `_ProgressTrack` (`game_play_progress_section.dart`) -> `AppProgressBar(brand, sm)`. Before: 6px track, pastel gradient #00A6F4 -> #A78BFA -> #F472B6.
  After: Master Gradient/Brand #00A6F4 -> #8A38F5 -> #FF2056, same 6px height, same width. Class deleted. Games tests 111 pass.

## Reclassified after reading the code (proposed WRAPPER or SANCTIONED, no migration)
| Row(s) | Finding |
|---|---|
| `GamesBackBar`, `_GamesBar`, `_GameDetailsBar` (5) | already compose canonical `AppBarContent` with `BackAppBar`/`GamesAppBar`/`DownloadableGameAppBar`: WRAPPER |
| `GamesItemAction` (10) | whole-item tap wrapper (`PressAction` around cards/rows), not a button: WRAPPER |
| `GamesSearchIcon` (3) | an `AppIcon` artwork subclass (search glyph asset): artwork, SANCTIONED |
| `_QuietIcon` (4) | honestly-unavailable bare icon (D-121), no control: SANCTIONED |
| `_CircleIconButton` (3) | in-game stage HUD overlay button with per-game colours and circle shape (Master Icon Button is a rounded square): SANCTIONED (stage) |
| `_RankingRows`, `_RaisedRank` (4) | add game-specific current-player highlight (halo, shadows, lift) and gold/bronze ranks that Master `LeaderboardRow` does not have; they wrap `LeaderboardRankRow`: WRAPPER. Migrating would drop the highlight. |
| `_AboutFact` (5), `_Divider` (2, vertical stat divider), `_ChartChipSlot` (reveal animation) | local text row / vertical line / animation slot, no Master component: SANCTIONED |

## Still open (need a Master twin check or a real migration)
`RewardBadge` x4 (cards, -> `PriceTag`, tied to the Game cards L2 promotion FAM-22), `GamesPageIntro` x3 (-> `AppPageHeader`), `GameActionRow`, `StudioStat`, `ReelTile`.

## W1 first PR (2026-12-07, D-399)

Figma access was read-only (`get_screenshot`, `get_metadata`, `get_design_context` on Master `7P9rKyX2Qketzjwwah4peT`).

| Row | Master | Result |
|---|---|---|
| `GamesPageIntro` x3 | Page Header FIG-038 `21056:26` | Migrated to `AppPageHeader`; class deleted (usage zero) |
| `GameActionRow` chart | Top Chart Row FIG-081 `21058:43911` | Already matched (laurel rank, 52 icon, 16/14 text, gray Play 28) |
| `GameActionRow` studioCatalog | Studio Game Row FIG-080 `20229:132406` | Aligned: action 30, meta 12/14 Variant, caption 10/12 Variant |
| `GamesRatingMetadata` star | FIG-080 / FIG-081 star | Source yellow at 14 (chart) or 12 (studio); was grey at 16 |
| `StudioStat` | none (no Studio Hero; Stat Tile needs an icon) | Not migrated; R-138 |
| `ReelTile` + `HomeReelTile` | Reel Card FIG-055 | Next PR (one L2 card for games + home) |
| Game Row FIG-077 | `19864:50100` | Next, with `MissionGameRow` / `_AppRow` |

Captures (Dark, DPR 1): `p6-games-before-after/p6-w1-games-{before,after}-{en,fa}.png`.
The Before capture passes the meta as a plain string. The After capture uses the product `GamesRatingMetadata` path, so the star appears only in After.

Pre-existing issues seen in the FA capture, out of scope and not changed:
- The FA laurel rank renders grey.
- A sample `MB ۵۷۳` string shows bidi order. Product size labels go through `formatCount`; this is not checked here.
