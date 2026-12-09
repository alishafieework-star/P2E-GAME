# P4 / FAM-02 Icon Buttons — cycle progress (2026-12-07)

Figma access read-only. Scope: create `AppIconButton` (CR-01) and classify the "5 local implementations".

## Done
- `AppIconButton` (L1, `components/buttons/app_icon_button.dart`, exported): thin facade over `AppButton(family: icon)`.
  Required `semanticLabel`, explicit `iconMode` (default fill), `size`, `type`, `tone`, `loading`. It draws nothing itself,
  so geometry, paints, states, press motion and the Master identity (FIG-007..009, "Medium Icon Button" etc.) come from AppButton.
- Registry: post-audit components are listed in `design/registry/implementations-added.json` (the audit CSV stays evidence);
  `tool/registry/build.dart` merges them as `IMP-ADD-###`. R-REG-01 stays at the baseline (28).
- Tests (`app_icon_button_test.dart`, 9): semantic label, icon-only AppButton, identical size to AppButton for 3 sizes × Light/Dark,
  Master identity, disabled on null callback.

## Classification of the "5 local implementations" (step 3)
| Implementation | What it really is | Class | Action |
|---|---|---|---|
| `AccountMenuClose` (player_profile, clean file under locked glob) | 40px **circle**, Surface Container/Base, source close artwork, 48px hit region | DIFFERENT geometry (Master Icon Button is a rounded square 36/46/56) | no migration: would change appearance; D-376 area |
| `AddressMapIconAction` (player_profile, modified) | 40px map control (square no-fill or round with stroke) | DIFFERENT (map chrome) | stays local (FAM-19) |
| `_CircleIconButton` (games `stage_hud`, modified) | circle with card stroke, gesture-only, no press/focus/hit target | DIFFERENT geometry | file modified by another agent; candidate for P6 |
| `_QuietIcon` (games `game_ratings`) | **not a button**: non-interactive, honestly unavailable icon (D-121) | not an icon button | remove from FAM-02 |
| `GamesItemAction` (games) | whole-card tap wrapper around any child | not an icon button | remove from FAM-02 |
| `GamesSearchIcon` (games) | `AppIcon` artwork subclass | not an icon button | remove from FAM-02 |

Result: **no call site can move to `AppIconButton` without a visual change** (all genuine local icon buttons are circles or map
chrome; Master's Icon Button is a rounded square). `AppButton(family: icon)` call sites keep working; new icon-only controls
should use `AppIconButton`.

## Needs owner decision
OD-03-style: should the circular close/stage controls become Master's rounded-square Icon Button (appearance change, separate
PR with Before/After) or stay as sanctioned local variants? Until answered they stay.
