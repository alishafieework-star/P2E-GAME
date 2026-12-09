# P6 W2 row 26: account Menu Item on `ListRow` (D-430)

Owner approval: "بله، ردیف ۲۶". Figma Master `7P9rKyX2Qketzjwwah4peT` was read only (`get_metadata`,
`get_design_context`).

## Master
Menu Item `21058:74580`: Language=EN `19859:43453`, Language=FA `21058:74564`, 374×56.
- Padding 18 / 16, gap 14, icon 24 (same geometry as Settings Row `20686:198749`).
- Label: English/Variant/Body-Large (16 Medium, line 20, tracking −4 %); Persian/Variant/Body-Large (line 24);
  On Surface/Emphasis.
- Optional badge: Large Badge Base `18437:2275`, Palette/Primary on Palette/Primary Container, padding 8 / 4,
  radius 6; EN Status-Large line 14, FA line 16.

## Extend (L2 `ListRow`)
| Added | Detail |
|---|---|
| `ListRowTrailing.badge` | Menu Item set identity (`21058:74580`, EN/FA variant ids, `showBadge`) |
| Label | On Surface/Emphasis, EN tracking −0.64, FA line 24 (`ListRowTokens.menuLabel*`) |
| Badge | L1 `AppBadge(size: large, appearance: tonal, tone: primary)`, max half the row width |
| Disabled | a Menu Item without an action stays a disabled button (semantics and focus) |

## Migrate
| Item | Change |
|---|---|
| `AccountMenuItem` (Dark v2, 10 kinds) | adapter over `ListRow`; `trailing: Widget?` → `badge: String?`; Sign out = destructive tone |
| `AccountMenuBadge` | zero usage → deleted; its tests now assert the `AccountMenuItem` badge |
| `_MenuRow` (legacy Light menu) | not migrated: D-231 keeps the legacy Light screen until its v2 Light source exists |

## Before / After (Dark, DPR 1)
`p6-menu-item-before-after/` (profile, three badge rows, Sign out; EN and FA).
- Labels, icons and Sign out: identical.
- Badges: EN 0.49 % and FA 0.96 % pixel difference, all inside the badge rows. FA badges are 2px taller
  (Master Persian line 16 instead of 14).

## Checks
`flutter test test/features/player_profile test/app/router test/shared` 871 passed; full gates in
`build/p6-row26-gates.log`.
