# Settings v2 — Phase 01 report

Date: 2026-11-29  
Phase/title: 01 / Source, reusable foundation and verification harness  
Overall: PASS — bounded Phase01 foundation, approved low visual deviation and all mandatory checks verified  
Previous report read: `settings-preflight-report-v2.md`, SHA256 `BB9BDBE2266F961D62157C71B646A6F09E6E6467019E15B80A586D9A75BF0067`  
PRD consulted: `settings-implementation-prd-v2.md`, Phase01/02 and common gates; SHA256 `3A7F55978389E2CF7C0F75A618643E478EB1903E82B63C99F4A2DD7AEC5A81E2` (updated for D-235/D-236; original consulted revision301F893D648E2C45DE1F4289F634AEDACB8BCEE884FB77A098DE3C95DD7B4B6B)  
Navigation audit consulted jointly: `settings-wireframe-navigation-audit-v2.md`, sections4/5/6.1–6.2/7/8/9; SHA256 `310D51040588116715FD9B3D2E95F0F624BE9BA914FABFFC5EB6977BF0C5D262`  
Applicable decisions: D-229–D-236; D-048/D-060, D-067, D-136, D-184/D-185, D-205/D-212.

## Current outcome

Phase01 is PASS after evidence review, not merely script completion. Ordinary full run [172348351Z](evidence/phase-01/runs/20261129T172348351Z/results.json) passes Settings11, captures8, font probes4, DS619, Viewer38 and real HTTP checks. Its last root bootstrap/lint failures were repaired; ordinary final run [173448988Z](evidence/phase-01/runs/20261129T173448988Z/results.json) passes the entire root suite1313 tests with10 skips, root analysis, global format, architecture and generated-agent sync. Both runs preserve their recorded source hashes. [Source continuity](evidence/phase-01/final-repair-source-continuity.json) confirms the recorded DS/Viewer runtime source was unchanged after the full run. The two runs jointly satisfy the mandatory repository gate; neither historical failures nor focused results were silently waived.

Source review and visual acceptance are distinct from passing tests. The owner explicitly accepted the specific low-severity raster residual in D-236, with source500/metrics preserved. Phase02 action answers are recorded in D-235: keep Help & FAQ disabled for now without building Help Center, retain the active account/open Sheet with Retry after switch-network failure, and use confirmed My Games/Legal destinations. All earlier D-232/D-233 answers remain in force. Phase02 has not started. No final Settings frame or route is claimed migrated by Phase01. All Figma access was read-only. No commit or push was made.

This report supersedes the obsolete cache/NOT_RUN statements in the [archived report](evidence/phase-01/report-before-local-verification.md). Original logs and failed attempts remain retained. See [repair iteration01](settings-phase-01-repair-01.md) for diagnosis and implementation changes.

## Implementation and ownership

- `lib/features/player_profile/src/domain/account_menu_content.dart` and `src/data/account_menu_content_codec.dart`: immutable nullable server display fields and strict optional-field decoding. Missing values stay unknown, supplied zero/false stay known, and diagnostics do not expose values. No sample defaults or authentication authority. Provider/page integration belongs to Phase02.
- `src/presentation/widgets/account_menu_item.dart`: Level2 single-owner feature composition, using existing DS PressAction/AppIcon. Display inputs and callbacks only; directional layout, content scaling, keyboard/disabled semantics, existing row press motion and provisional ElementIdentity without account text. The production page is still unwired.
- Scoped source `design/figma/2026-11-29_settings-menu-item-instance/`, generator `tool/tokens/generate_settings_menu_item.cjs`, generated metrics/text and DS barrel export. Generated source is never hand-edited. This is not a complete canonical DS snapshot or a LATEST update.
- [Instance contract](../../design-system/contracts/settings_menu_item_instance.md), [component ledger](settings-component-ledger-v2.json), [route ledger](settings-route-migration-ledger-v2.json) and [Phase02 mock scenarios](settings-phase-02-mock-scenarios.md). The ledgers inventory89 source representations in28 families; they are not runtime completion claims.
- DS native ButtonStyle interpolation repair retains source typography and existing Gallery/identity/spec. Its Gallery-backed golden and loading/source tests pass in the619-test run. The new AccountMenuItem is a feature widget, not a public DS widget requiring a new DS Gallery family.
- Viewer material-font configuration and Gallery count assertions are repaired. The full Viewer suite now executes and passes38 tests.
- Auth/bootstrap, Games/Studio, Shop and Tour test/product repairs are owner-authorized by D-234. Existing unrelated Mission/router/localization work is preserved. No unrelated baseline reset occurred.

