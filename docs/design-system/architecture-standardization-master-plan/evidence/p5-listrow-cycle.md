# P5 — List / Settings Row (FAM-17) cycle

Figma access: read-only (`get_metadata`, `get_design_context`). Master `7P9rKyX2Qketzjwwah4peT`, Dark only.

## Master facts
- Settings Row `20686:198749` (FIG-044), Trailing Chevron|Value|Toggle On|Toggle Off|Radio On|Radio Off|Reward x EN|FA.
  EN ids `20686:198681/694/705/718/729/739`, Reward `20737:205736`; FA `21059:334/345/355/364/373/382/391`.
- Min height 56, padding 18 inline / 16 block, gap 14. Icon 24 outline (On Surface/Base). Label Medium 16 On Surface/Base,
  detail Regular 12 On Surface/Muted, meta gap EN 2 / FA 4. Value Regular 14 Palette/Primary, chevron 20, trailing gap 6.
  Switch 48x28, Radio 24 (radius 10, 2px Outline/Base ring), Reward = Price Tag Small Pill (`20078:345`, pads 4/6, radius 12).
- List Item `21056:55` (FIG-041, Language only) and List Item / Toggle / Radio are separate sets; Menu Item `21058:74580` (FIG-122).
- FA row is mirrored by the directional layout (icon on the right, trailing on the left).

## Diff vs code
`SettingsRow` (`lib/features/player_profile/.../settings_group.dart`) is feature-owned, Settings-specific (tone, source node, extended value layouts, switch overlay). It is in `locked-files.md` (Settings phase-08, modified by another agent), so it was not edited.

## Change (additive, L2)
- `lib/shared/widgets/list_row.dart` `ListRow` (`ListRowTrailing { chevron, value, toggle, radio, reward }`): Master geometry, typography, colors and identity (Master file key, set, per-trailing/state/language variant ids).
  Reuses `AppSwitch`, `SettingsChoiceMark` (radio mark), `PriceTag` (Reward) and `AssetAppIcon`.
- `lib/shared/tokens/list_row_tokens.dart` (Master numbers).
- Price Tag fix found here: Small pill text-side pad is 6 (not 8): `PriceTagTokens.iconFarPad`.
- Test `test/shared/widgets/list_row_test.dart` (6 cases, EN/FA).

## Not changed / open
- Label and detail line heights use the font's normal metrics, as Master does (`leading-normal`); not pinned.
- Chevron colour (On Surface/Variant) is carried from the existing row; Master does not state it.
- Switch toggle label reuses the row label for semantics.
- Migration of `SettingsRow`, `AccountMenuItem`, Device and Linked Account rows waits for the Settings lock to clear (OD-03 / separate PRs).
- Master Light values not captured.
