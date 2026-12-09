# P6 W2 row 19: Price Tag / Icon (D-407)

Date: 2026-12-07. Figma access was read-only: `get_metadata`, `get_design_context` and
`get_variable_defs` on Master `7P9rKyX2Qketzjwwah4peT`, set `Price Tag / Icon` `20078:314`.

## What Master shows

- Types: Points (crown), Coins (poker chip), Token, Level (medal) and Rial (payments).
- Sizes: Small 16, Medium 20, Large 24 and X-Large 48.
- Each variant is a round plate in a Container role, holding a Fill glyph in the
  matching On Container role.
- Glyph frame per size: 14 / 18 / 20 / 42.

| Type | Plate | Glyph |
|---|---|---|
| Points | Container/Pink `#eeb0c6` | On Container/Pink `#83244d` |
| Coins | Container/Emerald `#a1f2dc` | On Container/Emerald `#005143` |
| Token | Container/Cyan `#c0f0ff` | On Container/Cyan `#004a74` |
| Level | Container/Purple `#d0c4e8` | On Container/Purple `#604598` |
| Rial | Container/Teal `#d3f7ff` | On Container/Teal `#014f5a` |

## Changes

1. **Skin roles.** On Container/Purple and On Container/Teal are appended
   (`docs/snapshots/2026-12-07_master-price-tag-roles/`). There are now 46 roles.
   - The four Container values equal the existing `Countainer/*` roles (E-001), so they
     are reused, not duplicated.
2. **New L2 `PriceTagIcon`** in `lib/shared/widgets/price_tag_icon.dart`. Its tokens are
   `PriceTagIconTokens` in `price_tag_tokens.dart`.
   - Points and Coins use the registry `crown` and `poker_chip` Fill glyphs. These are the
     same 24-grid geometry as Master.
   - Token, Level and Rial are not in the 104-icon registry. They use the original Master
     X-Large exports in `assets/images/price_tag/` (see `provenance.json`). These are
     monochrome and tinted (D-023).
   - It is artwork, so the control that uses it owns identity. `sourceNodeId` names the
     Master symbol.
3. **`PriceTag`** renders `PriceTagIcon`.
   - The Coins icon changes from the HTML coin drawing to the Master poker chip.
   - The Points crown changes from Primary/Pink to On Container/Pink.
4. **Shop.**
   - All 18 `ShopMoneyIcon` uses now render `PriceTagIcon` Small.
   - Cash becomes the Master Rial, so the plate changes from Mint to Teal.
   - Price glyphs change from 12 to 14.
5. **Deleted:** `ShopMoneyIcon` and `HtmlCoinMark`, both at zero uses. The registry marks
   them `present: false`.

Tests are in `test/shared/widgets/price_tag_icon_test.dart`. They cover all 20 variants:
plate size, plate and glyph roles, glyph and node id. They also check that `PriceTag`
maps to the right icon.

Evidence is in `p6-price-tag-icon-before-after/`, as
`p6-price-tag-icon-{before,after}-{en,fa}.png`. Each image shows the Shop icons at 1× and
4×, then Price Tag Small, Medium and Large. All are Dark, DPR 1.

Severity: low. The 16px icons on Shop prices, receipts and Price Tags change colour and
glyph size.

## Left for later

- **Rewards Pass card:** the points crown has no plate role. This belongs to the W2 Shop
  Card row.
- **Missions receipt:** the cash plate (`ShopPaints.badgeMint` + `CashCurrencyGlyph`)
  should become `PriceTagIcon(rial)` in a Missions PR.
- **P7:**
  - `ShopSourceArtwork.currencyToken` / `points` and `CashCurrencyGlyph` have fewer users;
    check whether they can be removed.
  - Add the Token, Level and Rial glyphs to the icon registry at the next snapshot.

## Unchanged

Navigation, motion, server data, l10n and Light design (no Light twin was synthesized).
