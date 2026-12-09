# P2 progress — layered tokens (2026-12-06)

Rule: values unchanged; only paths, names and exports move (Expand-Contract, one file per step).

## Done (group 1, no locked consumers)
| File | From | To | Consumers |
|---|---|---|---|
| `games_tour_motion.g.dart` | DS tokens/generated | `lib/features/tour/src/presentation/tokens/generated/` | 1 |
| `mission_tours.g.dart` | DS tokens/generated | same | 6 lib + 1 test |

Generators `generate_games_tour_motion.cjs` and `generate_mission_tours.cjs` write to the new path. The barrel export was removed.
R-DS-02: 17 → 15 (baseline lowered). R-DS-01 unchanged (18). All gates green.

## Blocked by locked Settings/player_profile work (D-376)
Users of each token file (locked users in brackets), from `p2scan`:
`settings_profile_instances` 97 (79), `settings_account_artwork` 79 (53), `settings_account_instances` 66 (54),
`account_menu` 35 (20), `player_profile` 8 (5), `settings_menu_item` 4 (2), `settings_face_guide` 2 (1).
Move them after the Settings agent commits.

## Not done yet
- `home_tokens` (46 users, 1 locked): group 1, can move now with a codemod; waits for approval of target path.
- Group 2 splits (shop_components, html_journey, games_components, game_details, mission_components, mission_motion, auth_entry, adaptive, collection): needs per-family design of `components/<family>` tokens. They produce the 18 R-DS-01 imports.
- Semantic tokens from the Master Theme collection and R-TOK-01 headers need Variables, which need Plugin API authorization.

## Update — home_tokens moved (owner approved)
`home_tokens.g.dart` → `lib/shared/tokens/generated/` (L2: used by games, home, missions, onboarding, shared and app, so not single-feature). Generator `generate_home.cjs` writes there and imports the DS barrel. DS export removed; 46 files got an explicit import.
One import line was added to the locked file `lib/features/player_profile/src/presentation/widgets/player_hub_widgets.dart` (no other change); it would not compile otherwise. R-DS-02: 15 → 14.
Gates: analyze (3 packages), tests root 2144 / DS 626 / viewer 38, 29/29 generators, architecture, registry, sync.

## Update — group 2 step 1: games_components (Switch, Progress, Search field, Filter chip, Bookmark badge)
`generate_games_components.cjs` now also emits `packages/design_system/lib/src/tokens/generated/components/control_tokens.g.dart`
(spec-driven; same source values; domain-free names `SwitchTokens`, `ProgressBarTokens`, `SearchFieldTokens`, `FilterChipTokens`, `BookmarkBadgeTokens`; R-TOK-01 header).
Five L1 components switched to it (53 member references). `GamesComponent*` stays for the feature consumers (Expand phase; Contract after features migrate).
R-DS-01 rule: imports under `generated/components/` count as L1 component tokens. R-DS-01: 18 → 13. Remaining: app_button (2), checkbox, otp_field, app_text_field (2), app_sheet (2), app_filter_sheet (3), app_dialog, search_field→game_details.
Gates green: analyze x3, tests root 2145 / DS 626 (incl. goldens, no diff) / viewer 38, 29/29 generators, architecture, registry.

## Group 2, step 2: html_journey -> L1 interaction_tokens

- `tool/tokens/generate_html_journey.dart` now also emits `packages/design_system/lib/src/tokens/generated/components/interaction_tokens.g.dart` (header Source/Snapshot/Layer). Classes: `ControlCurves`, `ButtonStateTokens`, `CheckboxTokens`, `SheetTokens`. Values are read from the same journey.json; none changed.
- `app_button`, `app_checkbox`, `app_otp_field`, `app_sheet` no longer import `html_journey_tokens.g.dart` (53 references moved). `HtmlJourneyTokens` stays for features and `page_motion`.
- R-DS-01 13 -> 9 (baseline lowered). R-DS-02 14, R-ID-01 451 unchanged.
- Gates: analyze DS and viewer clean, tests root 2145 / DS 626 / viewer 38, generators 29/29, architecture, registry, sync green.
- Note: root analyze reports one info (`use_key_in_widget_constructors`) in `lib/features/missions/.../mission_filter_button.dart`, a file this work did not touch.
- Remaining R-DS-01 (9): app_text_field (auth_entry, shop_components), app_sheet (shop_components), app_filter_sheet (mission_components, mission_motion, shop_components), app_dialog (mission_motion), app_search_field (game_details), app_button (app_button_spec).

