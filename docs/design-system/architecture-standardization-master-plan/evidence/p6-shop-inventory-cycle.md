# P6 W2 row 16: Inventory Item (D-421)

Date: 2026-12-08. Figma access was read-only (`get_metadata`,
`get_design_context`, `get_screenshot`, `get_variable_defs`). Master set:
Inventory Item `20366:802` (Item × Status × Language; EN rows 104, FA 110).
Variants read in full: Prize Active `20366:158`, Prize On the way
`20366:130`, Prize Used `20366:214`, Voucher Expired `20366:410`.

## What changed

1. **L1 skin:** the Master Status/* roles (Success, Warning and Error, each
   with its Container) come from the read-only snapshot
   `docs/snapshots/2026-12-08_master-status-roles`, which
   `tool/tokens/generate_skins.cjs` appends after the existing roles. The
   existing roles and the test-skin colours do not move. Dark values apply to
   both modes; the Light twin is pending, as in D-398.
2. **L1 `BadgeTone`:** new tones, valid with Tonal only:

   | Tone | Fill | Ink | Master status |
   |---|---|---|---|
   | primary | Palette/Primary Container | Palette/Primary | On the way |
   | success | Status/Success Container | Status/Success | Active, Activated |
   | warning | Status/Warning Container | Status/Warning | Expiring |
   | error | Status/Error Container | Status/Error | Expired |
   | neutral | Surface Container/High | On Surface/Variant | Used |

3. **`ShopOwnedItemCard`** (shop Local) follows the Master row:
   - Padding 16, radius 16, gap 12.
   - Tile 56 (radius 14, icon 28): the colour comes from the new
     `ShopOwnedItemKind`, and the monochrome glyph is tinted with that kind's
     On Container role. A prize image fills the Tile.
   - Content (gap 6): title 16/20, meta 14/18, then the status row (badge,
     plus an optional note 12/14).
   - Chevron 20, only when the row opens a detail.
   - Used and Expired dim the title.
   - The dashed ticket cut and the trailing status column are removed.
   - The status badge is the L1 `AppBadge` large tonal.
4. **Caller:** the physical inventory maps `used` items to Used and the item
   kind to `ShopOwnedItemKind`. The status label stays the server text.
5. Geometry lives in `ShopInventoryItemTokens`
   (`lib/shared/tokens/shop_card_tokens.dart`).

## Not changed

- The badge glyph stays the supplied physical-flow status artwork (D-188).
  The Master glyphs could not be identified by name from the read-only tools,
  and no glyph is guessed.
- Master's Used glyph (a double check) has no export here, so Used shows its
  label only.
- The note is optional; the inventory API sends none today, so no note shows.

## Visible effect (severity high)

- The rows change from a 68 ticket to the 104 Master row with a coloured
  tile, tonal status badge and chevron.
- Inventory lists are taller (row step 78 → 114).

## Evidence

`p6-shop-inventory-before-after/` holds Before and After for EN and FA
(Dark, DPR 1), from `test/features/shop/p6_shop_inventory_capture_test.dart`.

Tests updated:
- `shop_physical_screens_test`: row size 370×104, row step 114.
- `app_badge_tone_test`: the five new tones.
- Viewer `viewer_shell_test`: 30 + 24 badges (the Badge browser shows every
  tone at three sizes).
