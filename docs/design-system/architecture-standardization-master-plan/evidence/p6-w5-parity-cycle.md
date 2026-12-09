# P6 W5: T3 pixel parity (Dark): L1 slices 1 and 2, L2 slices 1 and 2

Date: 2026-12-08. Owner: "بله، W5 با Dark". Figma access was read-only (`get_metadata`, `get_design_context`,
`get_screenshot`, `get_variable_defs`). No component appearance was changed in this slice: it measures and records.

## Method

- References: `design/figma/2026-12-08_l1-renders/` (39 variant PNGs, scale 1x, `manifest.json` with sha256). The Figma
  asset URLs now answer `202` with an AWS WAF bot challenge (`x-amzn-waf-action: challenge`); it was not bypassed. The PNGs
  are the inline images that `get_screenshot` (`enableBase64Response`) returns, saved unmodified.
- Harness: `apps/design_system_viewer/test/figma_parity/parity_harness.dart` (shared), cases in
  `l1_master_pixel_test.dart`, ratchet baseline `l1_pixel_baseline.json`. DPR 1, bundled fonts, Dark skin, transparent
  `Material` host, composite over the Master page colour #0a0a0a, text and icon boxes masked (+1px).
- Size is the visible frame (`frameKey`: Switch track, Radio mark, Chip frame) against the Master node size from
  `get_metadata`, not the 48px touch target.
- Two mismatch figures: T3 `mismatchPct` (every unmasked pixel, ΔE76 > 2) and `interiorMismatchPct` (Master pixels with
  no 4-neighbour edge, ΔE > 10). Interior ≈ 0 with a T3 miss means rasteriser anti-aliasing (Figma vs Skia) on curved
  edges, not a fill, colour or geometry deviation. T3 is still judged on `mismatchPct`.
- Regenerate: `flutter test --dart-define=PARITY_WRITE=true test/figma_parity/l1_master_pixel_test.dart`
  (`PARITY_DUMP=true` writes code/master PNG pairs to `build/parity/`).

## Harness defect fixed (affects P3 slice 4)

`MaterialApp(locale: Locale('fa'))` without `fa` in `supportedLocales` falls back to `en`, so every earlier "FA" parity run
rendered LTR. Both harnesses now pass `supportedLocales: [en, fa]` and `GlobalMaterialLocalizations.delegates`. Button FA
re-measured in real RTL (`button_pixel_baseline_fa.json`): 20 of 30 values move by 0.1–1pp only (label and icon are
masked and the frames are nearly symmetric), still 0 of 30 at T3. EN baseline unchanged. The defect mattered for
asymmetric components: in LTR, Progress FA showed 99.9% and Tabs FA 50%; in RTL both match Master.

## Second harness defect fixed: premultiplied alpha

`ui.ImageByteFormat.rawRgba` is premultiplied, but the harness composited it as straight alpha, so every translucent
pixel (40% disabled controls, every anti-aliased edge) was darkened twice. Both harnesses now read `rawStraightRgba`.
Button re-measured: EN T3 passes 5 → 9 of 45, FA 0 → 1 of 30. The first version of this report proposed three fixes;
two of them (Switch Disabled 40%, Radio Disabled 40%) were artefacts of this defect.

## Result by family (L1), corrected harness

