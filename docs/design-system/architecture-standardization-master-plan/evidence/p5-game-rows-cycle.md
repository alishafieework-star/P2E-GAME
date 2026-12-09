# P5 — Game rows (FAM-23) cycle

Figma access: read-only (`get_design_context`, `get_metadata`). Master `7P9rKyX2Qketzjwwah4peT`, Dark only.

## Master facts: Game List Row `19914:397` (State x Language)
- Variant ids EN/FA: Downloading `19914:274`/`21059:2`, Waiting `19914:300`/`21059:38`, Update `19914:325`/`21059:73`,
  Installed `19914:351`/`21059:107`, Bookmarked `19914:375`/`21059:141`.
- Row 370 wide: Surface Container/Base, radius 20, padding 12, gap 14; icon 48 radius 10; heights EN 86 (Downloading) / 78 (others),
  FA 90 (Downloading) / 78. Non-downloading content has a 54 floor; FA details divider line is 22.
- Info: name Title-Medium 20/26 (EN tracking -0.8), meta Label-Small 14/18 On Surface/Base "Studio . genre . rating star . size (R)";
  gap 6 (Downloading), FA 4 and EN 0 otherwise; Downloading adds a 6px brand-gradient Progress Bar.
- Action group: Downloading = Pause (32 tonal) + Cancel; Waiting = Queued badge (palette primary container, timer icon 14) + Cancel;
  Update/Installed = Small tonal button ("Update"/"Open"); Bookmarked = Remove-bookmark icon + chevron 20. FA mirrors the whole row.

## Diff vs code
- `DownloadGameRow` (games) has Downloading/Update/Installed only, uses legacy ids `23115:*` and the legacy games file key; no Waiting or Bookmarked.
- `ProfileGameRow`, `PlayerHubInstalledGame`, Apps `_AppRow` are separate local rebuilds (player_profile is locked by Settings phase-08).
- `GameInfoRow` is the L2 info block used by cards; it stays (modified by another agent now).
- `download_game_row.dart` and `game_info_row.dart` are modified by other agents, so they were not edited.

## Change (additive, L2)
- `lib/shared/tokens/game_list_row_tokens.dart`, `lib/shared/widgets/game_list_row.dart`: `GameListRow` with all five states,
  Master identity (file key, set, per state/language id), children `AppButton`, `AppIconButton`, `AppProgressBar` (brand tone), `AppBadge`, `AssetAppIcon`.
- `test/shared/widgets/game_list_row_test.dart`: 12 cases (5 states x EN/FA identity and height, icon on the start side).

## Not changed / open
- Queued badge uses `AppBadge` tonal small; Master colours (palette primary container, 10% blue) have no skin role, so no override was registered. Appearance diff low.
- Icon buttons are `AppIconButton` small; Master is 32x32 (size not measured against AppIconButton small).
- FA typography uses the Vazirmatn fallback (R-003); Master uses KalamehFaNum.
- Meta separators are plain " . " text (Master 4px gaps); star keeps its original paint.
- Migration of `DownloadGameRow`, profile rows and Apps rows to `GameListRow` waits for the games/player_profile locks (Expand-Contract).
- Light not captured.
