# Phase01 verification entrypoint

Run from a normal Windows PowerShell with access to the installed Flutter SDK and generated agent directories:

```powershell
& 'D:/projects/My-Game/tool/settings/run_phase01_checks.ps1'
```

The default SDK root is `D:/tools/flutter`. If the installed SDK is elsewhere, pass `-FlutterRoot` with that actual path. The script uses the installed Dart executable/Flutter tool snapshot directly, preserving normal cache permission checks. It does not install an SDK, fetch dependencies, modify permissions/security, skip a lock, commit or push.

Each execution writes a distinct directory under `docs/reports/setting/evidence/phase-01/runs/`, containing command logs, `results.json`, and any successfully captured Flutter PNGs/case JSON under `runtime/`. All checks are attempted so environment failures are visible independently. A nonzero exit or `CHECKS_INCOMPLETE` is not a pass. Even `CHECKS_PASSED_REQUIRES_VISUAL_REVIEW` is not phase acceptance.

The runner hashes the row, generated tokens, key renderer/style/font-test dependencies and original local Person SVG before and after execution. A changed dependency keeps the check result incomplete. Compare those hashes to the current files when reviewing a later run; stale captures do not verify a newly edited implementation.

The capture test uses bundled fonts and the product Dark skin. The direct reference pair is:

- Figma source: `evidence/phase-01/source/23168-224146.png` and provenance JSON.
- Flutter candidate: `<run>/runtime/en-374-1x.png` and case metadata.

The source crop includes the parent's top-corner mask/page background. The fixture reproduces that context outside the row component. Inspect text, icon, slot geometry, paint and clipping; do not excuse a mismatched icon just because its logical name is Person. The remaining seven captures check locale, scale and width robustness; they are not additional Figma-approved visual variants. New Settings Light is explicitly deferred.

Review `account_menu_item_test.dart` results as well: captures alone do not prove activation, focus, semantics, disabled behavior, Reduced Motion or sensitive-metadata handling. Review actual common-handler HTTP and account-boundary logs separately from platform/provider/session lifecycle behavior.

After a real run, update `settings-phase-01-report.md` only from observed results, fix failures and reverify affected checks. Preserve other work's formatting changes. Do not advance to Phase02 until the PRD gate is evidenced, and do not create product golden baselines from these images.

For a repair iteration after the complete suite has already been recorded:

```powershell
& 'D:/projects/My-Game/tool/settings/run_phase01_checks.ps1' -FoundationOnly
```

This runs the changed foundation checks, explicit Settings functional tests, the eight row captures, root analyzer diagnostics and four diagnostic label-weight images under `runtime/font-probe/`. It does not rerun the full root/DS/Viewer test suites or declare full checks passed. The font probe preserves the source-declared500 token and investigates renderer/font selection; it does not authorize selecting a different product weight by eye. Native command output/error are captured directly as UTF-8 so PowerShell5 stderr warnings cannot corrupt a log or hide the actual exit code. `active-check.json` records the current child process ID while a command is running.

For the subsequent interaction-test and Viewer pubspec repair only:

```powershell
& 'D:/projects/My-Game/tool/settings/run_phase01_checks.ps1' -RepairsOnly
```

This runs the portable/format checks,11 explicit Settings test definitions, root analysis, Viewer analysis/tests and agent sync check. It skips the already recorded row captures/font probes and the unchanged full root/DS suites. The Viewer run verifies whether its repaired font-bundle flag permits tests to start and pass; no pass is assumed. `expectedCaptureCount:0` and `captureSetComplete:null` identify this nonvisual mode. All-required-checks and phase acceptance remain false regardless of selected-check success. Do not combine the two focused-mode flags. The PowerShell parser has checked the new branch; its Flutter commands still require an external permitted execution.

## Local cache execution (2026-11-29)

The owner completed `prepare_local_test_cache.ps1`. `configure_local_test_cache.ps1` then resolved offline with the original enforced lockfiles, and `normalize_local_package_paths.dart` regenerated package configs with absolute file URIs for this SDK's faster runner. The installed SDK and global cache were not modified. These setup steps are complete; do not ask for the public cache copy again.

Supported local runner: invoke the unmodified workspace Flutter tool with `test --no-pub --experimental-faster-testing` and at least two test files (or the full suite). Its isolate channels permit actual widget tests here. Process-local APPDATA, PUB_CACHE, FLUTTER_ROOT and ANALYZER_STATE_LOCATION_OVERRIDE point to workspace tool state. No analyzer plugin or required test is disabled. Ordinary runner WebSockets and real HTTP clients still encounter the sandbox socket boundary; use the ordinary external full entrypoint above for final mandatory verification. The latest local summary records exactly which suites passed and which root failures remain unverified.

The completed ordinary full run172348351Z verifies HTTP, Settings, DS619 and Viewer38, but leaves bootstrap and14 scoped-provider diagnostics in root. The final repair now passes38 local cases and local analysis. The latest requested invocation is:

```powershell
& 'D:/projects/My-Game/tool/settings/run_phase01_checks.ps1' -RootGateOnly
```

This runs the entire ordinary root analyzer/test suite, global format, architecture and canonical agent sync. It avoids repeating unchanged DS/Viewer/captures/HTTP tooling. The root suite still includes its real HTTP regressions. Its0-capture focused result is not an all-project pass by itself: review it with full run172348351Z and current source hashes. Existing no-update golden evidence remains retained. Only one focused-mode flag is allowed. The script parses successfully. Do not call an unstarted run active or infer completion from a cache-copy message.

## Reviewed completion

Final root-gate run173448988Z completed with all selected checks exit0 and stable recorded sources. Review with full run172348351Z confirms every mandatory root/DS/Viewer check and the independent Settings/HTTP/capture checks. The main report is PASS with D-236's bounded visual acceptance. No further manual execution is pending for Phase01. A focused results.json intentionally does not rewrite the prior full run or declare phase acceptance; the separate reviewed acceptance record supplies that judgment.
