# Games tour motion repair

Owner-approved scope: all seven Games tours; Home unchanged. D-220 records timing. This folder holds read-only source evidence and the owner's before images. No after image or successful Android playback is claimed.

## Implementation

- Parallel 450ms easeInOutCubic native vertical scroll and focus position/size; source corner radii interpolate on that timeline.
- Old message fades out over 100ms concurrently. The next message appears over 160ms after arrival. Its placement updates while invisible.
- Finite section preparation replaces exploratory jump-scrolls and keeps existing scroll/controller/module identities. Nested shelves keep their offsets.
- Next is locked while moving. Skip, account changes, route cover and disposal cancel owned work. Returning to a covered route restores its current stop; missing first-layout targets do not consume completion or cause a frame loop. Reduced Motion resolves immediately.
- Games steps 5 and 13 highlight the first server-selected compact/studio card. Studio step 4 highlights list content without its header. These anchors correct source/target mismatches independently of motion.
- Figma-derived two-ring geometry stays inside safe edges. Tour-Tip uses the source padding/radius/body style, compact progress and same-row end-aligned actions. Button height is constrained to the source 34 at 1x without modifying global Button behavior.

## Source evidence

- `games-last-step.png`: Figma Games 13/13, `23115:80779`.
- `games-tip.context.txt` / `.png`: full Tour-Tip `23115:80785`; 370x136 on the 402 viewport, padding 12, radius 16, progress 212x4, buttons at end.
- `studio-step-four.context.txt` / `.png`: Studio 4/8, `23115:85071`.
- `focus-ring.context.txt` / `.png`: section ring `23115:85076`; outer/grey radii 28.5/25.5, strokes 1/1.5.
- `games-first-card.png` and `first-card-ring.context.txt`: Games 5/13 `23115:78157`, focus `23115:78162`; 120x204 card, 137x221 ring, radii 24.5/21.5.
- `owner-*.png`: supplied before screenshots; build identifier unknown.

Sparse Games frame responses were followed by full child contexts and separate whole-frame screenshots. Figma was read-only. Temporary asset URLs are omitted from the archived contexts. Original tooltip arrow and step-marker stroke exports remain unavailable locally because outbound asset downloads fail. The original arrow is not replaced with a different icon or redrawn. Marker layout is corrected, but exact SVG stroke parity remains pending. Other target-specific radii and missing Light twins are provisional.

## Validation status

Architecture, generated-token consistency, focused Dart formatting and diff-whitespace checks pass. Prepared tests: six transition/cancellation cases; 32 message layout cases (locale/theme/scale/width); two pixel checks for side borders; 56 seven-tour matrix cases covering all 43 stops across the eight locale/theme/scale combinations. Existing Home tests are included in the intended regression run. These test bodies have **not executed successfully in this environment**.

The repository-wide non-writing formatter inspected 826 files and still lists 14 existing/unrelated differences, including build artifacts and Home tests. Focused repair files are formatted. No unrelated source was reformatted, and generated agent-copy drift remains open.

Root, Design System and Viewer analyze/test attempts fail before analysis or suite execution because Flutter tries to obtain its `test` tooling dependency from unreachable pub.dev (exit 69). Direct analysis also fails writing the restricted analyzer state directory. Direct frontend compilation cannot read Pub-cache dependencies such as flutter_riverpod, shared_preferences, go_router and crypto; cascading compiler errors are not a valid build result. Two source-level issues exposed during inspection (ScrollCacheExtent import and AnimatedBuilder callback arity) were corrected, but a successful complete compile is still required. Current validation logs are summarized in `validation.txt`.

ADB sees `emulator-5554`, and `sys.boot_completed` is 1. The emulator is left running. This is no longer an ADB/boot blocker. No fresh repair APK was installed because compilation is blocked. No frame-timing percentile, video or device visual approval is claimed. An older APK is not used as evidence for this repair.

## Next acceptance loop

Restore ordinary read access to the existing locked dependency versions and usable package tooling; do not change dependency versions or disable lints. Run the targeted tests and full seven-tour matrix, plus Home regression; run independent root/package/Viewer analysis and tests. Then build the product with `config/dev-emulator.json`, use external host mocks, record Hero-to-card, last Games and Studio list transitions, compare start/middle/end frames with this source, and measure UI/raster timing. Keep every failed comparison open and repeat against the next build. Only after those steps can runtime smoothness and visual parity be accepted.
