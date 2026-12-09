# P5 — Stat Tile and Verify Status (FAM-30, shared part) cycle

Figma access: read-only (`get_design_context`). Master `7P9rKyX2Qketzjwwah4peT`, Dark only.

## Master facts
- Stat Tile `21058:74563` (EN `19866:53972`, FA `21058:74554`): Surface Container/Base, radius 18, padding 10 vertical, gap 4, 118 wide;
  icon plate 28 circle (Container/Pink) with 14 glyph; value SemiBold 16 (EN line 20 tracking -0.64, FA line 24); label Regular 12 On Surface/Variant (EN 14, FA 18).
  Heights EN 90 / FA 98 (derived).
- Verify Status `20604:196` (Status x Language): EN Not verified `20604:176`, In review `20604:181`, Verified `20604:186`, Rejected `20604:191`;
  FA `21058:74530`, `21058:74534`, `21058:74538`, `21058:74542`. Pill radius 6, padding 8x4, gap 4, icon 14, SemiBold 12 (EN line 14 tracking -0.48, FA line 16).
  Ink + 10% container: warning FE9A00, primary 00A6F4, success 00C951, error FF2056. FA mirrors (icon at the end).

## Diff vs code
- Stat: `AccountMenuStat`, `_Stat` (account menu, installed game), `StudioStat`, `ProfileInviteStats` are local rebuilds; player_profile is locked (Settings phase-08), games is modified by another agent.
- Verify: `AccountStatus`, `AccountMenuStatusView` (locked), shop `_VerificationStatus` (shop modified by others), L1 `AppStatusChip` (different tones/ids).

## Change (additive, L2)
- `lib/shared/tokens/stat_verify_tokens.dart`, `lib/shared/widgets/stat_tile.dart` (`StatTile`), `lib/shared/widgets/verify_status.dart` (`VerifyStatus`), Master identity.
- `test/shared/widgets/stat_verify_test.dart`: 10 cases (stat tile EN/FA size + identity; 4 statuses x EN/FA height + identity).

## Not changed / open
- Icons: the registry has no hourglass, shield-check, info or cancel glyph; the nearest registered ones are used (warning, timer, verified, close). Needs designer/owner icon decision (do not invent ids).
- The four status hues are Master values held in the L2 token file (no skin role exists for Status/* or Palette/Primary).
- Not done in FAM-30: Achievement Row, Camera View, ID Card (Local, inside locked player_profile). Migration of existing stats/status widgets waits for the locks.
- Stat Tile plate colour reuses Home total plate roles; Master plate is Container/Pink. FA typography is the Vazirmatn fallback (R-003). Light not captured.