| Family | Variants | T3 pass | Finding | Severity |
|---|---|---|---|---|
| FIG-052 Divider | 1 | 1 | exact | — |
| FIG-022 Tabs (`AppSegmentedTabs.master`) | 4 EN + 1 FA | 5 | ≤ 0.34%, interior ≤ 0.02% | — |
| FIG-031 Progress Bar (`brand`) | 3 EN + 1 FA | 3 (EN 50 at 1.09%, interior 0%) | anti-aliasing only; FA fills from the end as Master | — |
| FIG-151 Pager Dots | 3 | 0 | interior 0%: anti-aliasing on 6px dots only | none |
| FIG-010–012 Badge | 15 | 9 (Text, Tonal, Disabled) | Filled: interior 0% (anti-aliasing at the rounded corners). Outlined 28% (interior 5–6.5%): **not a deviation**. The source stroke is CENTER 1px #262626 (snapshot 2026-10-20), and code follows it. Master places Small Badge at x 14.5 in its set, so the same centred stroke lands on whole pixels in the render (66×19) and on half pixels in code (65×18). | none |
| FIG-026 Radio (`AppRadioMark`) | 3 | 0 | **Selected inner square 14px in the Master render, 10px in code: fixed (D-445), 33.3% → 19.1%.** The remaining residue is corner smoothing: Master draws a squircle ("white squircle" in its description), code uses a circular radius. Default 11.1% / Disabled 2.1% are the same corners; Disabled already renders at 40%. | low (corners) |
| FIG-027 Switch | 4 EN + 2 FA | 0 | Off and Off-Disabled: interior 0.9–1.4% (knob shadow, anti-aliasing); Disabled already renders at 40%. **On: the Master PNG draws a white track although its bound `Palette/Primary` is #00a6f4 (E-159); code draws #00a6f4, as the variable says.** | waits for E-159 |
| FIG-025 Chip (`AppFilterChip.master`) | 2 | 0 | height exact; width hugs copy (Master placeholder "None · Count" 135px vs code count "12" 108px), so the overlap compares Master body with the code end cap: not a design deviation | — |

Not comparable in this slice: Section Header (Master sample overflows its own 370px frame, render 419px; transparent,
text only) and Page Header (text only, height follows wrapping of the sample copy).

## Fixes (owner: "اول سه اصلاح")

1. Radio Selected inner square 10 → 14px, radius 3 → 5 (D-445). Before/After EN/FA, Dark, DPR 1:
   `evidence/p6-w5-radio-before-after/{before,after}-{en,fa}.png`, produced by
   `apps/design_system_viewer/test/figma_parity/w5_fix_capture_test.dart` (`--dart-define=CAPTURE_STATE=…`). The sheets
   differ only in the Radio row (208 px, 0.40%); Badge rows are pixel-identical.
2. Switch Disabled 40%: not needed, already in code (harness defect above).
3. Badge Outlined stroke outside: not needed, code matches the source CENTER stroke (see Badge row).

Open, not changed: Radio corner smoothing (squircle) is a further appearance change and needs its own approval.

## Per-variant measurements

