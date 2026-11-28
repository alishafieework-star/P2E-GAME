# Mission discovery status and handoff

**Implementation handoff, 2026-11-21:** closed owner answers are applied in `implementation/manifest.md`, `implementation/coverage-m01-m62.md` and D-193–D-198. Where this file still says a route is unresolved, the implementation manifest wins. Historical evidence below is unchanged. HTML was not executed in the implementation phase 0 turn.



**Source analysis and design reconciliation are consolidated. Full discovery is not certified.** HTML runtime traversal and the concrete unresolved items in open-questions.md prevent the requested certainty across every route.

**Latest owner-review coverage:** see `16-current-owner-review-coverage.md` for the reconciled status after reports 10–15. All five category branches have been discussed, but Mission direct-card/Waiting paths, History, the remainder of QA and shared support still lack full owner-assisted review. Deferred Surveys/Platform questions remain open. Older control rows/graphs must be read with the superseding owner corrections.

**Subsequent scope update:** report `17-owner-scope-and-waiting-reference.md` supersedes that coverage snapshot where applicable: Waiting list uses HTML; claim failure uses an owner-delegated two-button modal (Try Again / Close). QA continuation is deferred, ticketing is excluded for now, and unresolved minor controls/deferred questions remain open and unbuilt. History is identified as the top-bar clock/history icon; its scope still needs clarification. Claim All applicability is not inferred from the grouped reply.

**History destination resolved:** owner confirms the history icon always opens the already implemented shared History page, Figma **19004:19090**. Reuse that page; do not create a Mission-specific History destination from 19167:20320 or HTML fmHist. This supersedes earlier unresolved History scope/destination statements; existing implementation is owner-reported, not newly verified in Flutter.

**2026-11-21 owner-assisted update:** Ready to Claim list and claim feedback are evidenced by owner screenshots/report. The owner explicitly selected the HTML as this page's complete implementation reference, resolving that part of Q01. Confetti, bottom notification and claimed-card state are documented in `10-owner-assisted-runtime-review.md`. This is owner-operated evidence, not agent-executed runtime coverage; other unresolved routes remain open.

**Games navigation update:** owner-confirmed exact trigger/destination links, tab-state semantics, claim confetti and game launch actions are recorded in `11-owner-confirmed-games-navigation.md`. These supersede candidate-only interpretations for those specific edges. Quest outcome reward ordering and outgoing actions remain open.

**Subsequent Games correction:** Q03 is now resolved at product-flow level. Frame 19167:23152 is the fully completed state of Quest 19167:22711; Claim Reward receives reward with confetti and View Quests returns to Games 19161:16951. Control 19167:22934 launches the actual HTML5/installed game. The earlier launch-to-outcome edge is superseded; these frames represent one logical page in two states.

**QA/Campaign owner clarification:** QA slider → Campaign, Join → confetti/confirmation and Continue campaign, Continue → actual game, and QA entry → two states of test detail are recorded with exact links in `12-owner-confirmed-qa-campaign-navigation.md`. Continue campaign must fill the available content width. This QA review is intentionally limited to those entries/states; it does not resolve the remaining QA flow questions.

**Surveys owner clarification:** shared Campaign entry, survey introduction, repeated question states, leave-confirmation modal and Completed/Screened Out results are mapped in `13-owner-confirmed-surveys-navigation.md`. Saved Figma evidence distinguishes full completion from screened-out early termination. Result-button/exit return destinations and reward-credit details are not settled by this mapping.

**Apps reference/review update:** fresh read-only Figma review, exact owner-confirmed entries, HTML fallback permission for other Apps interfaces and three concrete action questions are in `14-owner-apps-reference-and-review.md`. Header → details is confirmed. Open app, Music Box Sign up and claim-result feedback need the recorded clarification; HTML has placeholder/cosmetic integration behavior that is not a backend contract.

**Apps answers received:** the owner resolved those three questions: Open app and Music Box Sign up launch the actual corresponding app; Header opens details; Apps claims use confetti plus bottom notification only, with no result dialog. Report 14 contains the explicit superseding answers. These decisions do not establish runtime implementation or resolve deferred Surveys destinations.

