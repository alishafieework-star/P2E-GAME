# P6 Game Row cycle (D-401)

Date: 2026-12-07. Figma access was read-only: `get_metadata` and `get_design_context` on Master
`7P9rKyX2Qketzjwwah4peT`. Nodes read: Game Row `21058:43878` (EN `19864:50100`), Game Hero Card `20229:134022`,
Games Expand Card `18457:12229`, Studio Game Row `20229:132406`, Top Chart Row `21058:43911`.

## Finding

The W0 hypothesis (promote `GameActionRow`, migrate `MissionGameRow` / `_AppRow`) was wrong:

- **Game Row FIG-077** is already implemented by the L2 `GameInfoRow`. It is used by the Games hero, Games featured
  rows, the Expand Card, the Player Hub and the Mission quest card.
- **`GameActionRow`** is the Top Chart Row (FIG-081) and the Studio Game Row (FIG-080); see D-399.
- **`_AppRow`** is a Mission Item card (FIG-061), not a row.
- **`MissionGameRow`** is icon + title + chevron with no studio and no action data, so it has no Master twin.
  DIFFERENT, stays.

## Changes in `GameInfoRow`

| Layout | Master | Before | After |
|---|---|---|---|
| featured | Game Row `19864:50100` | icon 54, transparent tonal Play Now, caption 10/13 | icon 48, Surface Container/Low button with Emphasis label (Light-only legacy shadow kept), caption 10/12 (FA 10/14) |
| card | Expand Card `18457:12229` | caption 10/13 | caption 10/12 (FA 10/14) |
| quest | Mission Item | — | unchanged |

Identity for featured and card now points to the Master file and sets.

Captures (Dark, DPR 1, EN and FA): `p6-game-row-before-after/p6-game-row-{before,after}-{en,fa}.png`.
On the plain Surface/Base capture background the `card` button fill (Surface Container/Low #0a0a0a) is invisible.
In the product it sits on the Expand Card surface (#171717).