| Node | Variant | dw/dh | T3 mismatch | Interior | worst ΔE |
|---|---|---|---|---|---|
| `16448:1664` | FIG-010 AppBadge small filled [en] | 0/0 | 5.88% | 0% | 18.22 |
| `16448:1670` | FIG-010 AppBadge small tonal [en] | 0/0 | 0% | 0% | 1.38 |
| `16448:1676` | FIG-010 AppBadge small outlined [en] | 0/0 | 28.03% | 6.54% | 10.72 |
| `16448:1682` | FIG-010 AppBadge small text [en] | 0/0 | 0% | 0% | 0 |
| `16448:1688` | FIG-010 AppBadge small disabled [en] | 0/0 | 0% | 0% | 1.38 |
| `18437:2202` | FIG-011 AppBadge medium filled [en] | 0/0 | 5.07% | 0% | 18.22 |
| `18437:2208` | FIG-011 AppBadge medium tonal [en] | 0/0 | 0% | 0% | 1.38 |
| `18437:2214` | FIG-011 AppBadge medium outlined [en] | 0/0 | 27.76% | 5.67% | 10.72 |
| `18437:2220` | FIG-011 AppBadge medium text [en] | 0/0 | 0% | 0% | 0 |
| `18437:2226` | FIG-011 AppBadge medium disabled [en] | 0/0 | 0% | 0% | 1.38 |
| `18437:2276` | FIG-012 AppBadge large filled [en] | 0/0 | 4.43% | 0% | 18.22 |
| `18437:2282` | FIG-012 AppBadge large tonal [en] | 0/0 | 0% | 0% | 1.38 |
| `18437:2288` | FIG-012 AppBadge large outlined [en] | 0/0 | 27.6% | 4.98% | 10.72 |
| `18437:2294` | FIG-012 AppBadge large text [en] | 0/0 | 0% | 0% | 0 |
| `18437:2300` | FIG-012 AppBadge large disabled [en] | 0/0 | 0% | 0% | 1.38 |
| `19858:37010` | FIG-025 AppFilterChip.master selected [en] | 0/0 | 11.52% | 7.66% | 87.19 |
| `19862:42702` | FIG-025 AppFilterChip.master default [en] | 0/0 | 10.57% | 7.14% | 61.67 |
| `19875:104` | FIG-022 AppSegmentedTabs.master 2 items [en] | 0/0 | 0.26% | 0% | 6.07 |
| `19875:119` | FIG-022 AppSegmentedTabs.master 3 items [en] | 0/0 | 0.3% | 0% | 6.07 |
| `19875:140` | FIG-022 AppSegmentedTabs.master 4 items [en] | 0/0 | 0.28% | 0% | 6.07 |
| `19875:15` | FIG-026 AppRadioMark selected [en] | 0/0 | 19.1% | 15.36% | 18.97 |
| `19875:167` | FIG-022 AppSegmentedTabs.master 5 items [en] | 0/0 | 0.34% | 0.01% | 6.07 |
| `19875:18` | FIG-026 AppRadioMark default [en] | 0/0 | 11.11% | 6.45% | 7.65 |
| `19875:23` | FIG-027 AppSwitch on [en] | 0/0 | 73.35% | 72.01% | 60.77 |
| `19875:26` | FIG-027 AppSwitch off [en] | 0/0 | 12.57% | 1.35% | 73.06 |
| `19882:20` | FIG-031 AppProgressBar.brand value 0 [en] | 0/0 | 0.38% | 0% | 4.25 |
| `19882:40` | FIG-031 AppProgressBar.brand value 50 [en] | 0/0 | 1.09% | 0% | 13.56 |
| `19882:60` | FIG-031 AppProgressBar.brand value 100 [en] | 0/0 | 0.87% | 0% | 12.95 |
| `19907:58376` | FIG-027 AppSwitch on disabled [en] | 0/0 | 72.24% | 71.24% | 30.02 |
| `19907:58379` | FIG-027 AppSwitch off disabled [en] | 0/0 | 8.41% | 0.93% | 33.97 |
| `20246:140050` | FIG-052 AppDivider divider [en] | 0/0 | 0% | 0% | 0 |
| `20303:6` | FIG-026 AppRadioMark disabled [en] | 0/0 | 2.08% | 2.08% | 3.1 |
| `20490:31` | FIG-151 AppPageIndicator.pager active 1 [en] | 0/0 | 15.15% | 0% | 14.63 |
| `20490:35` | FIG-151 AppPageIndicator.pager active 2 [en] | 0/0 | 15.15% | 0% | 14.63 |
| `20490:39` | FIG-151 AppPageIndicator.pager active 3 [en] | 0/0 | 15.15% | 0% | 14.63 |
| `21032:113473` | FIG-031 AppProgressBar.brand value 50 [fa] | 0/0 | 0.98% | 0% | 13.16 |
| `21056:1636` | FIG-027 AppSwitch on [fa] | 0/0 | 76.38% | 73.52% | 86.79 |
| `21056:1639` | FIG-027 AppSwitch off [fa] | 0/0 | 12.8% | 1.25% | 72.91 |
| `21059:3379` | FIG-022 AppSegmentedTabs.master 3 items [fa] | 0/0 | 0.34% | 0.02% | 51.7 |

## Slice 2 (owner: "بله، ادامه W5")

