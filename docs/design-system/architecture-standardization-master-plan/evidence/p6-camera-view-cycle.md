# P6 W2 row 32: Camera View (D-436)

Owner approval: "بله، ردیف ۳۲". Figma Master `7P9rKyX2Qketzjwwah4peT` was read only
(`get_metadata`, `get_design_context`, `get_variable_defs`, `get_screenshot`).

## Master
Camera View `20605:273` (FIG-130, target Local): Document `20605:160`, Face `20605:222`, Document Back `20634:158`,
FA `21059:1014` / `21059:1056` / `21059:1118`.

| Part | Master | Code |
|---|---|---|
| Top bar | 56, padding 16, 48 controls radius 24, White 14 % | same (`kycCameraHeaderHeight`, `kycCameraControlSize`) |
| Title | Label-Medium Emphasis + Body-Small On Surface/Base, gap 2 | same |
| Document guide | 338×214, scrim = boolean subtract at (32, 304.005) | same (test asserts the rect) |
| Instruction | Title-Small + Body-Medium, inline 32, gap 6, viewport gap 28 | same |
| Controls | 72 high, inline 40, gallery 48, shutter 72 | same; shutter at (165, 768) |
| Face guide | 320×400, viewport gap 20; pose chips gap 8, 12×6, radius 20 | same |
| Auto capture | pill 16×10, radius 24, hourglass 18 | same |

## Decision
ALIGN-LOCAL confirmed: no code change. Open items moved out:
- **Step Wizard** (FIG-040): Master FA fills from the right; the camera wizards are fixed SVG exports. New reaudit row 46.
- **Face tick ring in FA**: Master mirrors it; code keeps it physical. Owner kept it physical (D-437, E-157 closed).
- The ID Card illustration in Master's guide stands for the preview; the real camera feed fills that slot.

## Evidence (Dark, DPR 1)
`p6-camera-view-before-after/`: Document front and Face, EN and FA, on a solid diagnostic preview. No After: unchanged.
