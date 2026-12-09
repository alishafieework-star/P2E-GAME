# P6 W2 row 28: Achievement Row (D-432)

Owner approval: "بله، ردیف ۲۸". Figma Master `7P9rKyX2Qketzjwwah4peT` was read only (`get_metadata`,
`get_design_context`).

## Master
Achievement Row `20213:90`: Unlocked EN `20213:48` (370×72), Locked EN `20213:73` (68),
Unlocked FA `21058:74581` (74), Locked FA `21058:74598` (68).
- Row: Surface Container/Base, radius 16, padding 12, gap 12.
- Icon tile 44, Surface Container/High, radius 12, glyph 22 Fill.
- Title: Label-Medium 16 SemiBold, line 20; Locked uses On Surface/Variant.
- Unlocked meta: Large Badge in Status/Success (#00C951 on 10 %), date · time Body-Small.
- Locked meta: Progress Bar (Gradient/Brand) + value.
- Reward: Price Tag / Points, Small, Pill; 60 % opacity when Locked.

## Decision
| Item | Action |
|---|---|
| `ProfileAchievementRow` | ALIGN-LOCAL: status → `AppBadge(large, tonal, success)`; reward → `PriceTag(points, small, pill)` |
| `ProfileAchievementReward` | rebuilt Price Tag, deleted |
| Locked track | stays `ProfileProgressTrack` (D-244 entrance motion; W1 progress-track family) |
| `PlayerHubAchievement` | no Master twin (carousel tile with art and rarity) → R-144 |
| L2 promotion | not done: one consumer only (ADR-DS-02) |
| Title | still wraps (no truncation of server copy at 2.0×, D-044) |

## Before / After
`p6-achievement-row-before-after/` holds the Achievements screen at 402 and 320 wide, 1.0× and 2.0×, EN and FA,
plus the Expand case (Dark, DPR 1).
- EN: 0.25–0.78 % pixel difference (badge and reward glyph rendering).
- FA: badges use the Master Persian line 16, so Unlocked rows are 74 (Master 74) instead of 72, and each later row
  shifts 2px. The reward uses the Master Persian size 14. The shift makes the whole-screen diff 4.8–12.3 %.

## Checks
`flutter test test/features/player_profile test/app/router test/shared` 871 passed; full gates in
`build/p6-row28-gates.log`.