Test: `apps/design_system_viewer/test/figma_parity/l1b_master_pixel_test.dart`, baseline `l1b_pixel_baseline.json`.
17 references were added to `design/figma/2026-12-08_l1-renders/` (read-only `get_screenshot`, inline PNG).

Harness additions (test-only, the slice 1 and Button baselines are unchanged and still pass):
- `backdrop`: grey level both rasters are composited over. Master renders the standalone Vertical Navigation Item and
  the FA Back App Bar over `Surface Container/Base` #171717, although neither frame has a fill of its own
  (`get_design_context` 18618:13169 / 21035:142). Measured over #0a0a0a they read 73–99% for a backdrop, not a deviation.
- `masterBleed`: columns the Master PNG extends left of the node (an outside stroke half). Used by FIG-014.
- Host surface 420×160 → 420×240 so the 164px Labeled field lays out without overflow.

| Family | Result | Note |
|---|---|---|
| FIG-013 Base Text Field (Default EN/FA, Success, Error written) | Size exact; interior ≤ 0.27% | T3 1.4–2.1% is edge anti-aliasing only (interior ≈ 0). The "Not available" trailing status is `AppFieldStatus` (D-406). Written-Focused `18563:6247` is captured but not measured (caret). |
| FIG-014 Base Label Text Field (Default multiline EN/FA) | EN size exact; interior 4.1% | **Stroke alignment**: Master draws the 2px input stroke CENTER (1px outside the 370 frame, render 372 wide); code draws it INSIDE, so the ring is 1px inset on all four sides. FA: Master 168, code 164 (−4). Low. |
| FIG-015 Base Password Field (Default) | **dh +4** (106 vs 102); interior 12.5% | Input body is 64 instead of 60: the 48px visibility toggle sets the row height. Everything below moves 4px. Medium (every password field is 4px taller). |
| FIG-016 OTP Field (Default; Error filled) | Default passes (0.17%); **Error 7.7%, interior 6.6%** | Error cells: Master stroke `Outline/Variant` #262626; code #404040 from the legacy snapshot `2026-10-20_development-text-fields` (`field_data.g.dart`, Error/Focused/Edit rows). Default/Written/Success already #262626. Low–medium; affects every rejected code. |
| FIG-036 Navigator Bar (Home selected EN/FA) | EN passes (0.12%); FA interior 0.01%, **dh +3** | FA 71 vs 68 is the recorded choice in `navigation_master_test.dart` (no text overflowing its frame). Master FA badges show Persian digits and Social uses a medal glyph; both are caller data (D-049) and masked. |
| FIG-037 Vertical Navigation Item (Default; Active) | Pass (0.29%, interior 0) | Over the Navigator surface. |
| FIG-062 Thumbnail Icon | Exact (0%) | The Master glyph (a Fill bolt) is not in the 104-icon registry; the icon box is masked. |
| FIG-035 App Bar Back + notifications (EN/FA) | Pass (0.10% / 0.08%) | The trailing bell uses the Outline bell without the unread dot (the dot artwork lives in L2). |

Not measured, with reason:
- FIG-020/021 Toast / Notification: no L1 component exists (toasts are feature-local); belongs to the L2 slice.
- FIG-024 Segmented Control `19866:51343`: a five-tab Social control with a request dot (NONSTANDARD in the
  registry); `AppSegmentedTabs` was measured as Tabs in slice 1. No L1 owner.
- FIG-032 Icon Button 32×32 Tonal/Plain: references captured (`19914:234`, `19914:237`). No standalone L1 widget; the
  Tonal square is drawn inside the App Bar Back variant, which passes.
- FIG-033 Tour Step Dot: Master variants are line nodes (height 0.01) that do not render as a comparable PNG.
- FIG-034 Tour Focus Ring: `AppTourSpotlight` (CR-06) does not exist yet.
- FIG-019 Media Thumbnail: image content comes from the server; not comparable without the same bitmap.

### Slice 2 per-variant measurements

