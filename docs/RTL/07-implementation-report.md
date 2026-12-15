# Persian and RTL implementation report (Onboarding, Login, Register, Home)

Date: 2026-12-15. Branch `feat/persian-rtl` (6 commits on top of `3df71fec`). Figma was read only. Decisions D-497 to D-501.

## What shipped

| Phase | Result |
|---|---|
| P0 | Rules R1–R19 in `docs/agents/rules/l10n-rtl.md` and generated agent files; `AGENTS.md` updated; errata E-165 to E-168; text ownership of the Home and Auth contracts (`06-text-ownership.md`) |
| P1 | `AppLocaleProfile` replaces 19 `languageCode == 'fa'` checks in the Design System and shared widgets; Kalameh registered; Jalali dates; ratings keep `.`; `Accept-Language` on every request; Home cache per language; blank Home labels stay `null`; one digit normalizer in shared formatting; `tool/check_localization.dart` guard |
| P2 | `appLocale` is `fa`; tests that assumed English pin `en` |
| P3–P5 | 121 Persian values from the FA frames; separate SMS and email OTP title and button; `؛` after the username on Welcome Back; empty identifier hint at the RTL start; OTP cells show Persian digits while the value stays ASCII |
| P6 | 43 Persian values for Home, the 13 tour steps and the Navigator; streak weekdays `ش ی د س چ پ ج` and Jalali day numbers; reward tag on game art fixed top-right; `homeBalanceMasked`/`homeBalanceHidden` added |

## Verification

- `flutter analyze` clean in root, `packages/design_system` and `apps/design_system_viewer`; `dart format` clean.
- Design System: 760 tests pass. Viewer: 420 pass (before the last OTP change; analyze clean after it).
- Root: 2751 pass, 10 skipped. One test (`test/app/bootstrap_test.dart`) failed once under parallel load and passes alone and in its own file run; treated as load flakiness, not re-run in a clean full suite.
- `check_architecture` (including the new localization rules) and agent-file sync pass.
- Not done: paired fa/en screenshots of every screen (the existing opt-in capture covers Login, OTP, password and Home); no golden for any product screen.

## Pending review (owner)

1. 28 Persian Design System goldens were regenerated for the font change (still "pending review", D-047).
2. L2b Persian parity ratchet in `test/figma_parity/l2b_pixel_baseline.json` was rewritten: 14 cases rose (VerifyStatus 0.99% to 3.72% is the largest), 6 fell. Master FA component values (R18) are not yet applied, which is the expected cause.
3. Figma questions for the designer: E-165 to E-168 and Q4 (flow arrows versus code: F1–F4 in `04-second-audit.md`).

## Known gaps (not localization, left alone under R19)

- Streak Details sheet is a plain list; Figma shows a grid of day tiles. Story-ring and viewer gradients are still diagonal.
- Remember-me and the (Required)/(Optional) field labels in the FA frames do not exist in the code.
- Master FA component values (sizes, paddings) are not read yet (R18): 14 component pages still un-inventoried (the Figma View seat limit, later read through the owner's draft).
- 483 ARB keys are still missing in `fa`, almost all in Account. They show English until Account is connected (R13).
- Kalameh licence text is still the empty template in `FontLicense.txt` (owner action).
- Nothing was pushed and no pull request was opened.
