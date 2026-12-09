# P6 — auth Before/After PR: Signed-in Account

Figma access: none this PR (Master facts from the P5/FAM-32 cycle; read-only). Dark captures, DPR 1, 402 wide, product skin, bundled fonts.
Images: `p6-auth-before-after/p6-auth-{before,after}-{en,fa}.png` (review artifacts, not goldens; no golden baseline was changed).

## Scope
- `PasswordAccountCard` (Enter Your Password) and `ContinueAsCard` (Auth Entry, Continue as / Not you) -> L2 `SignedInAccountCard` (Master `21056:1607`).
- Both old files deleted (zero remaining usage); `auth_entry_widgets.dart` no longer exports `continue_as_card.dart`.
- `SignedInAccountCard` gained optional `onTap`/`tapLabel` (whole avatar+text press with the shared row press scale and reduced-motion respect) and `identifierKey`/`changeKey`
  so the existing keys `auth.continue-as.label` and `auth.not-you` still work; text wraps at scale > 1 or RTL like the old Continue-as row (no clipping); stored label shown with the same bidi isolate (D-058).
- NOT migrated: Welcome Back `_PointsPill` (its amount uses the `_CountUp` animation, which `PriceTag` cannot show), Toast/Divider/Badge/Chip/Header rows (see `p6-auth-cycle.md`).

## Before -> After
| Aspect | Before | After (Master) |
|---|---|---|
| Surface | Surface Container/High + 1.5px Outline/Variant stroke | Surface Container/Base, no stroke |
| Radius | Auth `pillRadius` | 18 |
| Height | PasswordAccountCard 56, ContinueAsCard 64 | both 68 (padding 10, avatar cell 48) |
| Avatar | solid Primary/Purple circle, white letter (PlayerAvatar for Continue as) | 38 circle Container/Purple in a 48 cell, Primary/Purple letter |
| Text | Auth tokens (English styles in both languages) | Master styles: label Medium 14, value SemiBold 16 (FA 18) |
| Change / Not you | blue text button (Action/Accent) | `AppButton` small text; ink is Master Palette/Primary blue via the new `tone: accent` for Text buttons (After) |
| Interaction | press scale on row (ContinueAs), Change not scaled | same press scale on the tap region; Change uses AppButton press |
| Identity | none | Master file key, set `21056:1607`, variant ids per language |

## Residual differences (open)
- Change/Not you ink: resolved. `AppButton` now allows `tone: accent` on Text type (transparent surface, Palette/Primary ink); Filled accent and other types unchanged.
- Avatar letter ink is Primary/Purple (no On-container Purple role). FA typography is the Vazirmatn fallback (R-003). Light not captured.

## Verification
- `flutter test test/features/auth`: 510 passed, 2 skipped (screen_test covers Continue as, Persian digits, Not you, submit); `signed_in_capture_test.dart` (EN/FA geometry, tap, evidence PNGs); `signed_in_account_card_test.dart`.
- format, analyze (`lib/features/auth`, `lib/shared`), `check_architecture`, `sync_agent_files --check`: see final report.

## Rollback
Revert this change set; the deleted widgets return from git.
