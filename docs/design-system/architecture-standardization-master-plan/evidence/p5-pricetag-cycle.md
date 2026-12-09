# P5 — Price Tag (FAM-11) cycle

Figma access: read-only (`get_metadata`, `get_design_context`). Master `7P9rKyX2Qketzjwwah4peT`, Dark only.

## Master facts
- Price Tag / Points `20078:366`: Type Token|Points|Coins|Rial x Size Small|Medium|Large x Style Pill|Plain|Glass x EN|FA (72 variants).
- Medium Points Pill: EN `20288:91870`, FA `21033:63`; Plain EN `20288:91879`; Glass EN `21050:101`; Rial Pill EN `20288:91999`.
- Pill: Surface Container/Highest, radius 14 (Medium), padding 4 vertical, icon side 4 / text side 8 (Rial 8/8, no icon), gap 4, amount-unit gap 2.
  Heights Pill 24/28/32, Plain 16/20/24, Glass 26/30/34 (1px Overlay/White-14 border, Overlay/Black-50, blur 5); Rial 22/26/28 pill.
- Text: amount SemiBold On Surface/Emphasis, unit Medium (Plain: Regular) On Surface/Base. EN 12/14/16 (lines 14/18/20), FA Medium 16 line 18, tracking 0.
- Icon plate (`20078:314`): Points Container/Pink + crown, Coins Container/Emerald, Token Container/Cyan, Rial Container/Teal; 16/20/24/48.
- FA order: unit, amount, icon (visual left to right); a directional Row `[icon, amount, unit]` reproduces it.

## Diff vs code
`RewardPill` (auth entry, legacy key, Surface Container/Base, 3 text parts) and `RewardBadge` (Home tokens, pill/overlay/step/total) approximate the Points Pill/Glass; no Coins/Rial/Plain type; identity used legacy file key without set id.

## Change (additive, L2)
- `lib/shared/widgets/price_tag.dart` `PriceTag` (Type points|coins|rial, Size, Style): Master geometry/typography/colors/identity (Master file key, set `20078:366`, known Medium variant ids; others null, never guessed).
- `lib/shared/tokens/price_tag_tokens.dart`: Master numbers (hand-maintained, no L2 generator yet).
- `HtmlCoinMark(dimension:)` optional size (default unchanged) so Coins uses the existing coin glyph.
- Test `test/shared/widgets/price_tag_test.dart` (7 cases: heights for 3 sizes x 3 styles, EN/FA, Rial, Coins, identity).

## Not changed / open
- Token and Level types: no glyph in the icon registry (not fabricated); Coins uses the HTML coin glyph, not the Master chip glyph.
- FA Small/Large font sizes are extended by +2 (only FA Medium read).
- Glass Light uses the Home overlay scrim paint (Master Light not captured).
- Call-site migration (RewardPill, RewardBadge, LeaderboardPointsTag, MissionRewardRow, ShopPriceLine, _CoinTag, ShopMoneyIcon) is OD-03 Before/After work.
