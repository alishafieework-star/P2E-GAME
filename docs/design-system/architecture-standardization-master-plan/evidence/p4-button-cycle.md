# P4 / FAM-01 Buttons — cycle progress (2026-12-07)

Status: steps 1–3 done (reference, structural diff, classification). Step 4 (change the Canonical) is **blocked on OD-03
for the Filled default**. No code changed in this slice. Figma access was read-only.

## Step 1–2: reference and structural diff (from P3)
- Master Button sets: 9 (FIG-001..009), EN variants 50 captured, FA twins 30 (R-136 for the 3 sets without FA).
- Sizes: all Master heights equal the code (±0px). Hug width: Medium/Large −1px; FA Small/Medium hug −8/−10px (R-136).
- Pixel: 5 of 50 EN and 0 of 30 FA variants meet T3; deviations are in `button_pixel_baseline*.json` (ratchet).

## Step 3: parallels and call sites (AppButton, 223 constructions in lib/packages)
| Group | Count | Class | Plan |
|---|---|---|---|
| `AppButton` without colour parameters | 158 | canonical | no change |
| `AppButton` with free `backgroundColor`/`foregroundColor`/`borderColor` (F-030) | 65 (29%) | misuse of the canonical | replace by enum `tone`, after OD-03 |
| — Settings `SettingsAccountInstanceColors.primary/onPrimary` | ≈ 17 | **equals the Master Filled paint** | disappears if Master Filled becomes the default |
| — Shop roles (`ShopRoles.*`, `ShopPaints.plusHeroStart`) | ≈ 20 | Shop-specific (D-164) | OD-03 case by case |
| — Games/Home/Missions `ThemedRole(...)` and `roles.color(...)` | ≈ 15 | role colours inline | map to existing tones or register extension |
| — danger (`scheme.error/onError`) | 3 | semantic | candidate `tone=danger` (needs Master check) |
| `ShopGradientButton` (IMP-002) | 5 sites in shop | DIFFERENT (own radii/heights, 4 Shop gradients) | Master has `Button=Gradient`; merging changes appearance → separate PR with Before/After (OD-03) |
| `_CircleIconButton`, `_QuietIcon`, `GamesSearchIcon`, `GamesItemAction`, `AccountMenuClose` | 5 | belongs to FAM-02 (AppIconButton) | next cycle |
| `_TourButton`, `_MoreButton` | 2 | local, to classify in P6 | — |

Key finding: `SettingsAccountInstanceColors.primary` is `#00a6f4` with white `onPrimary`, exactly the Master Filled paint
(E-150 aside). The Settings screens therefore already override the legacy Dark Filled (white) to the Master look.
Making Master Filled the default would remove ≈ 17 overrides and fix the legacy look everywhere else.
But it changes the look of every other default Filled Button (Auth, Home, Games, Missions…), so it needs the owner's choice.

50 of the 65 colour sites are in `player_profile` files; many are locked (Settings phase-08, D-376). They are not touched.

## Blocked / owner input needed
1. OD-03 for Filled: (a) Master wins → default Filled = `#00a6f4` / white, Settings overrides removed; (b) keep the white Dark
   Filled and register it as an extension; (c) per screen with Before/After.
2. E-150 (Tonal size inconsistency in Master) before touching Tonal.
3. Confirm the Master render mode is Dark.

## Step 4a — Filled: Master wins (owner decision 2026-12-07, D-389)
- `design/registry/master-button-paints.json` (read-only `get_variable_defs` on 18436:1612: Palette/Primary `#00a6f4`,
  Palette/On Primary `#ffffff`) → `tool/tokens/generate_button_master.dart` → `ButtonMasterTokens`.
- `AppButton` resolves Filled from it (skin-aware: other skins use `Action/Accent`/`Action/OnAccent`; caller colours win).
  `ButtonSpec`/generated legacy spec untouched (historical data).
- Parity: Filled mismatch against Master dropped from 93–99% to 1.3–9.1% (EN) and 3.3–18.5% (FA, hug width gap R-136);
  baselines refreshed (`button_pixel_baseline*.json`). Remaining Filled deviation is edge/anti-aliasing and the hug width.
- Tests updated on purpose: `app_button_test`, `button_icon_mode_test` (Filled expects Master paint); 21 goldens regenerated
  (7 Button + 14 PageScaffold, pending review). Root 2149, DS 631, viewer 359 green.
- Settings call sites that pass `SettingsAccountInstanceColors.primary` (locked files) now equal the default and can drop
  the override after the D-376 lock is released.
- Next in FAM-01: tone enum to replace free colours (≈ 48 sites left), `tone=danger`, Tonal after E-150, ShopGradientButton (separate PR).

## Step 4b — `AppButtonTone.quiet` replaces free colours (2026-12-07)
- New tone `quiet` = `Surface Container/High` fill + `On Surface/Emphasis` label (skin roles), provisional like `accent`.
  It paints in the disabled state too, exactly like the free colours it replaces; no hover tint (as before, because a
  caller colour disabled the Filled press tint).
- Migrated 6 Shop sites that passed `ShopRoles.surfaceHigh`/`ShopRoles.emphasis` (these resolve to exactly those roles):
  `shop_buy_coins_screen`, `shop_prizes_screen`, `shop_bill_verification`, `shop_prize_detail_content`,
  `shop_receipt_machine`, `shop_redeem_sheet` (all clean files, no lock). No appearance change.
- Test: `app_button_tone_quiet_test.dart` proves quiet == the free colour pair (Light/Dark, enabled/disabled, hover overlay).
- Free-colour sites left: ≈ 59 → 53 (counting player_profile). Shop `plusHeroStart` sites (≈ 5) are Shop-owned paints (D-164) and
  stay; they now equal the Master Filled fill in Dark but their label (`On Surface/Emphasis`) is not white in Light.
- Still open in this cycle: `tone=danger`, Games/Home/Missions inline role colours (files modified by another agent:
  `studio_card`, `game_info_row`, `home_streak_card`), Tonal after E-150, `ShopGradientButton` (separate PR), AppIconButton (FAM-02).
