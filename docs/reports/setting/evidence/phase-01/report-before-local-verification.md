# Settings v2 — Phase 01 report

Date: 2026-11-29  
Phase/title: 01 / Source, reusable foundation and verification harness  
Overall: IN_PROGRESS — owner-authorized repairs implemented; runtime reexecution and visual/full-suite gates remain open  
Previous report read: `settings-preflight-report-v2.md`, SHA256 `BB9BDBE2266F961D62157C71B646A6F09E6E6467019E15B80A586D9A75BF0067`  
PRD consulted: `settings-implementation-prd-v2.md`, Phase01/02 and common gates; SHA256 `301F893D648E2C45DE1F4289F634AEDACB8BCEE884FB77A098DE3C95DD7B4B6B`  
Navigation audit consulted: `settings-wireframe-navigation-audit-v2.md`, sections4/5/6.1–6.2/7/8/9; SHA256 `310D51040588116715FD9B3D2E95F0F624BE9BA914FABFFC5EB6977BF0C5D262`  
Applicable decisions: D-229–D-233; D-048, D-067, D-136, D-184/D-185, D-205/D-212

## Current outcome

Current repair: [iteration01](settings-phase-01-repair-01.md). D-234 authorizes fixing the suite failures here; do not ask the owner to repeat the baseline-scope decision or imply a waiver. Source/test repairs and global formatting are implemented, with architecture/sync checks passing. Flutter reexecution still requires readable public dependencies and permitted local sockets. Figma reauthentication is now resolved; [live foundation recheck](evidence/phase-01/source/current/foundation-compatibility.md) confirms source continuity and specific badge/sheet/avatar incompatibilities. Direct SVG transport/Plugin API export remain unavailable; ordinary context/screenshots work. All earlier runtime counts below remain historical until repaired code actually executes. No phase PASS is claimed.

The standard Account row, typed account-content boundary and executable verification harness exist. The production menu and routes remain unmigrated; Phase02 has not begun. All Figma access was read-only. New Settings Light remains deferred under D-231. No commit or push was made.

The owner ran the prepared checks in normal system PowerShell. The latest completed external run is [20261129T131307326Z](evidence/phase-01/runs/20261129T131307326Z/results.json), mode `full-required-checks`; its recorded source dependencies stayed stable. Settings has9 passing and2 failing tests; root has56 failures, DS11 and Viewer2. All three analyzers and agent sync pass. The earlier focused run `20261129T124246495Z` passed its then-current9 Settings definitions; that is historical evidence, superseded for the two subsequently added tests by the latest failing results.

## Implementation and ownership

- `lib/features/player_profile/src/domain/account_menu_content.dart`: immutable nullable server display values, with no sample defaults or authentication authority.
- `src/data/account_menu_content_codec.dart`: strict optional-field decoding and value-free diagnostics; unknown values remain unknown. Not yet wired into the page provider.
- `src/presentation/widgets/account_menu_item.dart`: single-owner Level2 feature composition using PressAction/AppIcon. Display-ready inputs/callbacks only; directional layout, inherited content scaling, existing row press motion and provisional ElementIdentity. No provider/router/localization/data dependency.
- `design/figma/2026-11-29_settings-menu-item-instance/`: bounded instance evidence, not a complete DS snapshot or canonical LATEST update.
- `tool/tokens/generate_settings_menu_item.cjs`: generates SettingsMenuItemMetrics/SettingsMenuItemText; generated Dart was not hand-edited. One DS barrel export added; existing exports preserved.
- [Instance contract](../../design-system/contracts/settings_menu_item_instance.md): standard feature row only. It is not a new public DS widget; no DS Gallery widget or product golden baseline was added.
- [Component ledger](settings-component-ledger-v2.json):15 foundation entries with ownership/reuse/source/status. [Route ledger](settings-route-migration-ledger-v2.json):89 source representations in28 families, including existing callers and temporary destination equivalents. These do not claim implemented routes.
- [Phase02 mock scenarios](settings-phase-02-mock-scenarios.md): existing executable subset and required subsequent server/account lifecycle scenarios.
- `apps/design_system_viewer/pubspec.yaml`: after the full run failed before Viewer tests started, enabled `uses-material-design` to match the existing product dependency's font-bundle flag. Figma SVG control artwork remains unchanged. This configuration repair still requires Viewer verification.

