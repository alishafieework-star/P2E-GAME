# Settings Menu Item — scoped feature composition contract

Date: 2026-11-29  
Status: provisional instance contract; not a new public Design System widget  
Owner: `player_profile`, Level 2 feature presentational composition  
Source: read-only copy `fIJ70UuEUkL93YMFsNeket`, standard row `23168:224146`; optional badge usage `23168:224148`  
Definition advertised by design context: Menu Item `23168:180566`; direct master metadata is unavailable

## Scope and ownership

`AccountMenuItem` is a single-owner Account composition. It stays under feature `presentation/**/widgets/` and composes the existing DS PressAction and AppIcon. It is not promoted to the public DS merely because Figma exposes a named component. Its source geometry and label style are generated tokens. No router/provider/repository/localization access belongs in this widget.

Phase01 implements the standard no-badge row. Phase02 extends the source usages through `AccountMenuItemKind`: profile224146, verification224148, addresses224150, wallet224152, inventory224154, games224156, invite224158, settings224160, help224162 and signOut224164 (prefix23168). These are concrete instance usages, not inferred master variant axes. Only verification/addresses/wallet/inventory permit a trailing badge; unsupported combinations assert. The separately contracted AccountMenuBadge supplies the verified Palette/Primary roles. The old DS badge is not assumed interchangeable.

## API and anatomy

Inputs: stable `elementId`, display-ready `label`, `AppIcon` leading artwork, typed `kind` (default profile), optional trailing widget, nullable `onPressed`. All visual choices are fixed by the selected source usage. No color, text-style, padding or size inputs. The control owns semantics; leading artwork is decorative and resolves through the existing AppIcon renderer. Sign Out uses the exact Rose500 label and original rose source artwork; all other labels retain On Surface/Emphasis. A disabled Help callback follows D-235 without inventing disabled source paint.

Row: directional padding18 inline/16 block; gap14; leading icon24; expanded label; optional trailing slot. Minimum height56, growing with wrapped/scaled label. At source width374 the icon starts18 and the label starts56; label line height20, icon height24. Do not use the old menu row height52 or body font15.

Typography: `English/Variant/Body-Large`, Outfit500, size16, lineHeight20, tracking-4% (-0.64px), `On Surface/Emphasis`. Persian resolves through the current bundled fallback under D-048, without claiming designer-approved Persian metrics. The widget inherits text scaling; no chrome cap.

No new Light appearance is provided (D-231). This composition is Dark-only and remains unwired from the product until phase gates permit migration; existing Light routes are untouched.

## Interaction and identity

Reuse PressAction row feedback (`ButtonMotion.rowPressedScale`) and Reduced Motion. A null callback disables activation. Standard Material/DS focus and button semantics are retained; do not add a second semantics action or separate icon focus node. Use directional layout and preserve the untransformed hit region. This phase does not define new hover/disabled paint or source Prototype timing.

Identity: `account.menu-item`, selected concrete source instance from `kind`, provisional. State/slot-presence metadata may be exposed; do not copy account names, contacts, input or balances into diagnostic declarations.

## Evidence and acceptance

Snapshot: `design/figma/2026-11-29_settings-menu-item-instance/`. It is complete only for the declared instance geometry/text scope and does not update global LATEST. Raw context is retained in `docs/reports/setting/evidence/phase-01/figma-instance-context.json`.

Required checks: source geometry at1.0, long text/2.0 growth, RTL order, active/disabled action, keyboard/disabled semantics, actual X/Y press scale, Reduced Motion and no sensitive diagnostic text. All six row regressions and five data regressions pass locally and in external run172348351Z; eight rendered cases and four font diagnostics also pass. The owner accepts the direct English374/1x pair's low text/icon-edge raster residual under D-236, retaining source500 and all measured metrics. The cause remains unproven. No exact pixel equivalence, global tolerance, future frame acceptance or product page completion is inferred.
