# P6 W1 player_profile: Stat Tile (D-412)

Date: 2026-12-08. Figma access was read-only. On Master `7P9rKyX2Qketzjwwah4peT`:

- `get_metadata` on the page "EN - Dark Version - v0.2" (`20433:178352`) and on `20433:222671`;
- `get_design_context` on `20433:222668` and on the Level glyph `I20433:222671;19866:53969`;
- `get_variable_defs` on `20433:222668`.

## What Master shows

| Master layer | Kind | Content |
|---|---|---|
| Account Menu "Stats" `20433:222668` | Three Stat Tile `21058:74563` instances, gap 10 | 118×90; py 10, gap 4. Plate 28 holds a 14 Fill glyph. Value 16/20 SemiBold, label 12/14 Regular On Surface/Variant. |
| Points / Coins / Level | Instance overrides | Container/Pink + On Container/Pink; Container/Emerald + On Container/Emerald; Container/Purple + On Container/Purple. |
| Invite Friends "Stats" `20694:202367` | Frame | Plain text, plus a Price Tag / Points instance. |
| Profile Page "Stats Card" `20433:222886` | Frames (116×42) | Not Stat Tile. |

## Code before

| Widget | Use | Difference from Master |
|---|---|---|
| Local `AccountMenuStat` | Dark Account Menu v2 | Same geometry and paint. Own class, older-file node ids, FA lines 20/14 (Master FA 24/18). |
| Local `_Stat` (`account_menu_screen.dart`) | Light legacy menu (D-231) | HTML-prototype tile. There is no Light source. |
| `ProfileInviteStats`, `PlayerHubStatArtwork`, installed-game `_Stat` | Invite, Player Hub | Master frames, not Stat Tile. |

## Changes

1. `StatTile` gains `StatTileTone` and an `AppIcon` artwork slot.
   `StatTileTokens.groupGap` is 10.
2. The Dark Account Menu uses three `StatTile`s. `AccountMenuStat` is
   deleted.
3. The Light `_Stat` and the frame-based stats stay Local.

## Visible effect (severity low)

- EN: pixel-identical Before/After.
- FA: each tile is 8px taller (Master FA line heights), and the page below
  moves down 8px.

## Evidence

`p6-stat-tile-before-after/` holds the Account Menu in EN and FA (Dark,
DPR 1). Test: `test/features/player_profile/p6_stat_tile_capture_test.dart`.
