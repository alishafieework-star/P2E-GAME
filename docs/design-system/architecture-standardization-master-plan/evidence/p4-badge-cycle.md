# P4 / FAM-03 Badge cycle (2026-12-07)

Figma Master `7P9rKyX2Qketzjwwah4peT` was read-only (get_metadata, get_design_context, get_variable_defs). No PNG download.

## Step 1-2: reference and T1/T2 diff (Master vs AppBadge)
| Item | Master | Code before | After |
|---|---|---|---|
| EN size w/ icon | 65x18 / 75x20 / 86x22 | 65x18 / 73x20 / 82x22 | 65x18 / 75x20 / 86x22 |
| Icon slot S/M/L | 10 / 12 / 14 | 10 / 10 / 10 | 10 / 12 / 14 |
| FA frame height | 20 / 22 / 24 | 18 / 20 / 22 | 20 / 22 / 24 |
| FA text | Persian Status style, line height EN+2, tracking 0 | EN line height and tracking | EN+2, tracking 0 |
| Dark fills/strokes/text (5 appearances) | Filled white/black, Tonal 171717/white, Outlined 0a0a0a+262626/white, Text white, Disabled 171717/404040 | same | same (verified) |

Paddings 8x4, gap 4, radius 6, 10/12/14 Outfit SemiBold -4% tracking: unchanged and equal.

## Step 3: parallels
AppStatusChip, MissionCardBadge, RewardBadge are modified by the Settings/Mission agent: not touched.
ShopMethodBadge, AccountMenuBadge (locked player_profile), UsernameStatusBadge draw bespoke tinted appearances: migrating them to AppBadge would change appearance (OD-03/D-193): not done, proposal only.

## Step 4-5: changes and tests
- `badge_spec.dart`: icon slot per size; Persian line height +2 and tracking 0.
- `app_badge_test.dart`: Master EN geometry and a new EN/FA height + icon slot test (3 sizes).
- 7 Badge Windows goldens regenerated (pending owner review, D-047).
- `test/features/missions/mission_hub_layout_test.dart`: scroll step 300 -> 200 (test was layout-brittle; the Persian badge is 2px taller).

## Open
- Master FA frame widths (74/81/92) use Persian sample text not available here; widths are not compared.
- Light disabled Large keeps the legacy nested label stroke (+2px); Master Large Disable is 86x22 with no such stroke: owner decision.
- Master has no Light Badge render evidence (render mode unverified).
