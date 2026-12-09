# P6 W1 player_profile: Base Label Text Field, row 44b (D-417)

Date: 2026-12-08. Figma access was read-only. Calls made on Master
`7P9rKyX2Qketzjwwah4peT`:

- `get_metadata` on Base Label Text Field `18994:23694`, Written
  `18994:23753` and Success `18994:23782`.
- `get_design_context` on the Base Label states and on the profile instances
  Display name `20433:223191`, Address `20619:196212` and First name
  `20636:196390` (read during row 44a).

## What Master shows

| Part | Master |
|---|---|
| Label row | 18 high, inset 8. Label 14 SemiBold On Surface/Emphasis; requirement indicator 14 Regular On Surface/Muted, gap 6 |
| Input Container | Surface Container/Base, radius 16, padding 14, leading icon 24, gap 12 to the Text Field. Component height 104 (multiline); the profile single-line instances are 52 |
| Text | Input 16 SemiBold On Surface/Emphasis; placeholder 16 Regular On Surface/Muted. The Text Field starts at y 14, level with the leading icon |
| Strokes (inside) | Default Outline/Variant 1.5, Focused Outline/Base 2, Written Outline/Base 1.5, Success/Warning/Error Outline/Variant 1.5 |
| Validation Indicator | Beside the input, gap 10, same height as the input, padding 14, icon 20 + text 14. Success uses the verified icon |
| Supporting row | Gap 12, inset 8, icon 16, text 14 Medium On Surface/Variant; Error text Rose/500 |

## Changes

1. L1 `AppTextField` gains `FieldInputPresentation.labeled`:
   - New options: `multiline`, `validationIndicator`, `textCapitalization`,
     `onTap`, `onEditingComplete`.
   - New types: `FieldValidationIndicator`, `FieldIndicatorTone`.
   - Hand-written Master values: `tokens/label_field_tokens.dart`.
   - Identity on the Master State × Language node: `FieldMasterSource`,
     `FieldBaseLabelState`.
2. Local widgets become thin compositions of L1:
   - `AddressInputField`
   - `IdentityFormField`
   - `ProfileBioField`
   - `ProfileDisplayNameField`
   - `ProfileUsernameField`
3. These behaviors are kept:
   - Element ids.
   - Keyboard types and next/done/newline actions.
   - Formatters, length limits (500/16/32, identity digits) and LTR rules.
   - The date picker tap.
   - Keyboard reveal.
4. `_FieldFrame` and `_InputPlate` are deleted.
5. `AccountEditField` stays because it is the Light path (D-175/D-231).
6. Viewer: the TextField tab has a "Base Label Text Field" presentation.

## Visible effect (severity low)

- Error fields keep the neutral stroke; only the message turns Rose
  (Before: Rose stroke).
- Focused-written address: Outline/Base 2 instead of Primary 1.5 (D-309
  superseded).
- Strokes sit inside the box, so edges are 1px sharper than the centered
  strokes.
- KYC fields keep their leading glyph when focused; the focused-glyph swap is
  gone.
- Layout, sizes and copy are unchanged: single-line 52, multiline 104,
  indicator 52 (measured).

Before/After (EN, FA, Dark, DPR 1): `p6-label-field-before-after/`.

## Tests

- New: `packages/design_system/test/fields/app_text_field_labeled_test.dart`
  (geometry, states, indicator, identity).
- Updated to L1 keys (`.editor`, `.visual`, `field-validation-indicator`) and
  Master states:
  - `address_input_source_states_test.dart`
  - `identity_form_screens_test.dart`
  - `profile_bio_field_test.dart`
  - `profile_edit_identity_v2_test.dart`
  - `account_menu_test.dart`
  - Settings router tests and the `integration_test/settings_phase07_*`
    and `settings_phase08_*` files.
