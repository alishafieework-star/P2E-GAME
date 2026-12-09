# P6 — onboarding feature cycle: read-only classification, no code change

Figma access: none needed (code, registers and the P4 pager cycle). 6 call-site rows (`migration-dedup.json`, feature `onboarding`).
Source rule: D-135/D-138 — onboarding is the HTML prototype flow; the HTML wins where Figma has no frame.

## Locks
`onboarding_quests.dart` and `onboarding_wall.dart` are modified (uncommitted) by another agent. Not touched.

## Rows
| Row | Site | Verdict |
|---|---|---|
| IMP-051 `RewardBadge` -> FIG-029 | `onboarding_quests.dart:245` (locked) | Blocked. |
| IMP-165 `_GameCard` -> FIG-068 | `onboarding_wall.dart:406` (locked) | Blocked; merge with the games card family (FAM-22, `p5-game-cards-cycle.md`) once games and this file are free. |
| IMP-248 `_Dots` -> FIG-151 | `onboarding_screen.dart:144` | HTML `.ob-dots`: active dot stretches into a pill with `splashGradientMid`, animated (`obDotMs`, `HtmlJourneyTokens.ease`), reduced-motion aware. `AppPageIndicator(style: pager)` uses Master colours (On Surface/Emphasis, Muted) and no stretch animation: colour and motion change. Not appearance-neutral; HTML wins. No migration. |
| IMP-149 `_Node`, IMP-151 `_Segment` x2 -> FIG-058/059 | `onboarding_steps.dart:113/124/140` | Animated step timeline (pulse, marching dotted segment, sparks) from the HTML prototype. Master Step Wizard (FIG-040) is a separate L2 cycle and static; moving would drop prototype motion (D-135, D-136). No migration. |

## Result
No appearance-neutral migration exists; no file edited; gates unchanged.

## Open (owner)
- Decided 2026-12-07: `_Dots`, `_Node` and `_Segment` are registered SANCTIONED (D-390). Adopting the Master components would need a separate Before/After PR.
- `_GameCard` and `RewardBadge` after the lock on the two files clears.
