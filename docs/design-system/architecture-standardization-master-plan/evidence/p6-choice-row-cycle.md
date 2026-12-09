# P6 W2 row 31: Choice Row (D-435)

Owner approval: "بله، ردیف ۳۱". Figma Master `7P9rKyX2Qketzjwwah4peT` was read only (`get_design_context`).

## Master
Choice Row `20604:175`: Default EN `20604:135` (72), Selected EN `20604:156` (75), Default FA `21059:885` (76),
Selected FA `21059:896` (79).
- Row: Surface Container/High, radius 16, padding 16, gap 12; Selected adds a 1.5 Palette/Primary stroke (grows the frame).
- Icon tile 40 (Surface Container/Highest, radius 12), icon 24.
- Title Label-Medium (16 SemiBold, line 20, EN tracking -0.64) + Medium Badge Base tonal, gap 6.
- Subtitle Body-Small (12 Medium, line EN 14 / FA 18), On Surface/Variant; text gap EN 2 / FA 4.
- Trailing Master Radio.

## Decision
| Item | Action |
|---|---|
| L2 `ChoiceRow` | created: KYC (player_profile) + Shop delivery = two features (ADR-DS-02) |
| `IdentityDocumentChoices` documents | → `ChoiceRow` (ids unchanged; badge id `<row>.badge`) |
| Country row (`_IdentityChoice`) | stays local: chevron row, not a Choice Row |
| `ShopDeliveryRecipient` | → `ChoiceRow` adapter; hand-built Verified badge removed (ADR-DS-07) |
| `AccountLimitOption` | reaudit premise wrong: already `AppFilterChip`; no change |

## Measured (ChoiceRow, Dark)
EN 72 / 75 and FA 76 / 79 with a badge, matching Master. Without a badge FA is 74 / 77 (no Master variant).

## Before / After (Dark, DPR 1)
`p6-choice-row-before-after/`: country row, two document choices, two delivery recipients, EN and FA.
- EN: 1.12 % (badge and Master typography), same height.
- FA: +3px per Choice Row (Persian subtitle line 18, text gap 4); 430 → 442 tall.

## Checks
`flutter test test/features/player_profile test/features/shop test/shared test/app/router`: 1004 passed.
Full gates in `build/p6-row31-gates.log`.
