# P6 W1 Shop cycle (D-405)

Date: 2026-12-07. Figma access was read-only: `get_design_context` on Master
`7P9rKyX2Qketzjwwah4peT` for Payment Method `19862:43237`, Tabs `19875:200` and
Shop Card MCI `20122:224`.

Scope: rows 11–14 of `p6-reaudit.md`.

| Row | Before | After | Status |
|---|---|---|---|
| 11 | `_DataProgress` (shop pack card) | No change. Master draws a local 32px strip in Shop Card MCI, not a Progress Bar instance | Moved to W2, with the Shop Card |
| 12 | `ShopInventoryTabs`: two `ShopFilterChip`s with a check icon | `AppSegmentedTabs(style: master)` | Done |
| 13 | `ShopMethodBadge` | `AppBadge(size: large, appearance: tonal)`, popular → cyan, mci → emerald | Done; Primary-Container colour waits for W3 |
| 14 | `ShopSelectionMark` | New L1 `AppRadioMark` (Master Radio Icon) | Done for Shop; `SettingsChoiceMark` stays for the player_profile PR |

## Changes

1. **`AppRadioMark` (L1, `fields/app_radio.dart`).** The Master Radio Icon on its own: 24 mark,
   radius 10, 2px Outline/Base border, and a white square 5 inside when selected. It has no row and
   no semantics, because the parent owns selection. `AppRadio` master rows now draw the same mark.
   Tests: `packages/design_system/test/fields/app_radio_mark_test.dart`. Gallery: the Radio tab
   shows it selected and unselected.
2. **Payment rows.** The 24 slot now holds `AppRadioMark`. The fade uses the existing Shop
   transition duration, and reduced motion still jumps. `ShopSelectionMark` is deleted.
3. **Method badge.** `ShopMethodBadge` is deleted. `ShopMethodBadgeTone` maps to `BadgeTone`. The
   colours equal the old Shop paints; the badge is now the Master Large size (22 high, 8/4 padding).
4. **Inventory tabs.** Master Tabs: Surface Container/Base row, radius 14, padding 4; selected item
   Highest. The row is 44 high, 8 more than the chips, so the inventory list starts 8 lower
   (`shop_physical_screens_test.dart` updated).

Evidence: `p6-shop-w1-before-after/p6-shop-w1-{before,after}-{en,fa}.png`. Each image shows three
payment rows (selected Popular, MCI, none) and the two tab states.

Severity: medium. The change is visible on every payment row and on the inventory page.

## Left for later

- P7: `ShopFilterChipPresentation.inventory` and `ShopMetrics.sourceRadio*` are now unused.
- W3: the Popular badge needs Palette/Primary-Container, which the skin does not have yet.

## Unchanged

Navigation, motion durations, server data and l10n.