Existing Mission, router, DS, localization and register changes were preserved. No unrelated source files or golden baselines were reformatted or reset.

## Source and visual evidence — IN_PROGRESS

Raw context is retained in [figma-instance-context.json](evidence/phase-01/figma-instance-context.json). Read-only renders/context were inspected for Account Expand224112, standard row224146, badge row224148 and Switch Account224175 (all prefixed23168:).

Standard-row source: height56, inline/block padding18/16, gap14, icon24; label `English/Variant/Body-Large`, Outfit500,16/20, tracking-4%. Old52/body15 menu tokens were not reused. Hidden badge dimensions do not certify badge paint. Master23168:180566 was unavailable to metadata selection; master axes, destructive variants and badge compatibility remain pending.

Direct image pair:

- [Figma23168:224146](evidence/phase-01/source/23168-224146.png),374x56, SHA256 `6EAD01A77A9FCCB9298102E7C93CCEB3670D075E8CC54472B5ED651E53C690FC`; adjacent provenance JSON.
- [Flutter en/374/1x](evidence/phase-01/runs/20261129T124246495Z/runtime/en-374-1x.png), SHA256 `A9940A5190A15CE8941C1BA43E67C3C455B0CBF38E66A0ADD051E1F316D64BC6`.

All eight images were inspected; [visual review](evidence/phase-01/visual-review-20261129.json) records the findings and hashes. Source and fixture include the parent's first-row top corners/page background, outside the row's own contract. Geometry tests passed. The seven other en/fa,1x/2x,374/700 images are robustness evidence, not additional source-approved variants. Labels and icons remain visible without clipping; 2x rows grow vertically and RTL ordering is preserved.

Exact raster match is not established. [Pixel measurement](evidence/phase-01/source-comparison-first-run.json) records567 changed pixels of20944:425 text,76 icon,66 other edges. The earlier and latest English capture hashes match. [Weight diagnostic](evidence/phase-01/font-probe-comparison.json) finds500 closest among400/500/600/700;500 also matches source metadata. Production weight was not changed by eye. The remaining text/icon-edge difference has no proven cause or accepted tolerance; do not label it an established Figma error or a passed visual match.

Bundled Outfit weights have the expected font weight metadata. The original local Person SVG was preserved. A prior source-asset download failed with curl exit7; byte equivalence with the latest source icon remains unverified.

## Functional and motion/accessibility evidence — PARTIAL

Latest actual Flutter execution: [Settings test log](evidence/phase-01/runs/20261129T124246495Z/settings-foundation-tests.log),9 tests passed:5 data-boundary and4 row tests. Row cases cover source/directional geometry, long Persian2x growth, active/disabled callbacks, Reduced Motion and omission of supplied account text from identity metadata.

After that run, two additional row tests were authored for keyboard/disabled semantics and normal press paint scale with unchanged layout size. They have not executed. Current total is11 test definitions; do not report11 runtime passes from the9-test log. The widget and generated style were not changed after the captured run.

[Pure content boundary](evidence/phase-01/runs/20261129T124246495Z/content-boundary.log):5 shared regression cases pass. [Real HTTP probe](evidence/phase-01/runs/20261129T124246495Z/mock-http-boundary.log):3 scenario groups pass using actual HttpAccountMenuGateway and existing DevOtpApi/DevMissionsApi handlers over an ephemeral loopback socket. Missing/invalid authentication is rejected; two authenticated clients have independent reads/writes; revoking one leaves the other valid. No credentials were logged.

The probe transport is tooling, not product transport or a production API. It does not prove remembered-account roster, add-account session handoff, provider stale-response guards, cache lifecycle or actual v2 page interaction. These remain subsequent implementation obligations.

