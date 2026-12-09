# P6 W3: tokens (D-442, R-146, E-158)

Owner: "بله، W3" (2026-12-08). Figma read-only (`get_metadata`, `get_variable_defs`, `search_design_system`).

## 1. R-DS-02 and R-TOK-01: 10 and 7 → 0
| File | Before | After |
|---|---|---|
| account_menu, auth_entry_tokens, player_profile, shop_components_tokens, settings_account_artwork, settings_account_instances, settings_face_guide, settings_menu_item, settings_profile_instances | DS `src/tokens/generated/`, exported by the barrel | `lib/shared/tokens/generated/`, imported directly |
| html_journey_tokens | DS, exported | `lib/shared/tokens/generated/`; DS keeps an unexported page-motion subset (page_motion.dart is locked, D-376) |

- Generators write the new path, import the DS barrel, and carry `// Source`, `// Snapshot`, `// Layer`.
- 270 files gain the direct import; 44 unused `design_system.dart` imports removed.
- `tool/settings/run_phase01_checks.ps1` points at the new settings_menu_item path.
- Baseline: R-DS-02 0, R-TOK-01 0 (`tool/architecture_baseline.json`).
- Values unchanged; no visual change.

## 2. Light twin of the Master roles: blocked (R-146)
Master holds only Dark screens and component sets (EN/FA Dark v0.2; Badge, Button systems have no Light set),
and the variables are not published to a library. No Light value can be read; none is synthesized.

## 3. Button spec (E-156): blocked on E-158
Master Tonal fill differs by size: High #262626 for Small/Medium (and Medium Icon Button),
Base #171717 for Large and the Small/Large Icon Buttons. Master also adds Gradient and FA variants.
Owner: keep the spec unchanged until the designer answers ("تا جواب طراح بماند").

## 4. Gates
format, analyze (root, DS, viewer), generator `--check`, architecture, registry check/build, agent sync; tests root/DS/viewer.
