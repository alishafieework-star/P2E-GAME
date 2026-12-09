# P6 W2 rows 11 + 15: Shop Card (D-419, D-420)

Date: 2026-12-08. Figma access was read-only (`get_metadata`,
`get_design_context`, `get_screenshot`). Master nodes: Shop Card `20122:322`,
Coin Pack `20122:156`, MCI Pack `20122:224`.

## What changed (`ShopPackCard`, inline Coin and MCI/data)

1. Framed image, not full-bleed: inset 6, radius 10, height 80 on
   Surface Container/High. The `+T` badge sits 8 from the top-end corner.
2. Master gaps: 8 above the info, 8 before the CTA, CTA inset 6. Info inline
   padding is 10. The MCI header has a 2 gap and a 16 details row.
3. The cash price row has no icon (the Rial icon leaves this card).
4. The inline Pack Value amount uses Number Medium 14/18.
5. The progress label pill uses Overlay/Black-50.
6. Geometry lives in hand-maintained `lib/shared/tokens/shop_card_tokens.dart`.
   The generated `ShopMetrics` are unchanged, because every Shop widget uses them.

## Measured result (EN, DPR 1)

| Card | Before | After |
|---|---|---|
| Inline Coin with CTA | 180×282 | 180×274 (Pack Value top 101, Pack Price top 157) |
| MCI with two price rows and CTA | 180×260 | 180×278 |
| MCI points-only with CTA | 180×236 | 180×254 |
| MCI in progress | 180×256 | 180×274 |
| Stacked Coin | 116×288 | unchanged |

## Not changed

- The CTA stays the L1 `AppButton` small (36). Master draws a 32 custom
  gradient button. ADR-DS-07 forbids rebuilding Button inside a composite:
  erratum E-154.
- The stacked Coin card is a server-selected revision variant (D-186/D-187)
  with no Master variant.
- No "Package" label on the MCI header: there is no ARB key, and l10n stays
  unchanged.
- No backdrop blur on the progress pill (D-129).
- `ShopPhysicalPrizeCard` and `ShopCategoryCard`: see the next section.

## Visible effect (severity high, as the reaudit row predicted)

- The image becomes a rounded framed tile inside the card.
- The cash row loses its icon; MCI cards gain 18 in height, the inline Coin
  card loses 8.
- Pages with Shop Cards move their content below the cards (Coin Packs payment
  note 1114 → 1090; MCI rewards pass 768 → 786).

## Evidence

`p6-shop-card-before-after/` holds Before and After for EN and FA (Dark,
DPR 1), from `test/features/shop/p6_shop_card_capture_test.dart`. The coin
artwork shows only in the FA capture: the EN capture runs first and the
raster is not decoded yet. Both Before and After share that limit.

Tests whose geometry moved to the Master values: `promo_source_capture_test`,
`hub_component_comparison_test`, `shop_revision_test`,
`shop_source_page_capture_test`, `_fidelity_capture_test`.

## Physical Prize and Voucher (D-420)

Master read-only: Physical Prize `20122:87`, Voucher `20122:292`. Same
anatomy as the MCI Pack.

1. New optional `kindLabel`: the Master "Prize" label above the title, with
   a 2 gap. Shop and Physical Prizes pass the existing `shopPhysicalPrize`
   string. Vouchers show no label: there is no ARB key, and l10n stays
   unchanged.
2. A 2 gap between title and details.
3. The "or" row and the Rial icon on the cash row leave the card.
   `alternativeLabel` is removed from `ShopPhysicalPrizeCard`; receipts and
   price lines keep theirs.
4. The progress is the Master Shop Card strip: `_DataProgress` moved to the
   shop-local `ShopCardProgress`, used by both cards, instead of the L1
   Progress Bar with a label above.

| Card | Before | After |
|---|---|---|
| Prize with balance and CTA | 180×294 | 180×292 |
| Prize in progress | 180×286 | 180×304 |
| Points-only (Voucher) | 180×252 | 180×268 |

Master with a 32 CTA would be 288 for the first card; the 4 difference is
the 36 CTA (E-154). The strip also stays 36, like the MCI card.

`ShopCategoryCard` has no Master equivalent: the Shop Card set has only
Physical Prize, Coin Pack, MCI Pack and Voucher. Designer request R-140; the
layout is unchanged.

Evidence: `p6-shop-prize-before-after/` (EN and FA, Dark, DPR 1), from
`test/features/shop/p6_shop_prize_capture_test.dart`. Images are precached,
so the artwork shows in both locales.
