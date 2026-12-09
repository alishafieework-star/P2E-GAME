# P4 — Navigator Bar (FAM-15) cycle

Figma access: read-only (`get_metadata`, `get_design_context`). Master `7P9rKyX2Qketzjwwah4peT`, Dark only.

## Master facts
- Navigator Bar Container `18422:11475` (Theme Home|Mission|Games|Social|Store x EN|FA): 402x68, Surface Container/Base, 6px side padding.
  EN ids `18422:11474`, `18882:16798/16840/16882/16924`; FA `21033:127242/248/254/260/266`.
- Vertical Navigation Item `18422:11155` (Default|Hover|Active x EN|FA): 80x68, label 12 SemiBold (EN line 14 / FA line 18, FA tracking 0),
  badge label 10 SemiBold (EN line 12 / FA line 14, FA tracking 0). Ids EN `18422:11156/11167/11154`, FA `21032:114310/319/328`.
  Badge anchors to the opposite edge in FA (mirrors).
- The selected tab picks the bar Theme.

## Diff vs code
Geometry matched. Persian text kept EN tracking and EN line heights. Identity used the legacy file key and a single "Theme=Dark" variant for every selection.

## Change
- `NavigationItemSpec.textStyle(persian: true)`: label line 18, badge line 14, tracking 0.
- Bar identity (Dark, 5 destinations): Master file key, set, per-selected-destination variant id (EN/FA), `Theme=X, Language=..`.
- Item identity (Dark): Master file key and Default/Active ids (EN/FA).
- Test `test/navigation/navigation_master_test.dart` (10 cases).
- FA navigator goldens (3 sheets) regenerated, verified twice without update (Windows, pending review D-047).

## Deliberate deviation (needs owner decision)
Master FA keeps the 16px label frame and the 68px bar while the 18px Persian line overflows the frame. The repo's own boundary test
(`navigation_boundary_test`, "text must fit its frame") forbids that, so the FA frame grows and the FA bar is 71px (EN 68px).
Layout code was left at HEAD. Options: accept 71px, or allow the overflow (changes the no-clipping guarantee).

## Open items
- Hover variants are not mapped to identity (code has no separate Hover state).
- Light bar/item keep legacy identity (Master Light not captured).
- Destination order is assumed to match Master (Home, Mission, Games, Social, Store) when five destinations are provided.
