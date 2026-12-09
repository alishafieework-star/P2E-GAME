# P6 — missions feature cycle: read-only classification, no code change

Figma access: none needed (code and registers only). 50 call-site rows (`migration-dedup.json`, feature `missions`).

## Locks
`git status` shows 38 modified, uncommitted files under `lib/features/missions` (another agent, Mission fidelity work D-221/D-193…).
**48 of the 50 rows sit in those files**, including all MissionHeading (10), MissionRewardRow (4), MissionReceipt (4), MissionCardBadge (3),
RewardBadge (4), MissionProgressLine (3), MissionQuestSteps, MissionTaskCard, MissionReadyQuestCard, MissionGameRow, `_AppRow`, `_ReceiptValue`, `_Dots`. Not touched.

## The two rows in clean files
| Row | Verdict |
|---|---|
| IMP-155 `MissionPanel` @ `mission_task_card.dart:64` | Feature-owned card body composed with feature tokens; Mission appearance belongs to D-193/D-221 and OD-03. Not a duplicate of a Master component. No migration. |
| IMP-162 `_LiveQuestCountdown` @ `quest_home_section.dart:178` | Already composes the shared `Countdown` and only adds the ticking logic (Riverpod). Nothing to migrate; `countdown.dart` itself is locked. |

## Result
No migration possible today; no file edited; gates unchanged.

## Open
- Re-run this classification once the other agent commits or releases the 38 missions files (lock list: `locked-files.md` plus `git status`).
- Master `MissionCard`/`MissionItem` alignment stays an OD-03 Before/After PR (see `p5-mission-card-cycle.md`).

## Update 2026-12-07 (locks lifted, D-392 applied)
- **Migrated:** `MissionHeading` now composes the Master `AppPageHeader` (`21056:26`); the optional action sits after the header with a 24 end inset; an empty title renders only the action.
  One class change covers all 10 call sites. Before/After: `evidence/p6-missions-before-after/p6-missions-heading-before-after-{en,fa}.png`
  (rows: Before, After, Before+action, After+action). Visible change: title 24/30 On Surface/Emphasis and subtitle 16 Medium; inline inset 8 -> 24, block padding 8/24 -> 16/16.
  Mission tests 166 pass (no expectation changes needed). Test `test/features/missions/p6_heading_capture_test.dart` keeps the Before replica.
- **Still open:** `MissionRewardRow`/`_RewardPill`/`RewardBadge` (-> `PriceTag`), `MissionProgressLine` (-> `AppProgressBar`), `MissionReceipt`/`_ReceiptValue`, `MissionGameRow`/`_AppRow` (-> `GameListRow`),
  `MissionCardBadge`, `MissionSourceTag`, `MissionGamesTabs`, `MissionQuestSteps`, task/ready cards, countdown `_Dots`.

## Update 2026-12-07 (second pass, D-395)
Figma Master read-only: `get_metadata` on Price Tag `20078:366`, `get_design_context`/`get_screenshot` on Token Small Pill `19859:37704` (plate Container/Cyan `#c0f0ff`, pad 4/6/4/4, radius 12, text 12/14).

| Widget | Verdict | Result |
|---|---|---|
| `MissionRewardRow` / `_RewardPill` | DUPLICATE of Price Tag | Migrated: `PriceTag` Small Pill, types Token and Points. `PriceTag` gained `PriceTagType.token` and a `Flexible` amount. |
| `MissionProgressLine` | DUPLICATE of Progress Bar | Migrated: `AppProgressBar` Small (6px) Brand. `platform` gradient dropped. |
| `MissionGamesTabs` | DUPLICATE of Chip | Migrated: two `AppFilterChip.master`. Chip now hugs in a `Wrap`. |
| `MissionGameRow`, apps `_AppRow` | DIFFERENT | No Master twin; `GameListRow` requires studio and an action state. |
| `_ReceiptValue`, `_ReceiptRule`, countdown `_Dots`/`_FlipDigit` | SANCTIONED | No Master Receipt or Timer component in L1/L2. |
| `MissionSourceTag`, `MissionCardBadge` | Open | `AppBadge` has no Cyan/Info tone; needs the Master Badge tone axis read. |
| `MissionQuestSteps` | Open | Master Step list not read yet. |
| `RewardBadge` in `quest_card.dart`, `quest_progress.dart` | Open | One cross-feature PR with games and onboarding rows (shared L2 widget, Home also renders QuestCard). |

Before/After (Dark, DPR 1, EN and FA):
- `p6-missions-before-after/p6-missions-reward-progress-before-after-{en,fa}.png`: pills almost identical (Master icons); progress gradient becomes Master Brand; the yellow platform gradient goes.
- `p6-missions-before-after/p6-missions-tabs-before-after-{en,fa}.png`: selected tab becomes the Master Sky fill; unselected loses its outline and takes the Master container fill; height stays 36 visible.

Tests: missions 170 pass; `mission_category_geometry_test.dart` now asserts the `AppProgressBar` width and value instead of the old Stack/FractionallySizedBox. Capture tests `p6_reward_progress_capture_test.dart`, `p6_tabs_capture_test.dart` keep the Before replicas.

## Update 2026-12-07 (close-out, D-397)
Master read-only: Badge System `16433:9139` (metadata), Mission Card `19893:54289` (metadata), Badge instance `20119:741` and Timer `20119:704` (design context).

| Widget | Verdict | Result |
|---|---|---|
| `Countdown` / `_Dots` / `_FlipDigit` | Master Timer implementation (correction of D-395) | Divider dot gap 5 -> 4 (Master). Everything else already equal. Layout shift: the two dots sit 1px closer; nothing else moves. L2 promotion stays FAM-21. |
| `MissionSourceTag` | DIFFERENT | Master Badge has no Cyan tone; colour only by instance override. |
| `MissionCardBadge` | DIFFERENT | No Info/timer badge in Master; same reason. |
| `MissionQuestSteps` | DIFFERENT | Master Step Wizard is the horizontal address stepper. |

Open for the owner: a `BadgeTone` axis on `AppBadge` (Master instance overrides such as Container/Emerald "Ready") needs the Master `Container/*` and `On Container/*` roles in the skin first (P2 token work).
Missions group C is otherwise closed: every remaining row is migrated, a WRAPPER/SANCTIONED/DIFFERENT row, or the FAM-21 L2 promotion.

## Update 2026-12-07 (BadgeTone, D-398)
Master read-only: `get_variable_defs` on Mission Card `19893:54289` (Container/On Container pairs for Emerald, Cyan, Pink).

- `AppBadge` + `BadgeTone` (L1), Gallery row in the Viewer Badge browser (3 tones x 3 sizes), tests `packages/design_system/test/ui/components/app_badge_tone_test.dart`.
- `MissionCardBadge`, `MissionSourceTag` -> `AppBadge` Large Tonal Cyan. Before/After: `p6-missions-before-after/p6-missions-badges-before-after-{en,fa}.png`.
  Change: height 36 -> 22, padding 8/0 -> Master Large 8/4, text ShopText.bodyStrong -> Status-Large 12/14, fill Info at low opacity -> Container/Cyan, ink #00A6F4 -> On Container/Cyan.
- Missions group C is now fully closed: only `MissionQuestSteps` and `MissionGameRow`/`_AppRow` stay DIFFERENT (no Master twin), plus the FAM-21 L2 promotion of `Countdown`/`QuestProgress`.
