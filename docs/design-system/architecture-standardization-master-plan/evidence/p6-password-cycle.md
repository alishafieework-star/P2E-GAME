# P6 W1 player_profile: Password Field, row 44a (D-416)

Date: 2026-12-08. Figma access was read-only. Calls made on Master
`7P9rKyX2Qketzjwwah4peT`:

- `get_metadata` on Base Password Field `18675:14621`.
- `get_design_context` on Default `18675:15124`, Written `18675:15072` and
  the Settings instance `20691:200544`.
- `get_design_context` on Display name `20433:223191`, Address `20619:196212`
  and First name `20636:196390`. These are for row 44b.

## What Master shows

| Part | Master |
|---|---|
| Default | Surface Container/Base, 2px Outline/Variant, radius 16, min height 60, padding 16/8, label Variant/Button-Medium On Surface/Base, 44px eye slot |
| Written | 2px Outline/Base, padding 16/10, floating label 14 On Surface/Variant, dots and caret |
| Settings current-password instances | Fill overridden to Surface Container/High. The New/Confirm instances keep the component fill (E-153). |

## Changes

1. The 4 `SettingsPasswordField` sites use L1 `AppPasswordField`:
   - `account.password.current`
   - `account.password.new`
   - `account.password.confirm`
   - `account.two-step.password.current`
2. These behaviors are kept:
   - Server length limit (`LengthLimitingTextInputFormatter`).
   - `visiblePassword` keyboard and the next/done actions.
   - LTR editing.
   - Text-edit feedback, which L1 already emits.
   - `keepVisibleAboveKeyboard`.
   - Element ids and the `.editor` key.
3. `SettingsPasswordField` and `SettingsPasswordKind` are deleted.

## Visible effect (severity low)

- Current password: the fill is Surface Container/Base instead of High, as
  in the Master component (E-153 is open for the designer).
- All four fields: the component stroke and padding. Written uses
  Outline/Base. The eye icon is the L1 icon instead of the source PNG.

## Row 44b (open)

Display name, Username, Bio, Address (4 fields), KYC names and document
number, and the account edit field are **Base Label Text Field**
`18994:23694` instances (FIG-014). That component has:

- A label row above the input (Label-Small, padding 8).
- A leading icon.
- A Required/Optional indicator.
- An input container: Surface Container/Base, 1.5px Outline/Base,
  radius 16, padding 14, gap 12.
- Multiline 104 for bio and address.
- Supporting text below.

L1 `AppTextField` is the floating-label Base Text Field (FIG-013), so it
can't render these. The registry lists FIG-014 as PARTIAL, and the snapshot
has no tokens for it.

## Evidence

`p6-password-before-after/` holds Before and After for EN and FA (Dark,
DPR 1). The rows are:

1. Current password, empty.
2. Current password, written.
3. New password, written.
4. Confirmation, empty.

Test: `test/features/player_profile/p6_password_field_capture_test.dart`.
