# Settings Phase01 — Repair iteration01

Date:2026-11-29  
Status: PASS — final ordinary root run173448988Z and full-run172348351Z verified; D-236 visual acceptance recorded  
Owner authorization: D-234, “همیجا رفعش کن”, followed by continuing until Phase01 is complete. No failure waiver or Phase02 advancement.

## Sources consulted

Read both `settings-implementation-prd-v2.md` (Phase01/02 and common gates) and `settings-wireframe-navigation-audit-v2.md` (Account families/OPEN items) with the current Phase01 report. Their hashes remain301F893D648E2C45DE1F4289F634AEDACB8BCEE884FB77A098DE3C95DD7B4B6B and310D51040588116715FD9B3D2E95F0F624BE9BA914FABFFC5EB6977BF0C5D262. Scoped rules for tests/goldens, screens, app/platform, tokens/theme, DS, server ownership and localization were consulted. Existing unrelated work is preserved.

## Implemented repairs

- Settings tests inspect the native TextButton semantics node and X/Y scale independently. The previous maximum-axis assertion also measured unchanged Z=1, which cannot prove 2D press scale. No product press token was changed.
- Viewer Collections test covers all4 actual headers, including Shop, rather than an obsolete3 count.
- DS icon control expectation uses the approved generated press token0.97 rather than obsolete0.98.
- DS navigation test inspects the animated indicator (D-136) rather than the intentionally stationary outer hit control.
- ButtonStyle supplies consistent non-inheriting native text styles across text/icon-only transitions. Source typography/geometry are retained; the contract explains the native interpolation repair. Existing loading, source matrix, Gallery and DS tests must verify it.
- Embedded development services retain their startup and closers; stopDevFakeStack permits deterministic host/test teardown. The actual entrypoint test awaits startup/closure in runAsync, avoiding leaked HttpServer timers in FakeAsync. Normal process-lifetime hosting is preserved.
- Auth harness explicitly uses the requested Light theme despite product D-065 Dark. Conformance records the current D-144 checkbox rather than searching for the removed radio. New-email submission expects verification before password creation. Tap-envelope deferral uses an intentionally partial viewport fixture; product matrix still checks reachable full targets and does not force fully offscreen controls to auto-scroll.
- Auth product/composite golden tests now assert geometry, state, configured theme/direction, checkbox behavior and loading, while recording PNG/configuration evidence through product_capture.dart. This applies the current no-product-golden rule. Historical baseline files remain unchanged; no tolerant comparator or blanket baseline replacement was added. Existing source-conformance and integration tests remain active. Captures require human/source review and cannot pass visual acceptance automatically.
- Shell reviews checks the implemented GameFollowUpScreen/reviews/id. Ranking checks preserve module-owned backend ranks rather than equating a short Home module to its full chart. Media fixture checks resolve actual home/games asset roots.
- Shop capture output uses created workspace build directories instead of a former developer's personal path. Mission capture reads the same checked-in quest icon used by its catalog fixture. Coin assertions also inspect the current RichText implementation. No product content or success was invented.
- Home fixture correctly excludes its nonexistent AppBar wallet anchor from expected stops, keeping every actual subsequent stop assertion.
- Reel's source height becomes the existing minimum, allowing source-scaled/long text to grow. Original width/artwork/styles and the1x minimum remain. The preview matrix includes a long title so it exercises real feed content. Studio's2x footer now wraps reward/countdown/CTA using existing gaps; its1x Row is retained. Shop capture expectations now follow D-217's one-line amount/source card height instead of the obsolete extra18px wrap. The four Studio cases and real Shop capture pass their targeted rerun.

## Current runtime evidence and limits

The cache/reconnection/NOT_RUN statements below are historical diagnostics superseded by this paragraph and the current main report. The owner completed the public cache copy. Offline configuration kept the original lockfiles; generated package configs were normalized to absolute file URIs for this SDK's supported faster test runner. Figma reauthentication is resolved for ordinary read-only contexts/screenshots. The full DS suite passes619, full Viewer38, Settings regressions11 plus8 captures/4 font probes, and targeted Studio/Shop5. All three analyzers pass. Architecture/sync/content/token and final format checks pass. Exact logs, hashes and limitations are in `evidence/phase-01/local-verification-summary.json` and `settings-phase-01-report.md`.

The full root run recorded1293 passes/10 skips/20 failures before the last five Studio/Shop repairs. Fifteen actual HTTP socket failures require final ordinary external verification; they were not skipped or replaced. The final full verifier was prepared and requested once. No green whole-root result is inferred from the passing targeted run. Seven DS-only AppIcon sheets were intentionally refreshed for the already source-backed Social Leaderboard pair, then passed a full DS run and a second7-case no-update run. No product baseline was updated.

## Historical diagnosis (retained, not the latest status)

