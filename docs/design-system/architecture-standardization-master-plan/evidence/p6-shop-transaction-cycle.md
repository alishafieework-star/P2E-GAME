# P6 W2 row 18: Transaction Card (D-423)

Date: 2026-12-08. Figma access was read-only (`get_metadata`,
`get_design_context`). Master set: Transaction Card `18994:23130`. Variants
read: Default `18927:9423`, Packages `19004:19481`.

## Already matching Master

- Padding 8, gap 12, radius 16.
- Pack Icon 52 (radius 12).
- Title row 26 ("Buy" in base, the value in emphasis); description row 20.
- Status column 120, with a dashed divider and 14 notches.
- With one price and one status the frame is 370×68, as in Master.

## What changed

1. The payment status is the L1 `AppBadge` large tonal: the success / error
   tone from D-421, with the supplied status artwork. The local
   `_TransactionStatus` is deleted (ADR-DS-07).
2. A cash price has no icon (Master Cash Price row). `amountIcon` is nullable;
   History passes none for cash.
3. The points icon is Price Tag / Icon Medium (20), not 16.

## Not changed

- The description stays one localized string ("28 Sep 18:26"). Master styles
  day, month and time separately; splitting them would change l10n.
- In Master, Success is a detached 20-high frame and Failed is a 22-high Large
  Badge (E-155). Both now use the L1 Large Badge, so Success is 2 taller than
  the Master frame.

## Visible effect (severity low)

- The cash row loses the Rial icon; the points crown grows to 20.
- The status badges take the L1 padding and tones.
- The card stays 68 high.

## Evidence

`p6-shop-transaction-before-after/` holds Before and After for EN and FA
(Dark, DPR 1), from `test/features/shop/p6_shop_transaction_capture_test.dart`.