## Group 2, step 3: mission_motion / mission_components -> L1

- `generate_mission_motion.dart` also emits `components/dialog_tokens.g.dart` (`DialogTokens`); `generate_mission_components.cjs` also emits `components/filter_sheet_tokens.g.dart` (`FilterSheetTokens`). Values identical, `MissionMotion`/`MissionMetrics`/`MissionText` stay for features.
- `app_dialog` and `app_filter_sheet` no longer import `mission_*` tokens. R-DS-01 9 -> 6 (baseline lowered).
- Remaining R-DS-01 (6): app_text_field (auth_entry, shop_components), app_sheet (shop_components), app_filter_sheet (shop_components), app_search_field (game_details), app_button (app_button_spec).

## Group 2, step 4: shop_components -> L1 modal_field_tokens

- `tool/tokens/generate_shop_components.cjs` also emits `components/modal_field_tokens.g.dart`: `ControlRoles`, `BoxedFieldTokens`, `ModalSheetTokens`. Values identical; `Shop*` stays for features. Note: this generator ignores `--check` (it rewrites), so its `--check` pass in `run_checks.cjs` is not a real comparison (pre-existing).
- `app_text_field`, `app_sheet`, `app_filter_sheet` no longer import `shop_components_tokens`.
- Remaining R-DS-01: app_text_field (auth_entry), app_search_field (game_details), app_button (app_button_spec).

## Group 2, step 5: auth_entry, game_details, app_button_spec -> R-DS-01 = 0

- `generate_auth_entry.cjs` also emits `components/phone_field_tokens.g.dart` (`PhoneFieldTokens`); `generate_game_details.cjs` also emits `components/search_results_tokens.g.dart` (`SearchResultsTokens`). Values identical; `AuthEntry*`/`GameDetails*` stay for features.
- `app_text_field` and `app_search_field` rewired.
- `app_button_spec.g.dart` is the component's own generated Inspector spec, not a feature token: `registry_lib.dart` now lists it in `l1ComponentTokenFiles` (test added).
- R-DS-01 = 0. Remaining P2 items: R-DS-02 = 14 (feature tokens still exported from the barrel; blocked on feature migration + D-376), group-1 Settings files (locked), R-TOK-01 (30 files without header), semantic tokens (needs owner authorization for Plugin API read).

## R-TOK-01 headers (23 of 30)

- Added `// Source:`, `// Snapshot:` and `// Layer:` to the header literal of 17 generators (adaptive, app_bars, auth_entry x2, badges, fields, games_components, games_tour_motion, home x2, mission_components, mission_motion, mission_tours, navigation, readiness, shop_components, skins x3, game_details, buttons, motion_defaults, button_spec, html_journey). Only comments changed; no value changed.
- R-TOK-01 30 -> 7 (baseline lowered). The 7 left are the Settings token files (account_menu, player_profile, settings_account_artwork, settings_account_instances, settings_face_guide, settings_menu_item, settings_profile_instances), whose generators belong to the D-376 lock. They get headers when the lock is released.

## R-DS-02: game_details, games_components, mission_components, mission_motion leave the barrel

- Generators now write `lib/shared/tokens/generated/{game_details_tokens,games_components,mission_components,mission_motion}.g.dart` (Layer: L2, import `package:p2e_design_system/design_system.dart`). The old files under `packages/design_system/lib/src/tokens/generated/` and their four barrel exports are removed. L1 components already used the L1 token files (earlier steps), so the package no longer needs them.
- 96 consumers got one import line (lib, test, integration_test). Three DS tests (`app_filter_chip_test`, `app_switch_test`, `mission_overlays_test`) now use `FilterChipTokens`, `SwitchTokens` and `DialogTokens` instead (the package cannot import the product). No locked D-376 file was edited.
- R-DS-02 14 -> 10 (baseline lowered).
- Still exported, and why: auth_entry_tokens (consumer `player_profile/.../account_destinations.dart` is locked), shop_components_tokens (consumer `player_hub_widgets.dart` is locked), html_journey_tokens (locked `page_motion.dart` + 8 locked consumers), and the 7 Settings token files (D-376).