## Source — PASS for the scoped Phase01 foundation

Read-only current context is retained in [foundation recheck](evidence/phase-01/source/current/figma-foundation-recheck.json) and [compatibility review](evidence/phase-01/source/current/foundation-compatibility.md). The standard-row source remains unchanged:56 minimum height,18/16 padding,14 gap,24 icon; `English/Variant/Body-Large`, Outfit500,16/20, tracking-4%, On Surface/Emphasis. The generated tokens agree.

The ledger deliberately rejects unsafe reuse: the new tonal badge has Palette/Primary paints unlike the old badge; v2 sheet radius24 differs from AppSheet28; avatar48/22 has different line/tracking and switch avatar40/18 lacks an exact old size. Existing AppSheet route motion can be reused independently of its old surface. These source-specific compositions require contracts and implementation before their Phase02 integration; they are not certified as compatible or silently restyled globally. No final composition from Phase02 is delivered in this report.

The original local Person SVG remains the registry's Figma-exported artwork. No redrawn or Material icon was substituted. Direct latest SVG byte equivalence is unverified: asset transport failed DNS and the targeted read-only Plugin export was rejected by automatic approval review. Ordinary connector context/screenshots work; no reconnection request or repeated rejected action is needed.

## Visual — PASS with the bounded owner-accepted low deviation (D-236)

Direct pair at374x56/DPR1/Dark/en/1x:

- [Figma23168:224146](evidence/phase-01/source/current/23168-224146.png), SHA256 `6EAD01A77A9FCCB9298102E7C93CCEB3670D075E8CC54472B5ED651E53C690FC`.
- [Latest Flutter](evidence/phase-01/local-verified-runtime/en-374-1x.png), SHA256 `A9940A5190A15CE8941C1BA43E67C3C455B0CBF38E66A0ADD051E1F316D64BC6`. Its hash is identical to the earlier independently captured image.

Eight new actual PNG/JSON pairs are in [local-verified-runtime](evidence/phase-01/local-verified-runtime/): en/fa,374/700,1x/2x. Geometry, text wrapping, source dimensions and directional order pass tests; images retain readable unclipped content. Other cases are robustness evidence, not invented Figma variants. Only the English374/1x case has a direct source twin. The fixture's first-row parent corners/background are contextual, outside the row contract.

The retained [pixel measurement](evidence/phase-01/source-comparison-first-run.json) finds567 changed pixels of20944:425 text,76 icon and66 other edges. [Font probes](evidence/phase-01/font-probe-comparison.json) compare400/500/600/700;500 is closest and is the source-declared weight. Runtime text appears slightly heavier. The cause is not proven; it is not described as an established renderer issue or Figma error. No weight or comparator tolerance was changed. After viewing the exact pair, the owner accepted only this low residual under D-236. No future frame, alternative weight or global tolerance is accepted.

The AppIcon DS-only sheets were intentionally refreshed for the existing source-backed Social Leaderboard pair (105 concepts/210 versions). [Original-cell comparison](evidence/phase-01/appicon-supplement-baseline-comparison.json) records the208 prior cells and the small additional edge differences; no blanket update was used. The full DS run then passed without updates, and a second7-case AppIcon verification also passed without updates. Owner review status remains D-047; passing reference comparisons alone does not certify new Settings screens. Product-screen historical baselines were not regenerated.

New Settings Light is DEFERRED_BY_OWNER under D-231. Existing Light regression coverage remains active.

## Functional — PASS for the implemented foundation

