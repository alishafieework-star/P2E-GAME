# P4 / FAM-07 Chip cycle (2026-12-07)

Figma Master `7P9rKyX2Qketzjwwah4peT` read-only (get_metadata, get_design_context, get_variable_defs). No download.

## Master Chip (FIG-025, set 19862:42707, 4 variants: State Selected|Default x Language EN|FA)
- 36px high pill, radius 18, gap 6, padding start 12 / end 14 (FA mirrors), optional 20px icon, label + optional `· count`, 2px inset around the label group.
- Default: Surface Container/High (#262626) fill, On Surface/Base (#a1a1a1) label, icon Sky/300 (#74d4ff).
- Selected: Sky/900 (#024a71) fill, Sky/100 (#dff2fe) label, icon Sky/200 (#b8e6fe).
- Label Outfit Medium 14, line 18, tracking -4% (FA: KalamehFaNum, tracking 0). No border, no size axis, no disabled or dismiss.
- Description: filter/category chip only (not tabs or settings); selected = tinted fill.

## AppFilterChip before (legacy)
Selected = white fill / black label, unselected = Surface Container/Base + 1px Outline/Variant border, 14/16px icon, 7px vertical padding, 100px radius, count as `(12)`, SemiBold when selected, sizes small/medium, dismiss, three presentations (standard, gamesChart, gamesRecent).

## Change (Expand, additive)
- New `AppFilterChipPresentation.master` + `tokens/chip_master.dart` (hand-written: Sky primitives have no skin role). Everything above is implemented; asserts forbid small, dismiss and disabled for master.
- Identity for master points at the Master node per state and language (EN 19858:37010 / 19862:42702, FA 21056:1608 / 21056:1620), final.
- No default or existing presentation changed, so no golden or call site changed.
- Tests `app_filter_chip_master_test.dart` (4): height 36, radius 18, fills, label color, icon 20px at the 12px start inset (EN and FA), `· count`, identity.

## Parallels (not migrated)
ShopFilterChip (D-164/OD-03, Shop appearance), games `_ChartChipSlot`, auth `_IdeaPill`. Moving them to `master` changes their look: separate Before/After PR after OD-03.

## Open
- Light values of the Sky fills are not captured; the same Sky primitives are used in Light.
- Master widths (135/145) use the sample strings "None · Count"; widths are not compared (count is an int here).
- Selected chip text weight is Medium in Master (legacy selected is SemiBold).
