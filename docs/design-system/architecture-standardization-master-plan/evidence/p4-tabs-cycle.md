# P4 — Tabs (FAM-10) cycle

Figma access: read-only (`get_metadata`, `get_design_context`). Master `7P9rKyX2Qketzjwwah4peT`, Dark only.

## Master facts
- Tabs `19875:200`: Items=2|3|4|5 x EN|FA; EN `19875:104/119/140/167`, FA `21059:3375/3379/3384/3390`. Row 44px tall.
- Row: Surface Container/Base, padding 4, gap 2, radius 14, no border, no shadow.
- Tab Item `19875:44`: 36px, radius 10, padding 4; Selected fill Surface Container/Highest.
  Label 12: Selected SemiBold On Surface/Emphasis, Default Medium On Surface/Variant.
  EN line 14 with -4% tracking (Outfit); FA line 18, tracking 0 (KalamehFaNum). Optional 6px Badge Dot.

## Diff vs `AppSegmentedTabs` (legacy wireframe pill, provisional, file key 7PGTHT5/1:1644)
Pill radius 100 + 1px border + shadow, 14px label, 2 to 4 items only, icons and text badges, raw Colors/literals.
It is a different look, not a variant of Master Tabs.

## Change (additive)
- `AppSegmentedTabsStyle { legacy, master }` (default `legacy`, so call sites and goldens are unchanged).
- `master`: Master geometry/typography/colors, 2 to 5 items, Master identity (set, variant, `Items=n, Language=..`), status final.
- Test `test/tabs/app_segmented_tabs_master_test.dart` (8 cases: 44px row, 36px items, item width, identity).

## Parallels not migrated (separate Before/After PRs)
MissionGamesTabs (missions), ShopInventoryTabs (shop), SourceLegalTabs and private `_Tabs`/`_Tab` (legal), account_destinations use of `AppSegmentedTabs`. They are OD-03 appearance changes or locked files.

## Open items
- Badge Dot color is not read yet (SVG fill); master style ignores icons and text badges (not in Master Tab Item).
- Master Light values not captured.
- Master Selected description mentions a "gradient indicator" but the frames show a solid Highest fill: Figma inconsistency, treated as fill (candidate erratum).
- Legacy raw values (Colors.black, literals) remain in the legacy path until it is retired.
