# P5 — Details Card, Receipt Card and Bottom CTA (FAM-18) cycle

Figma access: read-only (`get_metadata`, `get_design_context`). Master `7P9rKyX2Qketzjwwah4peT`, Dark only.

## Master facts
- Details Card `20207:2683` (FIG-045): Surface Base|Bright x EN|FA; Base EN `20207:2600`, Bright EN `20207:2623`, Base FA `21056:56`, Bright FA `21056:144`. 370x256.
- Receipt Card `20278:86` (FIG-106): Base EN `20278:87`, Bright EN `20278:175`, Base FA `21058:72962`, Bright FA `21058:73056`. 370x278 (FA 280).
- Card: radius 16, padding 12, gap 12; Base = Surface Container/Base, Bright = Surface Container/High. Rows block padding 8, gap 12, up to 6 rows.
- Row: label Medium 12 On Surface/Variant (EN tracking -0.48, line 14 / FA line 16, tracking 0); value SemiBold 14 On Surface/Emphasis (FA 16),
  optional "· note" (SemiBold 14), unit Medium 14 On Surface/Base; value cell padding 4; rows 5 and 6 have no note.
- Footer: label + price tags (Small Pill, gap 6) separated by an "or" (Regular 14 On Surface/Muted); cut line is a 0-height dashed line. Details footer is 24 tall.
- Receipt: footer group = cut line + gap 12 + 46px footer (FA 48) and two 16px notches at -20 on both sides; notch fill is the background behind the card
  (Base -> Surface/Base screen, Bright -> Surface Container/Base sheet). Price row can hold Coins, Points, Rial.
- Bottom CTA `21056:320` (FIG-046): EN `19856:37751`, FA `21056:291`, 402 wide, padding 16, gap 12; secondary (Surface Container/High fill button) keeps its width,
  primary (Rose/500) fills. FA mirrors the pair.

## Diff vs code
- `AppKeyValueRow` and `AppStickyActionBar` (L1) are legacy provisional components (legacy file key, tracking and sizes differ from Master).
  `app_key_value_row.dart` is also being modified by another agent now, so the plan's "DetailsCard on AppKeyValueRow" was not followed (rows use Master typography directly).
- `ShopReceipt`/`ShopReceiptPaper` (feature) is the paper receipt machine, a different visual from Master Receipt Card; its files are modified by another agent.

## Change (additive, L2)
- `lib/shared/widgets/details_card.dart`: `DetailsCard`, `ReceiptCard` (`DetailsCardSurface`, `DetailsCardRow`), Master geometry, typography, colors and identity (Master file key, set, per surface/language id).
- `lib/shared/widgets/bottom_cta.dart`: `BottomCta` (callers pass the buttons).
- `lib/shared/tokens/details_card_tokens.dart`.
- Test `test/shared/widgets/details_card_test.dart` (EN/FA heights 256 / 278 / 280, identity, start padding, notch card, CTA order and widths).

## Not changed / open
- Dash pattern/colour of the cut line: the SVG asset was not downloaded, so dash 4/4 and Outline/Variant are visual estimates.
- Receipt notch fill uses the skin roles Surface/Base or Surface Container/Base; a card used on any other background needs a caller override later.
- FA footer order puts price tags at the start; the "or" word is caller-supplied (localized).
- Master Light values not captured.
- Migration of `ShopReceipt`/`MissionReceipt`, `SettingsActions` and `IdentityActionFooter` to these widgets is OD-03 Before/After work after the Shop and Settings locks clear.
