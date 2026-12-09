# P6 W2 row 46: Step Wizard (D-438)

Owner approval: "بله، ردیف ۴۶". Figma Master `7P9rKyX2Qketzjwwah4peT` was read only (`get_metadata`, `get_design_context`).

## Master
Step Wizard `20632:203392` (FIG-040): Steps 2..6 × Current × EN / FA, 40 variants (EN `20632:203192…203379`,
FA `21056:321…424`). Frame 354 × 4.01, gap 6, Tour Step Dot `20027:285` bars stretched to equal slots
(4 stroke, round caps 2 past each slot). Done and Current Primary, Next Surface Container/High. FA rows start on the right.
Usage note: under the app bar, 24 side padding.

## Decision
| Item | Action |
|---|---|
| L1 `AppPageIndicator` | EXTEND: `AppPageIndicatorStyle.stepWizard` (stretched bars, 40 variant ids, Steps 2..6) |
| L2 `StepWizard` | created: 24 side padding; player_profile + shop |
| KYC entry stages | `kycDocumentSteps` 5/1, `kycFrontSteps` 5/2, `kycSelfieSteps` 5/4, `kycFormWizard` 5/5 → `StepWizard` |
| KYC cameras | `kycCameraWizard`, `kycFaceWizard` 5/2 → `StepWizard` (centred in the 20.01 slot) |
| Address | `addressSteps` 2/2 → `StepWizard` |
| Shop delivery | `deliverySteps` 2/1 → `StepWizard` |

Host slot heights are unchanged. The SVG exports are unused and wait for W6 cleanup (generated).

## Before / After (Dark, DPR 1)
- `p6-step-wizard-before-after/`: KYC document, front, selfie and name stages plus Address, EN and FA.
  EN 0.20 % (Address only: full Master width); FA 1.26 % (fills from the right).
- Cameras (`p6-camera-view-before-after/` re-run): EN 0.00 %; FA 0.32 % (wizard row only).

## Checks
L1 `app_page_indicator_master_test.dart` +2 (slots 66, RTL start 288, ids). Feature tests 1010 passed.
Viewer Collections gallery shows the style. Full gates in `build/p6-row46-gates.log`.