| Node | Variant | dw/dh | T3 mismatch | Interior | worst ΔE |
|---|---|---|---|---|---|
| `18422:11154` | FIG-037 AppNavigationItem active [en] | 0/0 | 0.29% | 0% | 19.42 |
| `18422:11156` | FIG-037 AppNavigationItem inactive [en] | 0/0 | 0.29% | 0% | 19.81 |
| `18422:11474` | FIG-036 AppNavigationBar home selected [en] | 0/0 | 0.12% | 0% | 19.32 |
| `18562:5888` | FIG-013 AppTextField default [en] | 0/0 | 1.37% | 0.05% | 27.14 |
| `18563:6478` | FIG-013 AppTextField success written [en] | 0/0 | 2.02% | 0.23% | 27.14 |
| `18563:6508` | FIG-013 AppTextField error written [en] | 0/0 | 2.05% | 0.27% | 27.14 |
| `18618:13169` | FIG-035 AppBarContent back + notifications [en] | 0/0 | 0.1% | 0.02% | 12.42 |
| `18675:14622` | FIG-015 AppPasswordField default visibility on [en] | 0/4 | 16.06% | 12.5% | 58.5 |
| `18832:8032` | FIG-016 AppOtpField default [en] | 0/0 | 0.17% | 0.1% | 24.35 |
| `18832:8109` | FIG-016 AppOtpField error filled [en] | 0/0 | 7.74% | 6.61% | 24.35 |
| `18994:23695` | FIG-014 AppTextField.labeled default multiline [en] | 0/0 | 4.89% | 4.07% | 32.14 |
| `20119:658` | FIG-062 AppThumbnail icon [en] | 0/0 | 0% | 0% | 0 |
| `21033:127242` | FIG-036 AppNavigationBar home selected [fa] | 0/3 | 0.21% | 0.01% | 83.01 |
| `21035:142` | FIG-035 AppBarContent back + notifications [fa] | 0/0 | 0.08% | 0.03% | 7.42 |
| `21056:1383` | FIG-014 AppTextField.labeled default multiline [fa] | 0/-4 | 4.5% | 4.07% | 86.44 |
| `21056:710` | FIG-013 AppTextField default [fa] | 0/0 | 0.65% | 0.04% | 45.06 |

## L2 slice (owner: "بله، ادغام کن")

Test: `test/figma_parity/l2_master_pixel_test.dart` (root, imports the viewer harness), baseline
`test/figma_parity/l2_pixel_baseline.json`, references `design/figma/2026-12-08_l2-renders/` (read-only
`get_screenshot`, sha256 in its manifest). Each case sits in a list-like slot (unbounded height, full width or hug).
Bottom CTA and Countdown have no fill of their own in Master and are compared over Surface Container/Base (#171717,
`backdrop: 23`). Caller sample content (Rose/500 primary, teal avatar) is passed as Master shows it. All 18 cases have exact
size (dw/dh 0).

