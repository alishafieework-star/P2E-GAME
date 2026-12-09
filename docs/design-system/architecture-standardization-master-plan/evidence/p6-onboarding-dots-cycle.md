# P6 W2 row 9: onboarding page dots (D-439)

Owner approval: "بله، ردیف ۹". Figma Master `7P9rKyX2Qketzjwwah4peT` was read only (`get_design_context`, `get_metadata`).

## Master
Pager Dots `20490:43` (FIG-151): Active 1..3 × EN / FA. Dots 6, active pill 20×6, gap 6, radius 3;
active On Surface/Emphasis, inactive On Surface/Muted. Master has no onboarding frame (D-135/D-138 flow is HTML).

## Decision
| Item | Action |
|---|---|
| onboarding `_Dots` | → L1 `AppPageIndicator(style: pager, animate: true)`; D-390 SANCTIONED status reopened and superseded |
| L1 `AppPageIndicator` | EXTEND: optional `animationStyle` (only with `animate`); default stays the tour step timing |
| Motion | unchanged: 400 ms × 1.45 (D-138) with the HTML ease, passed through `animationStyle` |
| Reduced motion | now jumps (L1 rule); before, the dots still eased |

## Before / After (Dark, DPR 1, reduced motion, first slide)
`p6-onboarding-dots-before-after/`: EN and FA, 0.05 % each (the dots row only): blue pill → white, grey dots → Muted.

## Checks
L1 test +1 (custom timing honoured). Onboarding, app, auth screen and HTML journey motion tests: 619 passed.
Full gates in `build/p6-row9-gates.log`.
