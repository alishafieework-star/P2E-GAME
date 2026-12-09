# P3 progress (Identity and parity harness)

## Slice 1 (2026-12-07): DesignSource, ComponentSource, Resolver, Button size parity

- `tool/registry/identity.dart` generates `identity/generated/design_source.g.dart` (`DesignSource`: Master key + five legacy keys) and `component_source.g.dart` (`ComponentSource.legacyToMaster`, 90 Button variants). `--check` supported.
- 25 legacy file-key literals (non-7PGT) replaced by `DesignSource.legacy*FileKey` in 18 clean files. R-ID-01 451 -> 426. Not touched: 3 literals in locked `player_profile`, 1 in generated `mission_tours.g.dart`, 2 in generated `icon_registry.g.dart`.
- `design/registry/master-variants.json`: read-only Master capture (`get_metadata`, 2026-12-07) of the 9 Button / Icon Button sets (FIG-001..009): set ids, variant ids, names, sizes.
- Finding: all 45 legacy Dark variant ids exist unchanged in Master with the same set id and type. The 45 Light ids do not exist in Master (Light/Dark is a variable mode there), so Light legacy ids resolve to the same Master variant as their Dark twin. Master variants carry a Language axis (EN/FA); legacy specs are EN, so EN is the target. FA variants are in the capture, not yet mapped.
- `ElementIdentity.resolved(...)`: resolves the design reference from `ComponentSource`; falls back to the legacy reference when Master has no variant. `AppButton` uses it, so Inspector descriptors for Button now show the Master fileKey and node id (+ `figmaLegacyVariantId`).
- `apps/design_system_viewer/test/figma_parity/button_master_size_test.dart`: T3 size (+-0px height) for every Button variant x Dark/Light against the Master capture: 181 tests green. Runs in CI with the viewer tests.
- Pixel parity (T3 mismatch <= 1 percent, DeltaE <= 2) needs per-variant Master PNGs: not downloaded yet (awaiting owner approval to download the files into `design/figma/`).

## Slice 2 — Master Button renders and pixel parity harness (2026-12-07)

Read-only Figma access (owner-approved). 50 EN Button variant PNGs (FIG-001..009, Master `7P9rKyX2Qketzjwwah4peT`)
downloaded via `get_screenshot` into `design/figma/2026-12-07_button-renders/` with `manifest.json` (sha256, size).
Render mode (scale, effects, theme) is **unverified**; `design/figma/LATEST` is untouched. The Master PNGs bake in the
page background `#0a0a0a`; both sides are composited over it.

Harness: `apps/design_system_viewer/test/figma_parity/button_master_pixel_test.dart` (DPR 1, bundled fonts, Dark skin,
label/icon mask, size ±0px, per-pixel ΔE76 ≤ 2, mismatch ≤ 1%). Regenerate the baseline with
`flutter test --dart-define=PARITY_WRITE=true test/figma_parity/button_master_pixel_test.dart`.
Variants that miss T3 are recorded in `button_pixel_baseline.json`; the test is a ratchet (size drift or +0.25pp fails).

Result: **5 of 50 variants meet T3**, 45 are recorded deviations. Findings (no appearance change made, OD-03 / separate PR):
- Dark Filled: Master `#00a6f4` (blue) vs code `#ffffff` — all sizes/families, ~93–99% mismatch. High (visual), owner decision.
- Tonal: Master Small/Medium Fill `#262626`, Large Fill `#171717` (code `#171717`): Master is inconsistent between sizes. Erratum candidate.
- Hug Medium/Large Button width is 1px narrower in code (−1×0); Small and Fill/Icon sizes match.
- Outlined/Text/Disabled/Icon: residual 1–9% edge/anti-aliasing mismatch; to be reduced in the P4 Button cycle.
- Gradient variants (`19889:*`) have no code variant.

## OD-03 input recorded: Button Filled color (2026-12-07, owner asked to record)

- Master Filled Button (all 3 sizes × Fill/Hug/Icon, EN) renders `#00a6f4`; code Dark Filled renders `#ffffff` (legacy
  Development copy `7PGTHT5…`). Measured mismatch 93–99% for every Filled variant (`button_pixel_baseline.json`).
- This is a visible appearance change, so it belongs to **OD-03** (`12-risks-and-owner-decisions.md`, decision before the P4 Button
  cycle). Options: (a) Master wins, (b) the current look is registered as an extension, (c) case by case with Before/After.
  Recommended: (c). No code was changed.
- Related: E-150 (Master Tonal inconsistent between sizes). Both must be answered before P4 Button starts.
- Open question for the owner: is the Master PNG render mode Dark? Outlined/Disabled match Dark pixel-for-pixel, Light does not.

## Slice 3 — Persian (Language=FA) Master twins (2026-12-07)

Master Button sets carry a Language axis. FA twins exist in 6 of 9 sets (Small/Medium Fill Button, Small/Medium Button,
Medium/Large Icon Button: 30 variants, no Gradient mapped) and are missing in Large Fill Button, Large Button and Small
Icon Button. `tool/registry/identity.dart` now also generates `ComponentSource.legacyToMasterFa` (60 legacy ids = 30
Master twins × Dark/Light) and `resolveLegacyFa`. `ElementIdentity.resolved(persian: true)` points at the FA node when it
exists, else at the EN node with `figmaLanguage = "EN (no FA twin in Master)"`; `AppButton` passes `persian` from the locale.
Evidence: FA frame heights equal the code (±0px) for all 60 ids (`button_master_size_test.dart`). Not done: FA pixel parity
(needs FA PNG downloads, not yet authorized) and the 3 sets without FA twins (Master gap, candidate designer request).

## Slice 4 — FA pixel parity (2026-12-07)

30 Language=FA Master PNGs (Gradient excluded) downloaded read-only into `design/figma/2026-12-07_button-renders-fa/`
with `manifest.json` (render mode unverified). Harness: same file, suite `[fa]` renders under locale `fa` (RTL);
baseline `apps/design_system_viewer/test/figma_parity/button_pixel_baseline_fa.json`.

Result: **0 of 30** FA variants meet T3 (all recorded as deviations, ratchet active). Findings:
- Master FA labels are the placeholder "Text Label" (Latin), icon mirrored to the end side; no real Persian copy is drawn in Master.
- Hug frames differ from the EN twin in Master: Small Button FA is 120px wide (EN 112), Medium Button FA 138px (EN 129).
  Code hugs to content, so it is 8px (Small) and 10px (Medium) narrower than Master FA. Fill and Icon sizes match.
- Filled/Tonal show the same colour deviation as EN (E-150 and OD-03); Outlined/Text/Disabled: 1.7–18% mismatch, mostly
  the width gap on hug variants (18% on Small Button FA Outlined).
- Master has no FA twins for Large Fill Button, Large Button, Small Icon Button (designer-request candidate).

R-136 recorded (designer request): missing FA twins for Large Fill Button, Large Button, Small Icon Button, and the FA hug-width question.

## Correction (2026-12-08, W5)

The Slice 4 FA runs rendered LTR: `MaterialApp` had no `fa` in `supportedLocales` and fell back to en. Fixed in the harness
(D-444); FA values re-measured in RTL moved by 0.1–1pp. The harness also composited premultiplied pixels as straight alpha (fixed, D-444): Button EN now passes 9 of 45 and FA 1 of 30 at T3. See `p6-w5-parity-cycle.md`.