| Set | Result | Cause / action |
|---|---|---|
| FIG-044 List Row (chevron, toggle) | Pass (0% / 0.92%) | none |
| FIG-123 Stat Tile, FIG-157 Signed-in Account, FIG-129 Address Saved Card, FIG-127 Choice Row default | Pass (0.39–0.58%) | none |
| FIG-063 Countdown | Pass (0.24%) | none (needed the #171717 backdrop) |
| FIG-045 Details Card | Pass (0.90%, was 4.71%) | **Fixed (D-449):** cut line Outline/Base 1.5px above the line, 4/2 dashes; footer full width. |
| FIG-127 Choice Row selected | 1.48% (interior 0.65%) | Edge anti-aliasing at the selected stroke; no deviation found. |
| FIG-101 Leaderboard Row | 4.6% (was 7.08%) | **Fixed (D-448):** rank "26" was cut to "2". Rest is the Price Tag width residue below. |
| FIG-029 Price Tag (points small, coins medium) | 6.7% / 5.69% (interior 1.75 / 2.07%) | Text metrics: code pills are 0.7–1.7px narrower (coins 80.4 vs 82, points 69.7 vs 71, IRR 77.3 vs 79). Master auto-width text boxes are whole pixels; Flutter advances are fractional. Not a token or layout deviation. |
| FIG-106 Receipt Card | 9.02% | Same text-metrics cause: Master's label + prices are 336 > 330 and wrap to two lines; code's are narrower and fit on one. Master EN/FA footer order also disagrees (E-160). |
| FIG-046 Bottom CTA | 9.46% | Cancel is Tonal: Master Small/Medium Tonal is Surface Container/High #262626, code #171717. **Blocked by E-158** (waiting for the designer). Primary with Rose/500 sample matches. |
| FIG-078 Game List Row installed | 7.55% (was 9.92%) | **Fixed (D-449):** icon 54 (was 48), star Yellow/400. Rest is the "Open" Tonal fill, E-158. |
| FIG-122 Menu Item (`ListRow.badge`) | 2.64% | Master resolves the badge's Palette/Primary Container to black here but to 10% blue in Verify Status; code keeps 10% blue (E-160). |
| FIG-128 Verify Status (in review, verified) | 3.89% / 4.33% | Fill matches. Master In review uses a newer hourglass glyph not in the icon registry (E-161); residue is at the icon edges. |

Not measured in this slice (no code widget): Radio Box (FIG-028), Mission Item (FIG-061), Mission Card (FIG-060); their
references are captured. Not yet captured: Step Wizard, Reel Card, Quest Node/Segment, Game Compact/Expand, Game Row, Ad
Section Header, Sponsored, Event/Offer, Chat Message, and the FA variants of the L2 sets.

### L2 per-variant measurements

| Node | Case | dw/dh | Mismatch | Interior | Worst ΔE |
|---|---|---|---|---|---|
| `20288:91913` | FIG-029 PriceTag coins medium pill [en] | 0/0 | 5.69% | 2.07% | 22.75 |
| `20078:345` | FIG-029 PriceTag points small pill [en] | 0/0 | 6.7% | 1.75% | 20.1 |
| `20686:198681` | FIG-044 ListRow chevron + value [en] | 0/0 | 0% | 0% | 0 |
| `20686:198705` | FIG-044 ListRow toggle on [en] | 0/0 | 0.92% | 0.07% | 13.52 |
| `20207:2600` | FIG-045 DetailsCard base [en] | 0/0 | 0.9% | 0.47% | 72.91 |
| `19856:37751` | FIG-046 BottomCta cancel + primary [en] | 0/0 | 9.46% | 9.51% | 96.63 |
| `20119:704` | FIG-063 Countdown default [en] | 0/0 | 0.24% | 0% | 15.21 |
| `19914:351` | FIG-078 GameListRow installed [en] | 0/0 | 7.55% | 7.13% | 58.5 |
| `19864:42716` | FIG-101 LeaderboardRow default [en] | 0/0 | 4.6% | 2.86% | 14.4 |
| `20278:87` | FIG-106 ReceiptCard base [en] | 0/0 | 9.02% | 5.92% | 92.26 |
| `19859:43453` | FIG-122 ListRow.badge menu item [en] | 0/0 | 2.64% | 2.64% | 11.93 |
| `19866:53972` | FIG-123 StatTile pink [en] | 0/0 | 0.57% | 0% | 17.63 |
| `20604:135` | FIG-127 ChoiceRow default [en] | 0/0 | 0.54% | 0.48% | 26.71 |
| `20604:156` | FIG-127 ChoiceRow selected [en] | 0/0 | 1.48% | 0.65% | 14.1 |
| `20604:181` | FIG-128 VerifyStatus inReview [en] | 0/0 | 3.89% | 3.9% | 8.67 |
| `20604:186` | FIG-128 VerifyStatus verified [en] | 0/0 | 4.33% | 3.77% | 10.83 |
| `20604:222` | FIG-129 AddressSavedCard default (unselected) [en] | 0/0 | 0.39% | 0.36% | 61.13 |
| `19866:52143` | FIG-157 SignedInAccountCard default [en] | 0/0 | 0.58% | 0% | 18.76 |

## L2 slice 2 (owner: "بله، شروع کن")

Test: `test/figma_parity/l2b_master_pixel_test.dart`, baseline `test/figma_parity/l2b_pixel_baseline.json`; 30 new
read-only references in `design/figma/2026-12-08_l2-renders/` (14 for the remaining L2 sets with a code widget, EN and FA;
16 FA twins of slice 1). Sample text is what each Master variant shows. Step Wizard is compared as its 354px bar block: the
code widget also carries its 24px placement padding, so it gets its 402 screen slot (`masterBleed: 2` for the round caps).

### New sets (EN)

| Set | Result | Cause / action |
|---|---|---|
| FIG-055 Reel Card | Pass (0%) | none |
| FIG-068 Game Compact Card (Detailed, Default) | Pass (0.39% / 0.65%) | none |
| FIG-088 Sponsored Game Card | Pass (0.62%) | none |
| FIG-093 Event and Offer Card (Default) | Pass (0.95%) | none (Theme=Light is a separate Master theme with no code variant) |
| FIG-077 Game Row (`GameInfoRow` featured) | Pass (0.28%, was 2.79%) | **Fixed (D-450):** featured icon 54 (was 48). Product-visible: Before/After in `p6-w5-l2-before-after/`. |
| FIG-040 Step Wizard (Steps 4, Current 2) | 1.13% (interior 0%) | Round-cap anti-aliasing only; no deviation. |

### FA (new sets and slice 1 twins)

All FA Master variants set text in **KalamehFaNum** with line height "normal". Code renders Persian in Vazirmatn until
D-207 activates Kalameh, so FA heights and text pixels are **recorded, not judged**: ListRow -12, Address Card -18,
Event Card -12, Game Compact Card -6/+2, Countdown -2. Structure, mirroring and fills were checked by eye on every pair.

| Finding | Sets | Action |
|---|---|---|
| Meta items in LTR order under RTL | Game List Row FA | **Fixed (D-450):** bidi isolates per item. |
| Tonal fill #262626 vs #171717 | Bottom CTA FA (9.45%), Game List Row FA (10.83%) | E-158 (waiting for the designer). |
| Badge fill black vs 10% blue; Receipt footer order | Menu Item FA (3.05%), Receipt Card FA (10.45%) | E-160. |
| FA Price Tag without unit; start-edge clipping without ellipsis; rank wraps | Game Compact FA, Event FA, Leaderboard FA (6.23%) | E-162. |
| Text metrics only (Kalameh) | Details Card, Choice Row, Sponsored, Signed-in, Verify Status, Game Row FA (1.2–3.8%) | D-207. |
| Pass | Reel Card FA (0%), Stat Tile FA (0.54%), Verify Status verified FA (0.99%) | none |

No code widget yet (references captured, not measured): Radio Box (FIG-028), Mission Item (FIG-061), Mission Card (FIG-060),
Ad Section Header (FIG-087), Chat Message / Long (FIG-121), Chat Composer (FIG-018). Quest Node/Segment (FIG-058/059) exist
only inside `QuestProgress`, with no standalone widget to frame.

### L2 slice 2 per-variant measurements

| Node | Case | dw/dh | Mismatch | Interior | Worst ΔE |
|---|---|---|---|---|---|
| `20632:203232` | FIG-040 StepWizard steps 4 current 2 [en] | 0/0 | 1.13% | 0% | 6.52 |
| `21056:344` | FIG-040 StepWizard steps 4 current 2 [fa] | 0/0 | 1.2% | 0% | 6.52 |
| `21059:334` | FIG-044 ListRow chevron + value [fa] | 0/-12 | 2.2% | 0.04% | 79.32 |
| `21059:355` | FIG-044 ListRow toggle on [fa] | 0/-12 | 6.06% | 2.51% | 97.26 |
| `21056:56` | FIG-045 DetailsCard base [fa] | 0/0 | 1.73% | 0.54% | 92.26 |
| `21056:291` | FIG-046 BottomCta cancel + primary [fa] | 0/0 | 9.45% | 9.49% | 96.63 |
| `19864:45888` | FIG-055 ReelCard default [en] | 0/0 | 0% | 0% | 0 |
| `21032:122445` | FIG-055 ReelCard default [fa] | 0/0 | 0% | 0% | 0 |
| `21032:113410` | FIG-063 Countdown default [fa] | 0/-2 | 0.72% | 0.01% | 92.26 |
| `18530:2907` | FIG-068 GameCompactCard default [en] | 0/0 | 0.65% | 0.33% | 10.82 |
| `21035:28273` | FIG-068 GameCompactCard default [fa] | 0/2 | 2.28% | 1.5% | 97.26 |
| `18451:10177` | FIG-068 GameCompactCard detailed [en] | 0/0 | 0.39% | 0.36% | 4.4 |
| `21035:28257` | FIG-068 GameCompactCard detailed [fa] | 0/-6 | 9.53% | 7.92% | 112.86 |
| `19864:50100` | FIG-077 GameInfoRow featured [en] | 0/0 | 0.28% | 0.27% | 5 |
| `21058:43856` | FIG-077 GameInfoRow featured [fa] | 0/0 | 1.23% | 0.98% | 97.26 |
| `21059:107` | FIG-078 GameListRow installed [fa] | 0/0 | 10.83% | 10.47% | 92.26 |
| `20229:129995` | FIG-088 SponsoredGameCard default [en] | 0/0 | 0.62% | 0.43% | 45.06 |
| `21033:135737` | FIG-088 SponsoredGameCard default [fa] | 0/0 | 2.96% | 2.07% | 116.24 |
| `18526:11871` | FIG-093 EventOfferCard default [en] | 0/0 | 0.95% | 0.95% | 5.39 |
| `21058:289` | FIG-093 EventOfferCard default [fa] | 0/-12 | 9.97% | 1.11% | 92.26 |
| `21058:2` | FIG-101 LeaderboardRow default [fa] | 0/0 | 6.23% | 4.12% | 57.18 |
| `21058:72962` | FIG-106 ReceiptCard base [fa] | 0/0 | 10.45% | 6.78% | 92.26 |
| `21058:74564` | FIG-122 ListRow.badge menu item [fa] | 0/0 | 3.05% | 3.04% | 75.69 |
| `21058:74554` | FIG-123 StatTile pink [fa] | 0/0 | 0.54% | 0% | 17.63 |
| `21059:885` | FIG-127 ChoiceRow default [fa] | 0/0 | 2.83% | 1.9% | 92.26 |
| `21059:896` | FIG-127 ChoiceRow selected [fa] | 0/0 | 3.79% | 2.35% | 92.26 |
| `21058:74534` | FIG-128 VerifyStatus inReview [fa] | 0/0 | 1.85% | 1.85% | 9.85 |
| `21058:74538` | FIG-128 VerifyStatus verified [fa] | 0/0 | 0.99% | 0.64% | 3.57 |
| `21059:949` | FIG-129 AddressSavedCard default (unselected) [fa] | 0/-18 | 5.84% | 1.56% | 92.26 |
| `21056:1577` | FIG-157 SignedInAccountCard default [fa] | 0/0 | 1.59% | 0.79% | 75.48 |

## Still to measure

L2: Radio Box, Mission Item/Card, Ad Section Header and Chat Message/Composer once code widgets exist; Quest Node/Segment if
they become standalone widgets; every FA set again after D-207 activates Kalameh.
