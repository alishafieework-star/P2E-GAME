# P6 W1 player_profile: Progress Bar (D-413)

Date: 2026-12-08. Figma access was read-only: `get_metadata` on the Master
`7P9rKyX2Qketzjwwah4peT` page "EN - Dark Version - v0.2" (`20433:178352`),
and `get_design_context` on `20433:223370` (Achievement progress) and
`20693:201474` (Responsible play Progress).

## What Master shows

| Master layer | Kind | Content |
|---|---|---|
| Achievements "Line Progress" `20433:223383` | Frame, same as Progress Bar `19882:62` Brand | 6px Surface Container/Highest track; Gradient/Brand fill (stop 49.7%); rounded. |
| Responsible play "Progress" `20693:201474` | Frame | 8px track, radius 4; flat Palette/Primary fill. Not the Brand bar. |
| Profile Page `20433:222864`, Data & storage `20690:199405` | — | No linear bar. |

## Code before

| Widget | Use | Difference from Master |
|---|---|---|
| `ProfileProgressTrack` | Achievements aggregate and rows | Painted its own Brand track; directional gradient, so reversed in FA; `kind` axis and older-file node ids. |
| Responsible today track | Responsible play | Matches the local Master frame. |
| `PlayerHubProgress`, storage phone bar | Player Hub, Data & storage | No Master counterpart. |

## Changes

1. `ProfileProgressTrack` keeps its D-244 page-entrance motion. It now
   paints `AppProgressBar(tone: brand, animated: false)`, so the motion
   durations and curves are unchanged.
2. The `kind` axis is removed.
3. The responsible, Player Hub and storage bars stay Local.

## Visible effect (severity low)

- FA: the gradient runs blue → purple → rose from left to right (it was
  mirrored).
- EN: the aggregate gradient's middle stop moves from 49.7% to 50%, which is
  not visible.

## Evidence

`p6-progress-before-after/` holds Before and After for EN and FA (Dark,
DPR 1, reduced motion) at 25% and 60%.
Test: `test/features/player_profile/p6_progress_capture_test.dart`.
