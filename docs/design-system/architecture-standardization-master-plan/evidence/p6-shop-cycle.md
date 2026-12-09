# P6 — shop feature cycle: read-only classification, no code change

Figma access: none needed (read-only analysis of code and registers). 54 call-site rows (`migration-dedup.json`, feature `shop`).
Locks: 7 shop files are modified (uncommitted) by another agent: `shop_buy_coins_screen`, `shop_prizes_screen`, `shop_bill_verification`,
`shop_identity`, `shop_prize_detail_content`, `shop_receipt_machine`, `shop_redeem_sheet`. They were not touched.

## Classification
| Group | Rows | Verdict |
|---|---|---|
| ShopMoneyIcon (IMP-059) | 22 | Sanctioned: coloured currency plate + source artwork, not an AppIcon duplicate (D-163/D-164). 4 rows sit in locked files. No migration. |
| ShopGradientButton (IMP-002) | 5 | Wireframe gradients (D-164). Moving to `AppButton` changes appearance: OD-03 Before/After PR only. |
| ShopFilterChip (IMP-041) | 5 | D-164: explicitly not a restyle of `chip.filter-chip`. Sanctioned. |
| Dividers: ShopPackDivider, _CoinDivider, _SummaryDivider (IMP-109/111/112) | 4 | Notched/dashed ornaments, not the Master 1px line. Kept (see p4-divider-cycle). |
| ShopHairline (IMP-108) | 1 | Equals `AppDivider`, but the class lives in locked `shop_identity.dart` and its only listed call site is in locked `shop_redeem_sheet.dart`. Blocked. |
| _ShopAppBar (IMP-081) | 1 | Already composes canonical `AppBarContent`; nothing to migrate. |
| ProfileBackBar (IMP-082) | 2 | Already the shared L2 back bar; nothing to migrate. |
| _DataProgress (IMP-066) | 1 | Gradient track with overlaid label; differs from `AppProgressBar` (appearance). OD-03. |
| Cards/receipt: ShopPhysicalPrizeCard, ShopPhysicalReceipt, ShopReceiptPaper, ShopPointsInventory, ShopDeliveryRecipient (IMP-209/213/218/219/237) | 9 | Feature-owned composites (D-163); promotion needs a second consumer. 4 rows in locked files. |
| ShopPrizeMediaSlider, ShopPhysicalMedia, ShopInventoryTabs, ShopSelectionMark, ShopMethodBadge, ShopDiscountField, SettingsChoiceMark | 8 | Feature-specific media/selection widgets; Master equivalents (Tabs, Radio) would change appearance (OD-03) or are locked. |

## Result
No appearance-neutral migration exists in shop today. Nothing was edited; gates unchanged.

## Open (needs owner)
- OD-03 Before/After PR for shop: ShopGradientButton -> AppButton, _DataProgress -> AppProgressBar, ShopInventoryTabs -> AppTabs.
- ShopHairline -> AppDivider once `shop_identity.dart` is released by the other agent.
