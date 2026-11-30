# Settings v2 — PRD preflight report

Date: 2026-11-29  
Scope: planning, source inventory and migration/verification specification  
Documentation preflight: COMPLETE, with limitations below  
Implementation Phase 01: NOT_STARTED; execution prerequisites BLOCKED  
Implementation phases passed: 0 of 10  
Previous report read: `settings-wireframe-navigation-audit-v2.md`, full audit including sections 7–10  
Applicable decisions: D-229, D-230, D-231

## Follow-up clarification — starting versus accepting Phase 01

The owner requires consulting both the implementation PRD and navigation audit together throughout every phase, while preserving the task conversation's project rules and approved answers. The PRD gate and phase-report template now require both document references explicitly.

The verification restrictions below prevent a phase PASS; they do not prohibit starting independent source inspection, component/route mapping or implementation preparation within the writable project. Dedicated later-phase questions do not block all Phase 01 work. Do not advance to Phase 02 while required Phase 01 checks remain unavailable.

A follow-up Flutter probe redirected only process-local APPDATA into `build/settings-tool-state/roaming`, using normal Flutter configuration and without changing Windows/user settings. This resolved the first tool-state path error, but Flutter then failed to open `D:/tools/flutter/bin/cache/lockfile`, outside the writable workspace. Evidence: `evidence/preflight/analyze-root-workspace-state.log`. No SDK lock was bypassed or SDK file changed.

## Delivered

- `settings-implementation-prd-v2.md`: ten implementation phases, component ownership, local/server responsibilities, migration, motion and per-phase gates.
- `settings-frame-coverage-v2.csv`: 89 unique source representations assigned to phases; no implementation/acceptance status fabricated.
- `settings-flow-coverage-v2.csv`: 69 internal and nine external documented arrows, each assigned to implementation and final integration verification.
- `settings-preflight-evidence-v2.json`: live identity comparison, scoped motion results and evidence limitations.
- `settings-phase-report-template.md`: report structure requiring predecessor read, visual/functional evidence and explicit gate outcome.
- D-229–D-231 in the decision register and the corresponding canonical Settings guidance in `docs/agents/rules/features-screens.md`. Generated copies could not be synchronized under this environment's write restrictions.

No Dart runtime/UI file was changed, no phase implementation was certified, no product golden baseline was created and no commit was made. Existing Mission/router/DS/localization changes were preserved. All successful Figma access was read-only; no Figma document mutation occurred.

## Source verification

The live Settings section contains the same 89 direct mobile frames as the audit. Every ID, name and width/height matched; no extra or missing frame was found. The audit's 78 arrow rows were parsed for traceability. Their geometry was not independently checked in this preflight.

Design context and renders were inspected for Intro Hero `23168:227006` and Camera View `23168:227241`. Both recursive motion reads returned `{"nodes":[]}`. The subtree metadata supplied no `hasMotion="true"` markers. No conclusion about absolute absence of Prototype animation follows from those results.

Targeted read-only Prototype/master-link inspection through `use_figma` was rejected by the tool approval control: `MCP tool call requires approval, but approval policy is never`. No mutation code was supplied. Prototype behavior remains unverified. This is a tool-access limitation, not an owner refusal or proof of no animation.

The source audit itself does not claim a pixel audit of every frame. This preflight likewise does not claim one. Exact frame visuals, complete component contracts, original assets, keyboard behavior and device capability execution belong to the implementation phases.

## Owner answers applied

- Report destination: `D:/projects/My-Game/docs/reports/setting`.
- Generic page/modal motion: preserve existing approved project motion; D-230 retains D-205/D-212 and AppSheet.
- New Settings Light: wait for the matching design, D-231; no synthesized Light visual acceptance.
- Dedicated KYC motion: ask when implementation reaches it if source motion remains unavailable. This request is retained, not prematurely marked resolved.

## Check results

**PASS — document coverage.** Exactly 89 unique frame IDs; 78 unique arrow IDs split 69 internal/9 external; 89 live identity matches. Evidence: `evidence/preflight/document-coverage.log`.

**PASS — architecture.** The direct installed Dart executable ran `tool/check_architecture.dart`; all product, DS and Viewer runtime trees passed. Evidence: `evidence/preflight/architecture.log`.

**FAIL — existing formatting baseline.** `dart format --output=none --set-exit-if-changed .` inspected 843 files and reported 14 that would change, including existing build artifacts and three existing source/test files. `--output=none` prevented rewriting unrelated work. The SDK also warned that existing lint include paths could not be read. Evidence: `evidence/preflight/format.log`. This documentation change adds no Dart file; the result is not treated as a pass or silently repaired.

**BLOCKED — analyze/tests in all three projects.** Standard `dart.bat`/`flutter.bat` launchers spun while attempting an SDK cache lock outside the writable workspace. Only the five launch processes started by this task were stopped. The installed Dart executable itself ran successfully (Dart 3.13.5). Invoking the existing Flutter tool snapshot directly then failed before analysis/test execution because it could not create/access `C:/Users/PC/AppData/Roaming`. Exit code was 255 for root, DS and Viewer analyze/test attempts. No test passed or failed on application behavior because the runners did not reach that stage.

Logs: `evidence/preflight/analyze-root.log`, `analyze-ds.log`, `analyze-viewer.log`, `test-root.log`, `test-ds.log`, `test-viewer.log`.

**BLOCKED/FAIL — generated agent sync.** Direct Dart execution of `tool/agents/sync_agent_files.dart` failed at the first protected output, `.agents/rules/p2e-features-screens.md`, with `PathAccessException: Access is denied`. The subsequent `--check` exited 1 and lists six out-of-date generated rule files for features/screens and localization. Localization was already being edited outside this task; this task changed only the Settings paragraph in the canonical features/screens source. No generated copy was hand-edited. Evidence: `evidence/preflight/agent-sync-check.log` and `agent-sync-write.log`.

## Severity and impact

- **High, implementation verification blocked:** Flutter analyze/test cannot execute in the current restricted environment. Phase 01 cannot be accepted until its implementation and required runner checks are available.
- **Medium, agent consistency:** canonical Settings guidance is saved, but regeneration/check must be completed in an environment allowed to write the generated agent directories. Do not mark sync green.
- **Medium, design evidence:** keyframes were not exposed and Prototype reactions could not be read. Dedicated KYC/chart motion and unspecified interactions still need evidence or owner decisions at the relevant phase.
- **Medium, planned migration:** old deletion operation and Devices sheet classification do not satisfy the new journey. They were identified for replacement and have not been changed in this preflight.
- **Explicit approved deferral:** new Settings Light awaits design. Existing app-wide Light support is not removed or certified by this task.

## Next phase entry

Phase 01 must first read this report, the PRD, current canonical rules and D-229–D-231. Establish source/component/route ledgers, implement the known reusable foundations and mock/test harness, and resolve verification-environment prerequisites. Produce `settings-phase-01-report.md` only with the work actually performed; this preflight report is not a substitute for that implementation report.

Before Phase 02 acceptance, resolve its menu actions, Help modal/direct-route relationship, account-add/network outcomes and sign-out destination. Later-phase dependencies stay listed in the PRD; they do not authorize guessed behavior. The next implementation phase must not begin until its predecessor has the required evidenced PASS.