## Automated checks

Installed environment: Flutter3.47.7 / Dart3.13.5 on Windows. The sandbox cannot write the external SDK lock; owner-executed runs supply actual Flutter results without changing security/ACLs or bypassing locks.

Latest focused run `20261129T124246495Z`:

- PASS: Dart version, content boundary, HTTP boundary, token generation, architecture, changed-foundation format,8 capture tests,9 explicit Settings tests,4 font-probe cases, root analyze and agent sync check. All11 command exits0.
- `analyze-root.log`: No issues found. Prior phase-owned lint diagnostics are resolved.
- `agent-sync-check.log`: generated copies up to date. The earlier protected-output blocker was resolved by the external full run; no generated file was hand-edited.
- Full root/DS/Viewer suites were deliberately not repeated in focused mode. `allRequiredCommandsPassed:false` and `phaseAccepted:false` remain accurate.

Prior complete external run [20261129T122748604Z](evidence/phase-01/runs/20261129T122748604Z/results.json):

- root:1257 passed,9 skipped,54 failed.
- DS:608 passed,11 failed; DS analyze passed.
- Viewer analyze passed; tests did not start because the primary pubspec's material-font flag differed from the product dependency. Repair above is pending recheck.
- Global non-mutating format reported14 existing files, including build outputs and unrelated work. This is not silently waived.
- Agent sync write/check succeeded. Eight real captures were produced.
- [Failure inventory](evidence/phase-01/full-suite-failure-inventory.json) retains exact failed test names and log hashes. Failures span bootstrap/auth/games/shop/tour/DS, including goldens. No new Settings foundation failure name was observed. A clean comparison baseline has not established that every failure predates this phase; no blanket regression exemption is claimed.

[Follow-up triage](evidence/phase-01/full-suite-triage.json) groups root failures into22 golden,11 other Auth,9 Tour,8 Shop and4 other cases. DS has2 loading,1 navigation press,1 obsolete scale expectation and7 AppIcon golden-size failures. The selected DS test/token files are unchanged from HEAD `1b80a3ad6f3cf139696a5dacd61b8e473f9a0e69`. The0.98 test expectation conflicts with approved/current0.97 already in that source baseline. Loading first fails interpolating inherited Outfit and non-inherited default Roboto styles; navigation expected a press scale below1 but observed1. These findings identify follow-up work; they do not establish every cause, authorize unrelated repair or waive the gate. No baselines were updated.

The verification runner now offers `-RepairsOnly` for the11 explicit Settings definitions plus root analysis and Viewer analysis/tests, alongside inexpensive portable/format/sync checks. It skips repeated image/font capture and the unchanged full root/DS suites. PowerShell syntax passes. This new mode has not executed Flutter yet; no new runtime pass is claimed.

Earlier sandbox runs in `evidence/phase-01/runs/` failed at SDK/protected output boundaries and are retained as historical evidence. They do not override the later real runtime results. PowerShell native-output handling was repaired to capture UTF-8 stdout/stderr and actual process exit codes directly. The runner records completion/process state and never marks a phase accepted automatically.

## Decisions and remaining gate

D-232/D-233 are reflected in the register, canonical rule, PRD and route ledger: direct Help Center; add-account preserves current session until successful new authentication; shared logout confirmation then SessionTeardown/Authentication; temporary Manage/Plus/Inventory destinations. The Help & Support modal trigger remains deliberately open by owner direction and must not be re-asked or invented.

- **High / automated gate:**54 root and11 DS failures from the full run remain unresolved, alongside the global formatting result. No approval exists to waive them. Resolve their baseline/scope before Phase02; do not regenerate goldens merely to silence failures.
- **Medium / visual:** standard-row residual text/icon raster difference and exact source asset equivalence remain unaccepted; remaining required reusable foundations need compatibility proof.
- **Medium / verification:** run the two new interaction tests and verify the Viewer configuration repair. No test pass is inferred from source inspection.
- **Medium / Phase02 behavior:** no dedicated Help Center route currently exists. Its required scope and switch-account network-error presentation still need explicit resolution. Support Chat must not substitute for Help Center.
- **Later:** provider lifecycle/roster/session teardown verification, subsequent family behavior, KYC/chart motion and native capability contracts remain tracked in PRD/audit.

