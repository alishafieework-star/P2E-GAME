# P4 — Text Fields (FAM-04) cycle

Figma access: read-only (`get_metadata`, `get_design_context`). Master `7P9rKyX2Qketzjwwah4peT`, Dark only.

## Master facts
- Base Text Field `18562:5887`: EN frames 102 (Default) / 106 (other states); FA frames 102 / **110**.
  FA has a 4px gap between the label row and the input row (EN has none); label/input line heights are the same (18/24).
  Persian styles (KalamehFaNum) carry letter spacing 0; Outfit EN uses -4%.
- Base Label Text Field `18994:23694`: 12 variants incl. **Warning** (EN 164, FA 168).
- Base Password Field `18675:14621`: FA Visibility On = 110 for floating states, but FA Visibility Off Written/Success/Error = **106** (inconsistent inside Master).
- OTP Field `18832:8031`: 104 in EN and FA (no change).

## Diff vs code (before)
EN heights matched (102/106). FA total was 106 instead of 110; Persian text kept EN tracking.

## Change (additive)
- `FieldSpec.textStyle(persian: true)`: letter spacing 0 (all field families).
- `AppFieldSurface`: 4px label/input gap in FA floating states for the Text Field family only (`field-fa-label-gap`).
- Test `test/fields/app_text_field_master_test.dart` (EN 102/106, FA 102/110).
- FA text field / password goldens regenerated (Windows, pending review D-047), verified twice without update.

## Not changed / open
- **Password FA**: gap not applied because Master is inconsistent (On 110, Off 106). Needs designer answer (new erratum candidate).
- **Warning state** of Base Label Text Field has no code counterpart (PARTIAL); needs owner decision before adding a state.
- Identity: field variants still point at the legacy 7PGTHT5 file key through generated data; moving to Master ids needs the generator (locked) or a Master snapshot.
- Hard-coded `4` gap lives in `field_surface.dart` instead of a token (tokens generator is locked).
- Migrations of Identity/Address/ProfileDisplayName/SettingsPassword fields: later PR per feature.
