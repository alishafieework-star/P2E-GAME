# Settings v2 — Phase NN report

Date: YYYY-MM-DD  
Phase/title: NN / title  
Overall: NOT_STARTED / IN_PROGRESS / BLOCKED / FAIL / PASS  
Previous report read: path, revision/hash and read date  
Applicable decisions: IDs  
PRD consulted: path, revision/hash, phase and read date  
Navigation audit consulted: settings-wireframe-navigation-audit-v2.md, revision/hash, applicable sections/frame/flow/P/OPEN IDs and read date  
Project rules and task-conversation instructions applied: references and approved answers  
Approved scope/deferred scope: explicit list

## Outcome

State the implemented behavior, exact scope and remaining defects. Do not mark PASS without the evidence required by the PRD. State that Figma access was read-only.

## Predecessor and baseline

Record predecessor verdict, carry-forward items, repository revision/dirty touched-file baseline, source version and relevant pre-existing failures. For Phase 01 use settings-preflight-report-v2.md. Do not advance after a failed predecessor.

## Implemented changes

List affected frame IDs and representations, component ownership/level, reused/extended/new contracts, files, route migration and retired code. Link Gallery, identity/spec, localization, generated source and register entries where applicable.

## Source and visual evidence — NOT_RUN / FAIL / PASS

For every affected representation record source node/capture, runtime capture, fixture/scenario, account alias, viewport/DPR/insets, platform/build, locale/theme/text scale, comparison/measurement results, asset checks and severity. Include complete scroll, modal and keyboard evidence. Name D-231 Light deferral explicitly. Screenshots do not prove function.

## Functional evidence — NOT_RUN / FAIL / PASS

Record control-to-action coverage, expected and observed outcomes, test/recording links and unresolved cases. Include Back/Close/Cancel/Dismiss/Save, direct entry, rapid taps, success/failure/offline/empty/loading, server auth/outcomes and account isolation as applicable.

## Motion, accessibility and platform — NOT_RUN / FAIL / PASS

Link the approved motion contract and observed timeline/interruption/Reduced Motion evidence. Record RTL, 2.0x, focus, semantics and scroll safety. For capabilities distinguish a mock-port test from real Android/iOS execution. Required unverified device behavior blocks the affected gate.

## Automated checks — NOT_RUN / FAIL / PASS

Record each exact command, cwd, exit code and log. Analyze/test root, DS and Viewer independently for implementation changes; include format, architecture and agent-sync checks. Explain pre-existing failures and obtain a scoped resolution rather than silently waiving them.

## Defects, decisions and carry-forward

For each defect/question record high/medium/low severity, affected frames/controls, size of impact, owner, next action and decision/exception reference. Do not invent an approval. Include resolved prior questions and remaining deferred scope.

## Gate decision and next action

Source: result  
Visual: result  
Functional: result  
Motion/accessibility: result  
Platform/integration: result  
Automated checks: result  
Overall: result

Only an evidenced PASS permits the next phase. Otherwise state the exact same-phase repair/blocking action. Update frame/flow coverage links after verification, not before it.
