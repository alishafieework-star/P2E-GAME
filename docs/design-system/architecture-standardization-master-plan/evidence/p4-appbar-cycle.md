# P4 — App Bar (FAM-14) cycle

Figma access: read-only (`get_metadata`, `get_design_context`). Master `7P9rKyX2Qketzjwwah4peT`, Dark only.

## Master facts
App Bar Container `18422:12447` (Page x Language). Every frame is 402x64.
EN ids equal the legacy ids; FA ids: Home `21035:44`, Mission `:64`, Game `:86`, Store `:100`, Store Sub Page `:121`, Back `:142`, Games `:150`.
Persian text: Number-Large 18 / line 20 for wallet amounts (EN 16), Body-Large line 24 for the avatar initial (EN 20), Label-Small 14/18, tracking 0.
Layout mirrors (Points pill padding swaps, icon order inside pills mirrors): already produced by directional layout.

## Diff vs code
Layout/heights matched. FA wallet amounts used 16 instead of 18, avatar line 20 instead of 24, and EN tracking on Persian text.
Identity pointed at the legacy file key and had no FA variant ids.

## Change (additive for defaults; FA text only)
- `AppBarSpec.textStyle(persian: true)`: wallet amounts 18, avatar line 24, tracking 0.
- `AppBarContent` identity: Dark pages (not the Games/Mission special cases) now report Master file key, set, FA/EN variant id and `Page=X, Language=..`.
- Test `test/app_bars/app_bar_master_test.dart` (EN/FA height 64, identity, amount size and tracking).
- FA app bar goldens (3 sheets) regenerated, verified twice without update (Windows, pending review D-047).

## Not changed / open
- Light App Bar keeps legacy identity (Master Light set not captured).
- Games and Mission bars keep their special legacy identity (`19191:20303`, `23115:58752`); Master has `Games` `19393:88` but the code variant differs (downloadable/games wallet), needs owner confirmation.
- Chrome text cap 1.3 preserved; no motion change.
- Eight local app bars (BL-026) and `bookmarkBadge` slot are migration work for separate PRs.