Source: IN_PROGRESS  
Visual: IN_PROGRESS — actual images inspected; residual not accepted  
Functional: PARTIAL —9 Flutter tests plus pure/HTTP boundaries pass;2 new tests pending  
Motion/accessibility: PARTIAL — Reduced Motion passed; normal press/keyboard semantics pending  
Platform/integration: limited HTTP boundary PASS; product/device integration NOT_RUN  
Automated checks: focused PASS; full-suite gate unresolved  
Overall: BLOCKED, not PASS

Resume this phase by reading this report and both source documents together. Do not advance Phase02 or mark frame/flow coverage accepted until the Phase01 gate is evidenced. The ten-phase objective remains incomplete and unchanged.

## Blocked audit and resumption

Across three consecutive goal turns, the required Phase01 gate has remained dependent on external permitted Flutter execution and unanswered owner scope/behavior decisions. Independent work completed during those turns includes real-run/image review, lint verification, full-suite triage and the reduced repair-verification mode. The latest authoritative run is still `20261129T124246495Z`, with both run-state and final active-check terminal/finished. No newer run directory or repair result is present. No live job is claimed and no completed job is restarted.

Further phase advancement is not authorized by the sequential acceptance requirement. The outstanding external action is normal-system PowerShell execution of `tool/settings/run_phase01_checks.ps1 -RepairsOnly`. The outstanding questions are baseline-failure scope/exception, the missing Help Center destination's delivery scope, and switch-account network-error behavior. These have already been sent; they are not silently resolved by elapsed time. The separate Help & Support modal trigger remains deliberately open under D-233.

Resume when the owner supplies the required answers and/or the repair run appears. Review actual results, resolve the remaining visual/full-suite gate and retain the full ten-phase objective. BLOCKED is an execution status, not phase acceptance, cancellation, owner-requested pause or completion. No commit or push was made.

## Latest external results — supersedes earlier NOT_RUN and waiting statements

Two further terminal runs are present: `20261129T131159165Z` (foundation-only) and `20261129T131307326Z` (full-required-checks). Both preserve their recorded source hashes. The full run finished at2026-11-29T13:15:19Z. It ran the pending interaction tests and Viewer checks; no repeated manual execution is requested merely because its mode was full rather than repairs-only.

- Settings explicit tests:9 pass,2 fail. The new semantics test expected label `Your profile` on its selected node but received an empty label. The normal-press test expected0.985 scale but observed1.0. Diagnose widget behavior versus test node/gesture timing before choosing a repair; these are actual failures, not pending definitions or proven product defects.
- Viewer: tests now start after the pubspec repair;36 pass,2 fail in Collections Gallery (en/fa), where the finder matches too many widgets. The previous startup blocker is resolved; Gallery failures are separate follow-up work.
- Full root:1257 pass,10 skip,56 fail (including the two new Settings failures). DS:608 pass,11 fail. Do not add the separately run Settings failures to the root total again.
- All root/DS/Viewer analyzers, portable content/HTTP boundary, token/architecture checks, captures/font probe and agent sync write/check exit0. Global format remains exit1 with14 files (11 build outputs and3 source/test files); no unrelated files were reformatted.
- Visual/source acceptance and required owner decisions remain open. The earlier blocked audit accurately described the evidence available then; its assertion that no newer run existed is now historical, superseded by these actual results.

Current remaining acceptance work: repair/reverify the two Settings interaction failures; resolve the broader suite/format baseline under the approved scope; finish source-asset/typography and reused-foundation compatibility acceptance; resolve Help Center scope and switch-account network behavior. Help & Support modal trigger remains deferred by owner; new Light and later KYC/chart animation are not new Phase01 requirements.
