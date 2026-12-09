# P6 W2 row 22: Timer / Countdown (D-426)

Date: 2026-12-08. Figma access was read-only (`get_metadata`,
`get_design_context`, `get_screenshot`). Master set: Timer `21032:113452`
(EN `20119:704`, FA `21032:113410`). Master description: countdown timer for
quests and limited missions.

## Master vs code

| Part | Master | Code before |
|---|---|---|
| Unit gap / divider | 6; two 2.5 dots, gap 4, bottom inset 20 | same |
| Digit plate | 28 wide, padding 6, radius 5, Surface Container/High | same |
| Digit text | Number-Large 16/20 SemiBold, On Surface/Emphasis | same |
| Digit gap | 4 | same |
| Label | Status-Medium 10/12, inset 2.5, gap 4 below plates | same |
| FA unit order | Day … Second left to right | **mirrored** (Day on the right) |

## Change

- Promoted to L2: `lib/shared/widgets/countdown.dart` (FAM-21). The missions
  file is removed; `quest_card.dart` re-exports `CountdownUnit` from the new
  path. Callers: the Mission/Home quest card and the live Home countdown.
- Identity: `timer.countdown`, Master variant per language, status final.
- FA: the unit row and its narrow-width wrap are physical LTR, as in Master.

Visual change: EN none (byte-identical capture). FA **low** (unit order).
Motion, durations and deadline formatting are unchanged.

## Evidence

`p6-countdown-before-after/` (EN/FA, Dark, DPR 1), from
`test/features/missions/p6_countdown_capture_test.dart`, sample
00 : 06 : 47 : 49. `countdown_test.dart` adds a Day-left-of-Hour RTL check.
Registry: L2 `Countdown` added to `implementations-added.json`; the three
old missions-path entries are now `present: false` (expected).
