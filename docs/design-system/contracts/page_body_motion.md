# Page body motion lifecycle

D-145 and D-205/D-212 own the existing choreography and generated timing tokens. D-371 repairs lifecycle without changing its visual frames, layout metrics, API or source mapping.

PageBodyMotion always retains AnimatedBuilder → IgnorePointer → Opacity → Transform → caller child. Its idle transform is identity and opacity is one, so Flutter needs no opacity layer at rest. The wrapper must never replace that hierarchy with its raw child when motion completes, a nested scope becomes unavailable or Reduced Motion changes. The caller's editors, chart controllers, camera owners, scroll and provider listeners remain mounted.

AuthTransitionRoute also retains its PageMotionScope when Reduced Motion is active. It supplies completed/dismissed animations rather than removing the scope. Directional shifts, page-bar visibility, outgoing hit-test suppression and all existing timing/easing remain unchanged.

No new public variant, design value, Gallery artwork or golden baseline is introduced. Existing Account transition tests validate the choreography and geometry. Actual AccountContentPage/PageScaffold regression validates one mount for Intro hero, Play stats, achievement progress and Storage ring through entry, same-value rebuild and child-route return. Reduced Motion remains instantaneous.
