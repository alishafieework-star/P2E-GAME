# P6 W2 row 25: Settings rows on `ListRow` (D-429)

Owner approval: "بله، ردیف ۲۵". Figma Master `7P9rKyX2Qketzjwwah4peT` was read only (`get_metadata`,
`get_design_context`, `get_screenshot`).

## Master
- Settings Row `20686:198749`: Trailing = Value / Chevron / Toggle / Radio / Reward, EN and FA.
- List Item Toggle `19866:26`: a different set (40px icon tile, bold title, divider). The three code rows sit in
  grouped Settings cards, so their target is Settings Row Trailing=Toggle, not FIG-042.

## Extend (L2 `lib/shared/widgets/list_row.dart`)
| Added | Why |
|---|---|
| `ListRowTone` standard / destructive / muted | Settings destructive rows and uniform-gray (disabled-looking) rows |
| `ListRowValueLayout` hug / flexible / extended / intrinsic | Settings value columns |
| `artwork` (caller `AppIcon`), `reserveIcon` | Settings source artwork; 24px slot kept when a row has no icon |
| `labelPersian`, explicit line heights 20/15/18 | Master text boxes |
| `togglePending`, empty Value slot | unknown server state renders no guessed value |
| Toggle slot 48×28 + overlaid L1 `AppSwitch` | keeps the Master row height (the switch's 48px touch target no longer grows the row) |
| Toggle with `onPressed` | whole-row toggle; switch excluded from focus; row semantics carry `toggled` |

Tokens: `lib/shared/tokens/list_row_tokens.dart` (roles and numbers only).

## Migrate
| Row | Sites | Change |
|---|---|---|
| `SettingsRow` | 39 | adapter over `ListRow`; `emphasizeIcon/emphasizeText` removed (only on uniform-gray rows, no visible effect) |
| `ProfilePreferenceRow` | 2 + tests | adapter, whole-row toggle kept; test keys `<id>.switch.track` unchanged; height 60 unchanged |
| `AccountToggleRow` | 7 | adapter; new required `elementId` (kebab-case); hand-drawn switch replaced by `AppSwitch` (ADR-DS-07) |

## Before / After (Dark, DPR 1)
`p6-settings-row-before-after/` (all `SettingsRow` variants, EN and FA).
- EN: identical except the Notifications bell, now the base role (Master) instead of white.
- FA: rows with detail are 2px taller (Master meta gap 4).
- `AccountToggleRow`: label changes from bold Emphasis to the Master base label and the switch is the real `AppSwitch`.
  No isolated Before was captured for this row before the change; the After is covered by the Toggle variant in the
  capture above.

## Not in this row
`_MenuRow` / `AccountMenuItem` (row 26), `SettingsVolumeRow`. Light: no synthesized design.

## Checks
`flutter test test/features/player_profile` 599 passed; full gates in `build/p6-row25-gates.log`.
