# P4 — Switch (FAM-06) and Radio (FAM-05) cycle

Figma access: read-only (`get_metadata`, `get_screenshot`, `get_design_context`). Master `7P9rKyX2Qketzjwwah4peT`, captured in Dark only.

## Master facts
- Switch set `19875:27` (State x Disabled x Language): 48x28 track, 24px knob, Off = 1px `Outline/Base` ring, disabled 40%.
  Variant ids: EN `19875:23/26`, disabled `19907:58376/58379`, FA `21056:1636/1639/1641/1644`.
- Radio Button set `16481:4815`: EN `16481:4816/4984/4995/5006`, FA `21056:1149/1160/1171/1182`.
  Mark 24px, radius 10, 2px `Outline/Base` ring, Selected = `On Surface/Emphasis` fill with 5px inset; row 40px (8px padding + mark);
  hover fill `Surface Container/Base` radius 40.

## Change (additive, defaults unchanged)
- `AppSwitch`: Master identity (file key, set, variant, raw name, language), Off ring drawn as foreground decoration (not in layout, fades with the knob animation).
- `AppRadio`: new `AppRadioStyle { legacy, master }`, default `legacy`. `master` renders the Master row (visual 40px centered inside the 48dp hit area, so the tap target rule still holds) with Master identity.
- Tests: `test/fields/app_switch_test.dart` (+8 Master identity/geometry), `test/fields/app_radio_master_test.dart` (5).

## Parallels not migrated (OD-03 / locked)
SettingsChoiceMark, ShopSelectionMark, AccountToggleRow: locked player_profile/Shop files or appearance change; migrate in a separate Before/After PR.

## Open items
- Master Light values not captured; Switch Light/disabled paints stay provisional.
- Radio disabled visual (opacity .4) is inferred, no Master Disabled variant.
- Persian Master widths not comparable (no Persian sample text).

## Gates
DS analyze + tests, viewer 359, root analyze (1 pre-existing info in `mission_filter_button.dart`, not ours), architecture, sync --check: green. Full-suite "did not complete" entries in other agents' files pass in isolation (known concurrency flake).
