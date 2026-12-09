# P6 W2 row 30: Linked Account Row (D-434)

Owner approval: "بله، ردیف ۳۰". Figma Master `7P9rKyX2Qketzjwwah4peT` was read only (`get_design_context`).

## Master
Linked Account Row `20213:135`: Connected EN `20213:91`, Not Connected EN `20213:117`, Connected FA `21058:74747`,
Not Connected FA `21058:74758`.
- Row: Surface Container/Base, radius 16, padding 12, gap 12; icon tile 44 (Surface Container/High, radius 12).
- Top: title Label-Medium + Large Badge Base in Status/Success (Connected only).
- Subtitle: masked account, Body-Medium, On Surface/Variant.
- Connected: local "Disconnect Button" frame (36, radius 10, Surface Container/Low, 1.5 Outline/Variant, Rose/500).
- Not Connected: Small Button Filled "Connect".

## Decision
| Item | Action |
|---|---|
| `SettingsLinkedCard` | ALIGN-LOCAL: badge → `AppBadge(large, tonal, success)`; Disconnect stays (Master local frame, matches) |
| Not Connected row | not built: the page lists only connected services; Add opens the picker |
| `LinkedServiceChoice` | the picker, not this set: Settings Row Trailing=Radio → `ListRow` adapter |
| L2 `LinkedAccountRow` | not created: one consumer (ADR-DS-02) |

## Before / After (Dark, DPR 1)
`p6-linked-account-before-after/`: two connected cards and two picker rows, EN and FA.
- EN: 0.39 % (badge), picker identical.
- FA: +2px per card (Persian badge line 16) and +2px per picker row (Master FA meta gap 4); 330 → 338 tall.

## Checks
`settings_phase03_routes_test.dart` 100 passed in isolation (the shared run hit the known "did not complete" flake);
full gates in `build/p6-row30-gates.log`.