- Global `dart format --set-exit-if-changed .` was applied and then rerun: second exit0,855 files,0 changes. Logs: `evidence/phase-01/format-repair-applied.log` and `format-repair-verified.log`. The11 remaining mismatches after source repairs were ignored/generated build outputs; canonical formatter fixed whitespace there. No generated source mapping/rule was hand-edited. Future test runs may regenerate temporary build files; recheck after verification.
- Architecture checker PASS; agent sync check PASS (36 up to date); all Settings PowerShell scripts parse. Pure content boundary5 cases PASS.
- A later local HTTP probe was blocked by Windows socket error10057 connecting to127.0.0.1; this is not a new passing HTTP run or a diagnosed product regression. Earlier external HTTP evidence remains historical. Runtime checks must use an environment permitting ordinary local sockets.
- Read-only AppIcon comparison matches original208 cells across seven retained pairs after mapping the added Social Leaderboard pair (105 concepts /210 versions, instead of104/208). Source: `design/icons/supplements.json` and its read-only2026-11-16 export. Detailed result: `evidence/phase-01/appicon-supplement-baseline-comparison.json`. Besides the insertion,1–3 old glyph cells per sheet differ by2–36 pixels; these are not all proven identical or automatically acceptable. No baseline updated. The current full English Dark sheet was visually inspected; all concepts are present.
- The installed Flutter SDK was copied into ignored `.dart_tool/settings-flutter-sdk` without changing the installed SDK, locks or permissions. Its normal cache write succeeded; execution then failed because installed public Pub Cache files cannot be read and network resolution is unavailable. `prepare_local_test_cache.ps1` is ready for the owner to copy only public hosted package directories to workspace. `configure_local_test_cache.ps1` will then regenerate package configurations offline with unchanged enforced lockfiles; no dependency override or security change.
- The latest Figma read-only asset request returned requires reauthentication. Prior source evidence remains retained, but latest source-icon download/visual acceptance cannot be claimed. Owner reconnection was requested once; no writes were attempted.
- No repaired Flutter test, analyzer run or new image from this repair iteration has executed successfully yet. Previous full run remains131307326Z, with the recorded failures; source inspection does not supersede it.

## Remaining before Phase01 PASS

Review the final ordinary full run and repair any real remaining failure; obtain the specific row raster acceptance or fix the residual; record the required Help Center, switch-network and source-only My Games/Legal action answers. Source-specific badge/avatar/sheet incompatibilities are recorded for implementation before their Phase02 integration. D-234 does not waive failures. Help & Support modal trigger and new Light remain explicitly deferred by owner. Studio/Shop and the two new Settings tests are no longer pending runtime diagnosis.

The repair runner hashes the expanded repair source/test set before/after execution. No commit, push, Figma modification, phase PASS or Phase02 start occurred.

## Final ordinary-run repair and approved answers

Ordinary full run172348351Z completed with stable recorded source hashes: DS619, Viewer38, Settings11,8 captures,4 font diagnostics, actual HTTP boundary, format/architecture/sync all pass. Root has1312 passes/10 skips/one bootstrap failure; root analyzer has14 duplicate scoped-provider warnings from7 Mission test helpers. These replace the older local15 socket-boundary failures as the current evidence.

The release-entrypoint test now explicitly seeds SharedPreferences onboardingSeen=true and requires AuthEntryScreen. This removes the unresolved native-plugin preference dependency without changing production startup. Seven Mission helpers own explicit root ProviderContainers with test disposal, replacing helper-nested ProviderScope construction rather than suppressing lint or changing generated product dependencies. All38 affected test cases pass locally; local root analyzer and format exit0. The requested -RootGateOnly run will supply ordinary full-root verification and write the protected generated rule copies; local sync write remains correctly blocked by .agents access.

D-235 records the approved network Retry policy and My Games/Legal routes, and the owner's instruction to keep Help & FAQ disabled without adding Help Center. D-236 accepts only the shown standard-row low raster residual with source500/metrics unchanged. No owner behavior or visual answer remains pending for Phase01. The separate Help & Support trigger, new Light and later KYC/chart decisions retain their deliberate deferrals. Phase01 still awaits the final root/sync gate; no Phase02 start or overall goal completion is claimed.

## Final closure — PASS

Ordinary final run173448988Z finished:1313 root tests pass,10 existing opt-in/deferred tests skip,0 failures; root analyzer No issues found; format856 files/0 changes; architecture, sync write and sync check all exit0 (36 generated files up to date). SourceCodeStable=true. Joint review with full run172348351Z's DS619/Viewer38/Settings11/HTTP/captures evidence and D-236's specific low visual acceptance closes every Phase01 gate. Historical pending/NOT_RUN paragraphs above do not describe the final state. Phase02 is eligible to start after reading the passed main report and both mandatory source documents. No Phase02 frame has been implemented or accepted by this closure; the ten-phase goal remains unfinished.
