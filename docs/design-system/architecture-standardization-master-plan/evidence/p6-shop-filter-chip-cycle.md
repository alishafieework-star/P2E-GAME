# P6 W2 row 20: Shop filter chip (D-424)

Date: 2026-12-08. Figma access was read-only (`get_metadata`,
`get_design_context`). Master set: Chip `19862:42707`. Variants read:
Selected EN `19858:37010`; set metadata lists Default EN `19862:42702`,
Selected FA `21056:1608`, Default FA `21056:1620`.

## Master Chip

- Height 36, radius 18, inset 12 start / 14 end, gap 6.
- Optional 20px Fill icon (Sky/200 selected, Sky/300 default).
- Label English/Variant/Label-Small (Outfit Medium 14/18, -0.56), 2px inset.
- Optional Count after a `·` divider.
- Selected = Sky/900 fill; Default = Surface Container/High. No border.
- No dismiss, small or disabled variant.

## Migration

The L1 `AppFilterChip(presentation: master)` already renders this set (D-395,
Mission Games tabs). No L1 change.

| Before (`ShopFilterChip`, D-164) | After |
|---|---|
| 36 high, radius 12, 2px Outline/Variant border when unselected | Master Chip: radius 18, no border |
| Selected fill Surface Container/Highest | Selected fill Sky/900, Sky/100 label |
| Selected check mark tinted with the Plus hero start | Registry `check` in the 20px slot, Sky/200 |
| Tender disc 16 | Tender disc 20 (Local `AppIcon`), glyph kept at 12/16 |
| `Cash (IRR)` with a muted detail | `Cash (IRR)` as one label (Count slot is numeric) |
| Wrap rows 36 + 8 apart | 48px L1 touch target: rows 12px further apart |

Visual change: **medium** (chip shape, fill and color; the sheet is taller).

## Not migrated

The History applied-filter chips (`shop.history.kind`, `shop.history.time`)
are dismissible. Master Chip has no dismiss variant, so they keep
`ShopFilterChip`. Request: R-141. `ShopFilterChip` is deleted once that usage
is zero.

## Evidence

`p6-shop-filter-chip-before-after/` (EN/FA, Dark, DPR 1), from
`test/features/shop/p6_shop_filter_chip_capture_test.dart`: the applied-filter
row (unchanged) and the filter sheet with Coin Packs and Cash selected.
