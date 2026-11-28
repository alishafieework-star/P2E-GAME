# Games tour presentation and motion

Feature-owned presentation, not a public Design System widget. Status: provisional pending runtime and source-asset acceptance. Home retains its independent HTML implementation. D-220 owns engineering motion; it does not claim Figma animation.

## Source and identity

Read-only file `fIJ70UuEUkL93YMFsNeket`, Games step 13 `23115:80779`, Tour-Tip `23115:80785`, Studio step 4 `23115:85071`, Tour-Tip `23115:85077`, Focus Ring `23115:85076`. Games step 5 `23115:78157` and Focus Ring `23115:78162` show the first 120x204 compact card, with a 137x221 outer ring, rather than the full section. The sparse Games frames were followed by full child context and separate whole-frame screenshots before editing appearance. Evidence: `docs/reports/Games-page/implementation/tour-motion-20261128/`.

`tour.games.message` / `tour.message` and `tour.games.focus` / `tour.focus-ring` expose ElementIdentity. Existing `tour.games.skip` and `tour.games.next` Button identities remain. The message takes display-ready title/body/button labels, step/count, `GamesTourProgressSize { compact, regular }` and callbacks. The focus widget takes outer ring bounds, `GamesTourFocusShape { section, compactCard }`, the previous shape and motion progress. Source corner radii interpolate on the movement timeline. Neither widget reads providers, repositories or localization.

## Source-backed appearance

Tour-Tip is 370 wide on the 402 source viewport, with 12 padding, 16 radius, 4 body gap and 14 footer gap. Its gap from the outer focus ring is 17.5 (Games tip bottom 474 to ring top 491.5; Studio ring bottom 558.5 to tip top 576). Title: English/Baseline/Title-Small, Outfit 600 18/24 tracking -0.72. Body: English/Variant/Body-Medium, Outfit 500 14/18 tracking -0.56. Surface Container/Base and On Surface/Emphasis/Base supply paints.

Games has thirteen compact markers: inactive/done layout width 10, active 20, gap 6, height 4, yielding 212 total. Studio uses 16 for non-active markers. Source footer is one row: progress at directional start, Skip and Next/Got it at end, Button gap 6. Its source Button visual height is 34, rather than the baseline Button's 36; a generated, scale-aware maximum-height constraint composes the existing component without changing global Button geometry. Skip uses Surface Container/Low and On Surface/Base; Next uses the existing accent Filled Button. Keep native Button focus, semantics and its layout-neutral touch envelope. At smaller widths/scaled text, scale down the decorative progress strip into remaining space and allow only the action group to wrap as needed; do not clip or shrink interface text.

The original marker SVG strokes and the tooltip-arrow SVG are returned as temporary asset URLs. Downloads currently fail on outbound network access. Existing marker primitives retain their measured layout; no replacement arrow is drawn. Their exact artwork is an open visual difference, not approved asset parity.

Focus Ring section source: target radius 20, outer radius 28.5, grey outer radius 25.5. Compact Card source: target radius 16, outer 24.5, grey 21.5. Both use outer padding 8.5; outer blue 1, grey 1.5, grey inset 3. Dim cutout follows the grey outer edge. Resolve Outline/Base and Action/Accent. Strokes are drawn inside their bounds. Constrain the outer ring to the existing 6px tour edge token, including full-width targets. Other target-specific radii and Light twins remain provisional. Games steps 5 and 13 target the first server-selected shelf card via a stable structural anchor, without hard-coding a game/studio id. Studio step 4 targets the game list content, excluding its section header, matching the source.

## Behavior

Generated `GamesTourMotion`: 450ms easeInOutCubic movement, 100ms outgoing fade concurrent with movement, 160ms incoming fade after arrival. Reduced Motion skips both animations. The old tooltip remains at its own location while fading; it is never dragged with the ring. Its semantics and pointer input are excluded at zero opacity; the overlay exposes dismiss semantics throughout. Native scroll activity and the focus controller start together with the same duration/curve; live anchor projection accounts for the remaining scroll delta. Only the focus notifier/paint and message opacity animate, not page providers/content.

`TourLayoutScope` in shared/tour supplies preparation only to finite section scrolls. Features do not import the tour. It changes cache extent without replacing widget/controller identities or touching nested shelf offsets. The cache sum stays finite. Missing targets are skipped without scanning; before the first real layout the tour waits for metrics instead of persisting a false completion. Account change, Skip, route cover and disposal invalidate operation ownership and cancel owned native scrolling. Persistence remains account/tour scoped.

## Verification contract

No product golden baselines. Tests must check intermediate ring position/size while scroll is incomplete, both opacity phases, final anchor overlap, safe edges, unchanged horizontal offset and page build count, repeated Next, Skip/account/disposal cancellation and Reduced Motion. Footer geometry at 402 English Dark 1x: 370x136 card and 212x4 progress, same-row actions. Cover fa/en, Light/Dark, 1x/2x and 320/402 message widths. All 43 stops are exercised in the seven-tour locale/theme/scale matrix. Android recording and frame timing remain required for visual/performance acceptance.
