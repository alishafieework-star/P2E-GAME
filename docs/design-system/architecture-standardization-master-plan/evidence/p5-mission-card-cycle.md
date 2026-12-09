# P5 — Mission card (FAM-21) cycle: analysis only, no code change

Figma access: read-only (`get_design_context`). Master `7P9rKyX2Qketzjwwah4peT`, Dark only.

## Master facts
- Mission Card `19893:54289` (EN, 370 wide) / `21035:51327` (FA): radius 20, Surface Container/Base; header (thumbnail 46 r10, title Title-Medium 20, subtitle 14, Ready badge, small Continue button); up to 4 Mission Items (338 wide, 166 tall, r16, Surface Container/High, padding 16/12, gap 16); footer Timer; CTA button.
- Mission Item `19882:119` (Progress) / `19882:242` (set): title 16, subtitle 14 Variant, ProgressBar 6px with Gradient/Brand fill, footer 12 + reward Price Tags (Small Pill).
- Timer `20119:704` (EN) / `21032:113410` (FA): number box 28 wide, padding 6, radius 5, Surface Container/High, gap 4 between digits, 6 between units, dots 2.5 with gap 4, label 10 (EN line 12, tracking -0.4; FA line 14). EN digit Outfit 16/20; FA digit KalamehFaNum 22/20.

## Diff vs code (`Countdown`, `QuestProgress`, `QuestCard` in `lib/features/missions`)
- Timer geometry already matches Master EN (28 / 6 / 5 / 4 / 6 / 2.5, digit 16/20, label 10/12, -0.4). Existing test: `test/features/missions/countdown_test.dart`.
- Differences: dot gap 5 vs Master 4 (1px, low); FA digit 22 and label line 14 need Persian typography, which is pending (R-003, Vazirmatn fallback), so not adopted; identity uses legacy file key `7PGTHT5…` and has no Master variant id.
- Pending-segment colour (alpha vs solid Highest), marker icon 20 vs 14 and the reward pill source are appearance changes under OD-03 / D-193 (separate Before/After PR).
- Mission Card/Item Master composition (header + up to 4 items + timer + CTA) differs structurally from the existing `QuestCard` (Quest step track, `GameInfoRow`), so a Master `MissionCard` is a new presentation, not a consolidation.

## Decision
No code was changed. Reasons: Countdown motion depends on feature tokens (`ShopMetrics`/`ShopMotion`), so it cannot move to L2 without a motion change; the rest are OD-03 appearance or R-003 typography items. Building a duplicate L2 Timer would violate ADR-DS-07 (reuse first).

## Open / proposed follow-ups
1. Map `Countdown`/`QuestCard` identity to Master ids (needs a missions-feature edit; low risk, owner approval).
2. Dot gap 5 -> 4 and pending-segment/marker appearance in the OD-03 Before/After PR.
3. Master `MissionCard`/`MissionItem` L2 composition after OD-03 is decided.
4. FA Timer typography waits for R-003.