[Fresh explicit Settings/capture run](evidence/phase-01/local-settings-verified.log):23 passes, exit0, consisting of5 data cases,6 row interaction/layout cases,8 captures and4 font diagnostics. The row cases cover exact/directional geometry, long Persian2x growth, active/disabled callbacks, keyboard and disabled semantics, normal press X/Y scale with unchanged layout size, Reduced Motion and sensitive-text exclusion from identity.

The repaired semantics handle is disposed within the test body. The scale test measures X/Y, not getMaxScaleOnAxis whose unchanged Z axis obscured actual2D shrink. Neither repair changes approved product motion.

[Portable content cases](evidence/phase-01/local-content-final.log) pass5 cases. The fresh external [real HTTP probe](evidence/phase-01/runs/20261129T172348351Z/mock-http-boundary.log) passes3 scenario groups through HttpAccountMenuGateway and existing DevOtpApi/DevMissionsApi handlers: absent/invalid credentials rejected, independent authenticated clients, revokingA preservesB. The complete ordinary root run also executes the HTTP tests successfully; the prior sandbox10057 boundary is not an outstanding product failure.

Remembered-account roster/provider lifecycle, actual page controls, delayed/stale responses, account handoff and cache/session teardown remain Phase02 obligations. Scalar decoder tests and the HTTP probe do not prove those future behaviors.

## Motion/accessibility — PASS for the implemented foundation

Existing D-136 row feedback and Reduced Motion pass the explicit row tests. The source geometry is unchanged while pressing. Keyboard activation and disabled semantics pass;2x content grows and RTL order is directional. Page push/pop560/380 and shared AppSheet motion remain approved under D-230; their actual new page/sheet integrations await Phase02. Dedicated KYC/chart motion is not invented and will be coordinated in its owning later phase.

## Automated checks — PASS (reviewed aggregate of full run and final root repair run)

Local runtime uses an unmodified workspace copy of Flutter3.47.7/Dart3.13.5 and the owner-copied public dependency cache. Offline resolution enforced original lockfiles. Generated package configs use absolute file URIs for this SDK's faster runner. Original SDK/cache/security/ACLs were not changed. Process-local APPDATA and analyzer-state paths are writable workspace tool state.

- PASS root analyzer: [local-root-analyze-final.log](evidence/phase-01/local-root-analyze-final.log), exit0, No issues found. Analyzer plugins remain enabled; none were disabled to obtain a pass.
- PASS DS analyzer: [local-analyze-1.log](evidence/phase-01/local-analyze-1.log), exit0.
- PASS Viewer analyzer: [local-analyze-2.log](evidence/phase-01/local-analyze-2.log), exit0.
- PASS full DS: [local-ds-verified.log](evidence/phase-01/local-ds-verified.log),619 passes, exit0, no golden updates.
- PASS full Viewer: [local-viewer-isolates.log](evidence/phase-01/local-viewer-isolates.log),38 passes, exit0.
- PASS Settings/captures/font: [local-settings-verified.log](evidence/phase-01/local-settings-verified.log),23 passes, exit0.
- HISTORICAL local root: [local-root-full.log](evidence/phase-01/local-root-full.log),1293 passes,10 skips,20 failures before Studio/Shop repairs. The5 genuine Studio/Shop cases were repaired and [targeted rerun](evidence/phase-01/local-studio-shop-repair.log) passes5. External full run172348351Z subsequently supersedes its15 socket failures with actual passing HTTP execution.
- HISTORICAL ordinary full root172348351Z:1312 passes,10 skips,1 bootstrap failure and14 scoped-provider warnings. All non-root commands pass, including DS619, Viewer38, Settings11 and the actual HTTP probe. The final test-fixture repair follows this run.
- PASS final ordinary whole-root verification: [test-root.log](evidence/phase-01/runs/20261129T173448988Z/test-root.log),1313 passes,10 skips,0 failures, exit0. [Root analyzer](evidence/phase-01/runs/20261129T173448988Z/analyze-root.log): No issues found, exit0. The same run passes global format, architecture, agent sync write and agent sync check; sourceCodeStable=true. Its focused summary intentionally keeps allRequiredCommandsPassed=false because DS/Viewer are supplied by the completed full run, not rerun in this mode. This report reviews the aggregate explicitly.
- The10 skips are existing opt-in capture/owner-deferral branches:4 Auth/Home screenshot references,2 Settings capture/probe entrypoints (executed separately above), and4 Checkout Light matrix cases deferred by D-175. No failing regression was changed to skip. Format exits0 with856 files/0 changes; it retains a nonfatal old lint-include warning from an isolated developer cache path. Product/root analyzer is clean.
- PASS second AppIcon verification: [local-ds-appicon-verify2.log](evidence/phase-01/local-ds-appicon-verify2.log),7 passes, exit0, no updates. The earlier missing-filename attempt was a command selection error, superseded by this actual run.
- Final mandatory format/architecture/sync use ordinary run173448988Z; token/content/HTTP/capture and DS/Viewer evidence use full run172348351Z. Earlier local outcomes remain in [local summary](evidence/phase-01/local-verification-summary.json), not as substitutes for the final ordinary results.

