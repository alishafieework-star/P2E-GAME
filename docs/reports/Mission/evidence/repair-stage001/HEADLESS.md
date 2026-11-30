# Headless verification provenance

The standard `flutter test` CLI cannot connect to its localhost runner in this environment (SocketException errno10057).
The saved PowerShell runner compiles the current project and existing test bodies to a fresh Flutter kernel, then executes
the installed Flutter 3.47.7 Windows `flutter_tester` with the VM service disabled. It changes no security setting and opens
no network port. Its output requires an explicit zero-failure completion marker, not just an engine process exit code.

Run `./docs/reports/Mission/evidence/repair-stage001/run_headless_repair.ps1` from the repository. It requires the existing
SDK clone and normal product `build/unit_test_assets`. Source copies are restored only into ignored `.dart_tool/mission-repair`.
The Dart sources use the locally installed test_api Declarer/Suite implementation; dependency updates may require adapting
this verification adapter. Normal tests themselves remain ordinary Flutter tests and are not modified to depend on this runner.
The engine uses the normal product `test/flutter_test_config.dart` to load bundled fonts. The asset channel serves the normal
test bundle from disk synchronously. Golden tests are excluded and no golden baselines are created.

Coverage: Mission screen behaviors, sponsored codec, sponsored layout matrix, full Hub scrolling matrix, category rail
regressions, existing Mission geometry tests, all non-golden App Bar tests and the shared Games explanation regression.
Three capture cases add Sponsored/Hub screenshots and an existing Gift asset verification render; they are counted separately
as cases, not independent visual acceptance. The existing Gift asset was rejected as a different source variant and is not
used by Mission. The core shape comparison is diagnostic, not a permitted visual tolerance.

`capture_sponsored` renders a 402x354 section. `capture_hub` renders the actual MissionScreen with the decoded server page,
shared header and shared Navigation Bar at 402x874 and 402x2189. It supplies source-aligned 54/12 system insets but draws
neither native iOS status icons nor the gesture indicator. Navigation badge data is not injected into this capture host.
Media delivery is deliberately local to this renderer verification: the source Pool raster and known server media are put
into the image cache from original local files; HTTP delivery/authentication are not verified by these captures.

These captures and test results do not prove an Android APK build, real OS permission, input latency, Profile FrameTiming,
or full frame fidelity. The original Sponsored glyph and complete Bell/indicator artwork remain unavailable. Preserve the
missing-glyph slot; never infer or draw replacement artwork. Light rendering remains provisional where source twins are absent.
