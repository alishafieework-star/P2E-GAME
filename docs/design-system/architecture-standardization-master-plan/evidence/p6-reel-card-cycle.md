# P6 Reel Card cycle (D-400)

Date: 2026-12-07. Figma access was read-only: `get_metadata` and `get_design_context` on Master
`7P9rKyX2Qketzjwwah4peT`, Reel Card `21032:122459` (EN `19864:45888`, FA `21032:122445`).

## Before

| Class | Feature | Difference from Master |
|---|---|---|
| `ReelTile` | games | Extra title line (`GameDetailsText.titleLarge`), radius 20, white SemiBold game name, view pill 55% / 3px vertical, card grows with text |
| `HomeReelTile` | home | Matches Master (Home v2 tokens equal FIG-055); no `ElementIdentity` |

## After

One L2 `ReelCard` with Master geometry and text (tokens in `lib/shared/tokens/reel_card_tokens.dart`).
Games and home both render it, and both old classes are deleted.

Evidence (Dark, DPR 1, EN and FA): `p6-reel-card-before-after/p6-reel-card-{before,after}-{en,fa}.png`.
The Before images show games on the left and home on the right. In After both slots are `ReelCard`.

## Unchanged

- Press motion: `PressAction` with the default scale on both sides.
- Navigation: games still opens through `gamesAction`, home still uses `pushOnce` to `homeReel`.
- Server data: the `reel.title` field is still delivered, it is just no longer shown.

## Follow-ups

- P7: the reel tokens left in `games_components.g.dart` (`reelView*`, `reelCaption*`, `reelGame*`, `reelTile*`) and
  `home_tokens.g.dart` (`v2Reel*` except the shelf sizes) can be removed once nothing references them.