Local Flutter tests use the supported `--experimental-faster-testing` runner because the ordinary runner's localhost WebSocket is blocked before suite loading. Actual HTTP tests still use sockets and are neither skipped nor replaced to manufacture a pass. The ordinary verifier is `tool/settings/run_phase01_checks.ps1`; completed `-RootGateOnly` run173448988Z supplies the final whole-root gate after the full run. It records fresh whole-root analysis/tests, format/architecture and canonical sync without repeating unchanged DS/Viewer/captures. Its focused result is reviewed jointly with the full run; the script never declares the phase accepted automatically.

Historical completed external runs122748604Z/124246495Z/131159165Z/131307326Z retain their original failures/counts. They do not supersede newer passing repairs, nor do newer focused passes convert an unexecuted final full suite into PASS.

## Integration/platform — PASS within the Phase01 boundary; no final screen delivered

The portable/mock boundary is implemented. No new camera/map/usage/cache native integration belongs to this zero-final-frame phase. Those remain required in their later phases. Phase01 does not certify iOS/Android device parity for not-yet-implemented journeys. Product menu/routes are still unmigrated and no existing Settings screen was removed prematurely.

## Acceptance and next-phase handoff

The final ordinary run173448988Z supersedes the last bootstrap failure and14 scoped-provider diagnostics with whole-root1313 PASS/10 skips, clean analysis and successful generated sync (36 files up to date). The release test now seeds SharedPreferences onboardingSeen=true and requires AuthEntryScreen, rather than depending on plugin timing and accepting either page. Seven Mission test hosts own explicit root ProviderContainers disposed by their tests; no lint suppression or product provider dependency change was introduced. The canonical rule and generated copies reflect D-235/D-236. [Acceptance record](evidence/phase-01/phase-01-acceptance.json) links both completed runs, current source verification, the scoped visual decision and complete inventory counts. No required Phase01 gate remains open.

For Phase02, read this report, repair report, both source documents and the ledgers together. Integrate badge/avatar/sheet/button compositions only after their source-specific contracts/code and visual comparisons address the recorded mismatches. Reuse approved route motion independently of old surface geometry. D-235 resolves switch-network and menu action questions; keep Help & FAQ disabled and its planned direct route explicitly deferred. The Help & Support modal trigger stays deliberately open under D-233. Later Light/KYC/chart decisions are unchanged.

Source: PASS for the scoped foundation and measured reuse constraints  
Visual: PASS with the single low residual accepted by D-236  
Functional: PASS for implemented foundation; future page/provider work not delivered  
Motion/accessibility: PASS for implemented foundation  
Automated checks: PASS (whole-root final run plus unchanged DS/Viewer/full-run evidence)  
Integration/platform: PASS within the zero-final-frame boundary; later native journeys not certified  
Overall: PASS. Phase02 is eligible to start; it has not started in this report. Phase01 owns zero final frames, so no v2 page or89/78 final runtime coverage is claimed complete. The full ten-phase goal remains unfinished. No commit or push was made.
