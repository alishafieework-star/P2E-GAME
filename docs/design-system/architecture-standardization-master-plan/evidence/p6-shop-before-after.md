# P6 shop — ShopGradientButton -> AppButton `tone: gradient` (OD-03 Before/After)

Figma access: read-only (`get_screenshot`, `get_variable_defs` on Master `7P9rKyX2Qketzjwwah4peT`, nodes `19889:53881` EN / `21032:103992` FA, Dark).
Captures (Dark, EN/FA, 402 wide): `evidence/p6-shop-before-after/p6-shop-{before,after}-{en,fa}.png`, from `test/features/shop/shop_gradient_capture_test.dart`
(`--dart-define=P6_STATE=after` for After).

## Master Button=Gradient
Small/Medium Fill only. Fill `Gradient/Brand` (#00A6F4 -> #8A38F5 at 50% -> #FF2056), label Alpha/White, Button-Small 14/18. Painted physically left to right in EN and FA.

## Change
- L1: new `AppButtonTone.gradient` (Filled, not Large; assert). Transparent Material fill + `ButtonStyle.backgroundBuilder` with `ProgressBrandTokens` colours; disabled falls back to the disabled look; no hover tint. Test `app_button_tone_gradient_test.dart`.
- Five call sites now use `AppButton(family: fill, tone: gradient)` at the **Master heights** (owner accepted 2026-12-07): Small 36, Medium 46.
  Sites: pack CTA, data-pack CTA, physical prize CTA, rewards pass CTA, physical Confirm (inside its existing `ShopFrame` identity).
- `ShopGradientButton` and `ShopGradientButtonSize` are deleted (usage was zero).

## Before / After per site
| Site | Before | After |
|---|---|---|
| Pack CTA (`ShopGradient.coin`) | blue -> teal, 32 high | Brand gradient (blue -> purple -> rose), 36 high |
| Data-pack CTA (`data`) | Brand gradient, 32 | Brand gradient, 36 (same paint) |
| Prize CTA (`prize`) | blue -> purple, 32 | Brand gradient, 36 |
| Rewards pass CTA (`rewards`) | purple -> blue -> teal, 40 | Brand gradient, 46 |
| Physical Confirm (`physicalConfirm`) | Brand gradient, 36 | Brand gradient, 36 |
Other differences: label uses AppButton Button-Small (Outfit/Vazirmatn 14/18, white) instead of ShopText; radius from the Master Small/Medium spec; press scale is the shared Button press; FA gradient direction is now physical (was mirrored).

## Layout effects of the Master heights
- Cards size to content: data/coin pack cards with a CTA grow 232->236 and 278->282; prize card 290->294; rewards pass card 282->288; Shop page offsets shift by +4 per row (+12 on the shop page). Progress-variant data cards are unchanged (232/256).
- Updated on purpose: `promo_source_capture_test`, `hub_component_comparison_test`, `_fidelity_capture_test`, `shop_revision_test`, `shop_source_page_capture_test` (expected sizes only).

## Remaining notes
1. Three gradients disappear (medium): coin, prize and rewards have no Master source and now use Gradient/Brand.
2. Light not captured (Master Dark only; E-100).

## Gates
`dart format` clean; `flutter analyze` (shop, shared, buttons) clean; `flutter test test/features/shop` 111 pass (5 files with size expectations updated); DS `--exclude-tags golden` 655 pass, golden readiness 69 pass;
viewer 359 pass (`--concurrency=2`; the default parallel run showed load-related "did not complete" in unrelated navigation/app-bar browser tests, each passing alone);
`check_architecture` and `sync_agent_files --check` pass. Component spec/Gallery do not yet list Gradient (registry regeneration not run).
