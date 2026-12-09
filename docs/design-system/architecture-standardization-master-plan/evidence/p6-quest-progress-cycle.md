# P6 W2 row 23: quest track (D-427)

Date: 2026-12-08. Figma access was read-only (`get_metadata`,
`get_design_context`, `get_screenshot`). Master sets: Quest Node `19882:108`,
Quest Segment `19882:118`, read in place in Mission Item Type=Quest
`19882:149` (EN) and the Mission Item set screenshot (EN/FA).

## Master vs code

| Part | Master | Before | After |
|---|---|---|---|
| Node plate | 28, radius 8, Surface Container/Highest | same | same |
| Node glyph | 14 | **20** | 14 |
| Segment | 12 high; Done Green/500 | same | same |
| Segment Pending (Dark) | Surface Container/Highest, solid | **#404040 at 70%** | solid role |
| Reward pill | radius 16, padding 6×2, 12 above node | same | same |
| Markers | crown, verified, trophy | same | same |
| FA | track mirrored | same | same |

Kept by owner decisions: the Home fixed-50 segments and moving stripe
(D-171), Mission's equal segments with no stripe (D-227), and all motion.
Light keeps the Home snapshot values, because Master has no Light set.

## Structure

`QuestProgress` is now L2: `lib/shared/widgets/quest_progress.dart`. It is
used on the Home and Mission quest cards (two Figma sections).
`quest_card.dart` and `mission_ready_card.dart` re-export
`QuestStepReward`. The Master values live in
`lib/shared/tokens/quest_track_tokens.dart`.

Visual change: **low** (smaller node glyphs; lighter pending track in Dark).

## Not migrated (R-142)

- Onboarding `_Node` / `_Segment`: a vertical, numbered HTML-journey stepper
  (D-135/D-138), not the horizontal reward track.
- `MissionQuestSteps`: vertical step-list rows. Requirement Row is a
  met/not-met check (row 24), not an ordered step.

## Noted

Master FA reward pills show the number only. Callers pass a unit today. That
belongs to the `RewardBadge` cross-feature row (D-395).

## Evidence

`p6-quest-progress-before-after/` (EN/FA, Dark, DPR 1, animations off),
from `test/features/missions/p6_quest_progress_capture_test.dart`: Home and
Mission presentations, 2 of 3 steps done.
