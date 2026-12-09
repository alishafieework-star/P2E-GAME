# P6 W2 row 17: Payment Method (D-422)

Date: 2026-12-08. Figma access was read-only (`get_metadata`,
`get_design_context`, `get_screenshot`, `get_variable_defs`). Master set:
Payment Method `19862:43237`. Variants read: Selected `19859:43659`, Default
`19862:43222`.

## Already matching Master

- Padding 10, gap 12, radius 16.
- Icon frame 48 (radius 10, glyph 20).
- 2 gradient border when selected.
- Radio slot 48 (L1 `AppRadioMark`).
- Limit block: padding 12, gap 8, 8 track with the purple → cyan → emerald
  fill.

## What changed

1. Popular badge: `BadgeTone.primary` (Palette/Primary on Primary Container,
   added by D-421) instead of cyan.
2. The title row is content-sized and the subtitle row is 24 (Master Subtitle
   and Balance rows). The row height stays 68.
3. Limit amount: the spent part is the Master emphasis number (new optional
   `limitEmphasis`, passed by Buy Coins); the rest uses On Surface/Base.
4. Limit track background: Surface Container/Highest (was High).

## Not changed

- The Master Cut Line is dashed, but its asset request returned 202 with no
  content, so the dash pattern is unknown and the solid separator stays.
  No pattern is guessed.
- The MCI badge has no Master instance (Master shows only Popular). It keeps
  `BadgeTone.emerald`.
- The Master Balance row is a separate line ("Balance:" + amount). The app
  still sends one localized subtitle with the amount emphasized; splitting it
  would change l10n.

## Visible effect (severity low)

- Popular turns blue on a dark tint; the limit amount and track colours change.
- No size change.

## Evidence

`p6-shop-payment-before-after/` holds Before and After for EN and FA (Dark,
DPR 1), from `test/features/shop/p6_shop_payment_capture_test.dart`.
