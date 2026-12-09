# P6 W2 row 35: Page Header remainder (D-440)

Owner approval: "بله، ردیف ۳۵". Figma Master `7P9rKyX2Qketzjwwah4peT` was read only (`get_metadata`).

## Master
Page Header `21056:26` (FIG-038): EN `19866:51565`, FA `21056:2`. Same contract as D-410.

## Decision
| Item | Action |
|---|---|
| Legal reader, Shop delivery, Shop verify-first | `ProfilePageHeading` → L1 `AppPageHeader` (ids unchanged) |
| `ProfilePageHeading` widget | deleted (zero uses); `ProfilePageHeadingKind` enum stays (Settings classifier) |
| `MissionHeading` | already an `AppPageHeader` adapter: no change |
| `AuthIntro` | open: Master Login with Phone has no hero (D-406); needs an owner decision on the Auth Entry layout |

Note: `MissionHeading` and L1 `AppPageHeader` still write the 24 inline padding as a literal; that belongs to the
W3 token pass, not this row.

## Before / After (Dark, DPR 1)
`p6-page-header-shop-legal-before-after/`: the three headings with their ARB copy, EN and FA.
- EN: identical (0.00 %).
- FA: 266 → 282 tall (two subtitles at the Master FA line 24).

## Checks
Shop, Legal, router and shared tests: 410 passed. Full gates in `build/p6-row35-gates.log`.
