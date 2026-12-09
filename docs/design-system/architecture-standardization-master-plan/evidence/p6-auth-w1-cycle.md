# P6 W1 Auth cycle (D-406)

Date: 2026-12-07. Figma access was read-only. The tools used were `get_metadata`,
`get_design_context` and `get_variable_defs` on Master `7P9rKyX2Qketzjwwah4peT`, in the
Authentication section `20433:178591` (EN Dark v0.2) and the Base Text Field set `18562:5887`.

## What Master shows

| Code before | Master | Result |
|---|---|---|
| `UsernameStatusBadge` pill | Base Text Field **Trailing Status**, not a Badge | New L1 `AppFieldStatus` |
| `_IdeaPill` | 3 × **Small Fill Button**, Tonal, with Palette/Primary roles; not Chips | `AppButton(small, tonal, tone: primary)` |
| `_PointsPill` | **Price Tag** Points / Small / Pill (`20433:178668`) | `PriceTag` |
| Password / OTP / Create Password / Username / Avatar titles | **Page Header** instance | `AppPageHeader` |
| Auth Entry `AuthIntro` | Page Header, but on a screen with no hero and a different layout | Not changed; needs an owner decision |
| `JourneyHeader` (Notifications, All Set, Welcome Back) | A local frame "Activate Notification Header" | Not changed |
| "or continue with" divider | A local frame, only on Need Help | W2 |
| Auth toast | No toast on any Auth frame | W2: a Master Toast cycle is needed |

## Changes

1. **Skin roles.** Green/500, Palette/Primary and Palette/Primary Container are appended
   from `get_variable_defs`. The evidence is `docs/snapshots/2026-12-07_master-auth-roles/`.
   They follow the D-398 rule: the Light twin is pending.
2. **`AppFieldStatus` (L1).**
   - Geometry: 8/6 padding, radius 10, an 18 icon slot holding a 14 Fill glyph, and a
     14/18 label.
   - Success is Green/500 with `check`; Error is Rose/500 with `release_alert`. The fill is
     the tone at 10%.
   - FA uses tracking 0, and the icon stays on the start side.
   - Tests: `packages/design_system/test/fields/app_field_status_test.dart`.
   - Gallery: the TextField tab.
3. **`AppButtonTone.primary`.** Tonal only. It paints Palette/Primary Container with a
   Palette/Primary label. The same test file covers it.
4. **Username.**
   - The status renders `AppFieldStatus`. The checking spinner and the spring pop are kept.
   - Suggestions are `AppButton`s and use the shared Button press motion.
5. **Welcome Back.** `PriceTag(points, small, pill)`. The HTML count-up still drives the
   amount.
6. **Headers.** `AppPageHeader` on Password, OTP, Create Password and `JourneyStep`.
   - The gap between title and subtitle goes from 8 to 0.
   - The OTP destination is no longer bold, because the Master subtitle is plain.

Evidence is in `p6-auth-w1-before-after/`, as
`p6-auth-{username,password,otp,create,welcome}-{before,after}-{en,fa}.png`, with full screens
at 402×874, Dark, DPR 1. The OTP and Create Password Before images were rendered from the
HEAD versions of those two files.

Severity: medium. The status, the suggestions and the header spacing change on every
registration step.

## Errata

- E-151: the Master Available screen shows the Error status. Code uses the Success state.
- E-152: the Phone and Email Available screens differ on suggestions. Code keeps D-161.

## Left for later

- Auth Entry: Master Login with Phone has no hero, and its bonus pill and layout differ.
  Aligning the screen needs the owner to decide against D-135 (the HTML hero).
- Master Toast canonical (Status × Action × Language): W2.
- `HtmlJourneyTokens.unChip*` and `unBadge*` may now be unused. Check them in P7.

## Unchanged

Navigation, motion durations, server data, l10n and Auth Entry.
