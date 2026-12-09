# P6 W1 player_profile: OTP Field (D-415)

Date: 2026-12-08. Figma access was read-only: `get_metadata` and
`get_design_context` on the Master `7P9rKyX2Qketzjwwah4peT` OTP Field
`18832:8031` (Error `18832:8109`) and the Delete account instance
`20766:203580`.

## What Master shows

| Part | Master |
|---|---|
| Group "OTP Number Inputs" | 370×62, no padding, gap 8 |
| Cells | 6, sharing the width (51.67 each at 370), 62 high |
| Divider | 12 wide after cell 1, 4px "Caret Point" stroke with rounded ends |
| Error | Cells keep the Outline/Variant stroke; text is Rose/500 |
| "Supporting Text Container" `18832:8122` | 8 below the cells; the Text Field support box with an 18px icon |

## Code before

| Widget | Difference from Master |
|---|---|
| L1 `AppOtpField` | Generated `otpComposition` came from an older 362×78 frame: 8px padding all round, fixed 48px cells, a square 10px divider, and a `FittedBox` that shrank the whole group on narrow screens. Supporting text was plain text. |
| Local `SettingsPasswordOtp` | Its own editor and cell row with a source-PNG divider. The D-319 deletion error used the Written stroke. |
| Local `DeletionCodeMessage` | A separate support box below the code. |

## Changes

1. `OtpMasterGeometry` (tokens, raw values allowed) holds the Master
   geometry. `AppOtpField` lays the cells out with `Expanded`, draws a
   rounded divider, and gives an unbounded parent 370.
2. Source-tone messages use the Text Field support box. The status tone
   (Auth, Shop) keeps its plain message, rose stroke and shake.
3. Both Settings sites use `AppOtpField(sourceDivider: true)`.
   `SettingsPasswordOtp`, `SettingsOtpUsage` and `DeletionCodeMessage` are
   deleted.
4. These behaviors are kept:
   - Text-edit `ControlFeedback`.
   - `keepVisibleAboveKeyboard`.
   - Element ids.
   - LTR cell order (D-209).
   - The caret never sits before the server prefix
     (`PrefixedCodeController`).
5. The OTP readiness goldens (`otp-en-dark-1.0`, `otp-fa-dark-1.0`,
   `otp-fa-dark-2.0`, 402) were rebuilt with the owner's approval. Two runs
   without `--update-goldens` both passed. `otp-status` covers cells only and
   is unchanged.

## Visible effect (severity medium)

- Auth OTP and Shop DCB: cells are wider (about 53px instead of 48 at a
  402 screen), with no outer padding. The divider is 12px and rounded.
- Settings password and deletion code: the divider is drawn instead of a
  PNG. The deletion error stroke is Outline/Variant (#404040 instead of
  #262626). The error message is the field's own support box.

## App Bar goldens

The App Bar readiness goldens (`appbar-en-dark-1.0`, `appbar-fa-dark-1.0`,
`appbar-fa-dark-2.0`, 402) had been stale since D-409 changed
`AppBarSpec`. With the owner's approval ("بله، App Bar") they were rebuilt.
The OTP sheets were also rebuilt again after the source-tone support box was
added. The full DS golden suite passed twice without `--update-goldens`
(70/70).

## Evidence

`p6-otp-before-after/` holds Before and After for EN and FA (Dark, DPR 1).
The rows are:

1. Settings password, empty.
2. Deletion code with an error.
3. Shared status field, written.
4. Shared status field with an error.

Test: `test/features/player_profile/p6_otp_capture_test.dart`.
