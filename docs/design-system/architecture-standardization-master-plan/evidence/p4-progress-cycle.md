# P4 / FAM-12 Progress Bar cycle (2026-12-07)

Figma Master `7P9rKyX2Qketzjwwah4peT` was read-only (get_metadata, get_design_context, get_variable_defs). No PNG download.

## Step 1-2: Master Progress Bar (19882:62, FIG-031)
- 42 variants: Value 0..100 step 5 x Language EN/FA. Frames 306x6.
- Track: Surface Container/Highest (#404040 in the captured mode), radius 6.
- Fill: style Gradient/Brand, left to right #00A6F4, #8A38F5 (50%), #FF2056; rounded ends; EN fills from the left, FA from the right while the gradient stays left to right.
- No height, tone or label axes. Node ids: EN 19882:20+2k, FA 21032:113453+2k (k = value/5).

| Item | Master | AppProgressBar before | After |
|---|---|---|---|
| Height | 6 | sm 6 / md 8 (default) / lg 12 | brand tone = 6 (others unchanged) |
| Fill | gradient, rounded ends | flat tone fills, square end | brand tone = gradient, rounded ends |
| Track dark | Highest | Highest | same |
| Track light | not captured | High | unchanged |
| Identity | Master set/variant | legacy 1:7706, provisional | brand: Master node per value/language, final |

## Step 3: parallels
MissionProgressLine, ProfileProgressTrack, PlayerHubProgress, _ProgressTrack, _DataProgress, QuestProgress, home tour _Progress live in locked or Agent-modified files or draw their own style: not migrated.

## Step 4-5 (Expand only)
- New `AppProgressTone.brand` + `tokens/progress_brand.dart` (hand-written because `generate_games_components.cjs` is modified by another agent). No default, existing tone or call site changed, so no golden changed.
- Tests: 8 new cases (EN/FA x 0/5/50/100): size 306x6, fill width, start edge, gradient colors/stops, Master identity.

## Open (owner)
- Switching the 7 existing call sites to `tone: brand` changes their look (flat 8px pink -> 6px gradient): OD-03 style Before/After PR, not done.
- Master light-mode track is not captured; light keeps Surface Container/High.
- Purple #8A38F5 is a Master style stop with no palette primitive.
- `reel` presentation (3px, Games file) is not in the Master Progress set.
