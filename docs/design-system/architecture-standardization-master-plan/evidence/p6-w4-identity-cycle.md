# P6 W4: identity, R-ID-01 424 → 0 (D-443)

Owner: "بله، W4" (2026-12-08). No Figma call was needed.

## 1. Where the 424 literals were
| Place | Count | Fix |
|---|---|---|
| `icon_registry.g.dart` | 210 | `generate_icons.cjs` emits `DesignSource.*` |
| `badge_data`, `navigation_data`, `field_data`, `app_bar_data` (.g.dart) | 186 | their generators emit `DesignSource.*` |
| `app_button_spec.g.dart`, `auth_entry_spec.g.dart`, `mission_tours.g.dart`, viewer `button_reference_labels.g.dart` | 4 | same |
| Hand-written widgets (games 10, L2 6, L1 collections 3, player_profile 2, auth 2, missions 1) | 24 | `DesignSource.legacyDevelopmentFileKey` / `legacyGamesFileKey` |

Helper: `designSourceRefs(code, importUri)` in `tool/tokens/lib/emit.cjs` and `tool/tokens/generate_buttons.dart`
replaces a quoted key with its `DesignSource` constant and adds the import before formatting.

## 2. accountInstanceIdentity
Already reads `DesignSource.legacyGamesFileKey`; its `23168:*` nodes come from that file
(`design/figma/2026-12-02_settings-legal-instances/appearance.json`). Key and node agree: no change.
Mapping legacy identities to Master nodes stays with `design/registry/node-map.json` (22 mapped, 35 no equivalent).

## 3. Result
Identity values unchanged; no visual change. Baseline R-ID-01 = 0.
Gates: analyze (root, DS, viewer), every touched generator `--check`, identity `--check`, architecture, registry, agent sync, tests.
