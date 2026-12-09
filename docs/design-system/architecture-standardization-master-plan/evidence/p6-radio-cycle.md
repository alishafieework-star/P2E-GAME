# P6 W1 player_profile: Radio (D-408)

Date: 2026-12-07. Figma access was read-only: `get_design_context` on Master
`7P9rKyX2Qketzjwwah4peT`, Radio `19875:20` and Radio Button `16481:4995`.

## What Master shows

Radio is 24px with radius 10 and a 2px Outline/Base ring.

| State | Inside the ring |
|---|---|
| Selected | On Surface/Emphasis under a 5px Surface Container/High inset shadow. The result is a white 10×10 square at inset 7, inside a dark ring. Its radius is 3: the 8px padding-box radius less the 5px shadow. |
| Default | Empty. |
| Disabled | 40% opacity. |

## Code before

| Mark | Selected inside | Fill |
|---|---|---|
| `AppRadioMark` (L1, D-405) | 10×10 white square at inset 7, radius 5 (a circle) | None. The ring showed the row surface. |
| `SettingsChoiceMark` (L2, 11 uses) | 14×14 white square at inset 5 | Surface Container/High |

## Changes

1. **`AppRadioMark`** paints the Master Surface Container/High inset ring under the
   selected square, and the square radius goes from 5 to 3. Tests: `packages/design_system/test/fields/app_radio_mark_test.dart` checks ring, size, inset and radius.
2. **`SettingsChoiceMark` → `AppRadioMark`** at all 11 call sites, each with an
   `elementId` of `<owner>.mark`. The call sites are:
   - Settings rows
   - `ListRow` radio
   - theme picker
   - linked services
   - password recovery
   - identity documents
   - account deletion reasons
   - take a break
   - address card
   - Shop delivery recipient
3. **`SettingsChoiceMark` deleted.** It had zero uses left. The registry marks it
   `present: false`.

Evidence is in `p6-radio-before-after/`, as `p6-radio-{before,after}-{en,fa}.png`. Each
image shows `ListRow` radio rows at 1× and the trailing mark magnified 3×. All are Dark,
DPR 1.

Severity: low. The selected square inside every Settings radio is 4px smaller.

## Unchanged

Navigation, motion durations, server data and l10n. `settingsChoice*` tokens stay; the
theme picker card border, password option and storage rows still use them.