**Platform reference selection:** owner selects main Figma frame 19164:18593 and HTML for outgoing flows. `15-owner-platform-reference-and-gaps.md` records effective HTML routes plus unresolved placeholder actions, claim-result feedback and the Apps-filter reuse mismatch. Reference selection does not by itself supply missing destinations.

**Platform answers:** claim feedback is resolved as confetti plus bottom notification. Existing filter structure is approved as a shared reusable component with backend-provided labels/options; exact Platform configuration is deferred. View Streak, Spin and Share invite destinations are explicitly deferred for later questions. No new blocking question remains in the currently reviewed Platform scope; this is not certification of all Mission routes.

Figma reads succeeded after reconnection. All Figma calls were read-only. Application/HTML source was not edited; HTML SHA256 still matches the initial baseline. All task outputs are in this report directory.

## Evidence-backed counts

|What was counted|Count|Meaning|
|---|---:|---|
|Current Mission-related EN-Dark frames|42|Includes6 Compact/Expand twin pairs and multiple states|
|Flow annotation container|1|Contains28 directional vectors, not a screen|
|Non-twin modern frames visually reviewed|36|Every non-twin current frame has source screenshot/control review|
|Original source screenshots stored|37|36 above plus compact Mission after its content conflict was found|
|Older numbered Mission state frames|62|M01–M62, not62 independent screens|
|Older caption/notes records|63|Complete numbered captions plus notes|
|HTML transition/control groups|183|Static source evidence, includes context/module boundary entries|
|Older design caption transition groups|190|Separate source graph; not automatically approved current routes|
|HTML interactions executed and verified|0|Browser local-file access was denied|

Do not add these counts together. Pages, states, overlays, twin frames and module boundaries are different units. Current42 frames reduce to36 source contexts after deduplicating twins; some of those are states of the same logical page (e.g. Games All and App Downloading), so36 is still not a final route count.

## Where to read the result

- **A / pages and states:** screen-inventory.json / screens.csv, plus mission-state-reconciliation.md for all62 design states and figma-html-mapping.json for semantic associations.
- **B / navigation:** navigation.json / navigation.csv for HTML evidence; wireframe-navigation-evidence.json for actual caption triggers and destinations. Source provenance remains explicit.
- **C / graphs:** flow-map.md is the readable overview; navigation.mmd is the detailed HTML graph; wireframe-navigation.mmd is the older Figma caption graph.
- **D / differences and uncertainty:** modern-control-review.md, discrepancies.md, open-questions.md and the phase reports.
- **Exact Figma links:** frame-links.md. Older and current sources are separated; no guessed Node IDs.
- **Verification:** source-evidence-verification.json, screenshot-manifest.json and acceptance-audit.json. Internal graph consistency passed; this does not certify runtime behavior or resolve design ambiguity.

## What has been established

All five category entries, Ready/Waiting HTML list contexts, ordinary mission sheets, claim outcomes, Quest states, App steps/downloads, QA participation/report/dispute, Survey branches, Platform missions, History and shared support have source evidence and explicit dispositions. The current file materially changes several flows and their CTA sets. Some old renderer helpers are no longer entered. Every older numbered state is accounted for instead of being silently dropped or counted as another page.

All42 current Mission roots and their queried descendants returned empty prototype reactions in the inspected API. The28 drawn arrows establish direction through vector caps, with46px frame-edge alignment, but do not independently prove the clicked control or a valid state transition. Labels, source code and captions strengthen matches; contradictions remain documented.

## Why certification remains blocked

The original request requires confidence in every path, including physical interactions/Back/overlay transitions. Static inspection cannot supply that runtime proof. A source screenshot can show a CTA but cannot prove its hit area or backend outcome. No prohibited local-file navigation workaround was attempted.

The current design also contains conflicting/underspecified destinations listed in open-questions.md. Additional repeated metadata or speculative route choices would not resolve them. Next progress requires an allowed interactive HTML source and targeted source/owner answers for the listed current flow conflicts. Preserve current evidence and resume from phase9; do not restart the audit or modify the app.
