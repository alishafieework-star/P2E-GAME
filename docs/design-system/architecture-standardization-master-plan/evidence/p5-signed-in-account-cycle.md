# P5 — Signed-in Account (FAM-32) cycle

Figma access: read-only (`get_design_context`). Master `7P9rKyX2Qketzjwwah4peT`, Dark only.

## Master facts: Signed-in Account `21056:1607` (Language EN `19866:52143` | FA `21056:1577`)
- 362 wide card, Surface Container/Base, radius 18, padding 10, gap 10. Avatar cell 48 with a 38 circle (Container/Purple), letter 20/26.
- Info: label Medium 14/18 On Surface/Variant (row 20 tall), phone SemiBold 16/20 (FA 18/20) On Surface/Emphasis (row 24); FA gap 4.
- Change = Small Button, text only, Palette/Primary ink. FA mirrors the row.

## Diff vs code
- `PasswordAccountCard` (auth): Surface Container/High with an Outline/Variant stroke, round Primary/Purple avatar with white letter, TextButton "Change"; legacy auth tokens, no identity.
- `ContinueAsCard` (auth) and `AccountSwitcherRow` (player_profile, locked) are further local rebuilds. Auth files are mostly untouched by others but changing the card changes appearance (stroke, surface, avatar colours), so it is an Before/After item.

## Change (additive, L2)
- `lib/shared/tokens/signed_in_account_tokens.dart`, `lib/shared/widgets/signed_in_account_card.dart` (`SignedInAccountCard`), Master identity, `AppButton` small text for Change.
- `test/shared/widgets/signed_in_account_card_test.dart` (EN/FA: width, min height, identity, start inset 68, Change callback).

## Not changed / open
- Migration of `PasswordAccountCard`, `ContinueAsCard`, `AccountSwitcherRow` (appearance change; separate Before/After PR).
- Avatar letter ink uses Primary/Purple (no On-container Purple skin role); Change ink is the AppButton text tone, not exactly Palette/Primary.
- Phone number is forced LTR. FA typography is the Vazirmatn fallback (R-003). Light not captured.
