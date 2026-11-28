# Unresolved Mission decisions and evidence gaps

**Implementation disposition, 2026-11-21.** The rows below stay as discovery evidence. Product status is now:

| ID | Implementation status |
|---|---|
| Q01 | Closed. Ready and Waiting lists use the HTML reference. |
| Q02 | Deferred. Claim All is not built (D-194). |
| Q03 | Closed. One Quest page, two states; Claim is separate from completion (D-195). |
| Q04, Q05 | Deferred with the rest of QA after the initial detail states. |
| Q06 | Deferred. View Streak, and likewise Spin and Share invite, stay disabled. |
| Q07 | Closed for Music Box Sign up and Open app: launch the corresponding app. |
| Q08 | Closed for the new Survey intro: do not add the HTML consent checkbox (D-195). |
| Q09 | Split. Claim failure Close keeps the origin context (D-195). Done, More Surveys and Leave destinations stay deferred and disabled. |
| Q10 | Closed for the UI: no extra Claim on Completed or Screened Out. The server owns the outcome and any balance change. |
| Q11 | Closed. Expand `19007:31414` is the root appearance (E-133). |
| Q12 | Closed per row in `implementation/coverage-m01-m62.md`. No blanket hybrid. |
| Q13 | Still open as evidence. The HTML file was not executed. Static HTML remains the approved reference only where D-193 says so. |



These are concrete unresolved destinations or source conflicts after the recorded live Figma/HTML searches. Candidate paths are not certified routes. This report does not ask for permission to implement anything.

|ID|Question / conflict|Evidence|Candidate interpretation, not a decision|What would resolve it|
|---|---|---|---|---|
|Q01|Where are Ready and Waiting View All designed in the current file?|Mission has both controls; final HTML fmCat has two lists; no standalone modern counterpart found in reviewed inventories|Compose current cards in the HTML list shell as an explicitly hybrid page|Designer node or explicit confirmation of hybrid reference|
|Q02|What opens Claim-All result in current Mission?|HTML strip8049; older M01/M07; current Mission screenshot lacks strip|Server-selected optional module could expose it, but source placement is unproven|Current entry design/configuration contract|
|Q03|Is current Quest Completed before final claim, and where does View Quests go?|Modern19167:23152 shows Claim Reward; old M13/HTML are already claimed|Complete and claimed should be distinct; View Quests might return to Mission, but no dedicated target is linked|Updated flow definition or prototype link|
|Q04|Where does My Reports Filter open?|Visible19170:23783; no matching current filter frame; HTML only status chips|Reuse report-status chips in a sheet is a possible design, not approved|Filter node/contract|
|Q05|Where does Known Issue row detail live, and how is Known Issues entered currently?|M38 caption says read-only detail; current rows and Report a Bug have no explicit linked destination|Known Issues could remain reachable from test context; exact control is missing|Current entry and issue-detail frame/definition|
|Q06|What does View Streak open?|Visible Platform action; HTML corresponding Go is soon; scoped search found only embedded Home/Platform cards|Home Daily Streak anchor or sheet is plausible, not proven|Destination frame or owner-defined target|
|Q07|How should Music Box Sign up and Fit Steps open?|Current Apps controls; HTML Music Box CTA absent and Fit Steps uses soon|Server-supplied app action into supported in-app/installed app context|Action intent and matching detail/reference|
|Q08|Were QA Join/Survey Start consent requirements removed or only omitted visually?|Older M31/M49 and HTML require checkbox; modern screenshots omit it|Preserve requirement as unresolved; no silent checkbox removal|Updated requirement or designer clarification|
|Q09|What do Done/Back actions on new outcome pages return to?|Modern Report Sent/Survey results/Claim-All and claim failure; HTML uses different dialogs/actions|Return to source list while preserving context is a candidate default|Explicit return-stack decision or prototype|
|Q10|When are survey completion/consolation rewards credited now?|Modern results lack immediate Claim; older/HTML have Claim; quality-check copy changed|Server decides release; image alone cannot prove auto-credit|Updated state/interaction contract|
|Q11|Which Mission composition is the exact appearance reference?|Compact and Expand order categories differently, show different ring art and place Navigator differently|Same logical page with conflicting source examples, not a width breakpoint|Designer/owner selects or corrects reference|
|Q12|Which older-only states should be used as explicit hybrid references?|M18/M20/M22/M24/M25/M30/M35/M36/M42–M48/M52/M55/M57/M60/M62 and conditional variants|Current components plus older state behavior is a proposal; current related parent is not exact state artwork|Node updates or explicit per-state hybrid decision|
|Q13|Can the HTML be exercised on a permitted interactive surface?|file URL was denied by browser policy; no workaround attempted|Static source graph cannot certify actual click areas, timing or branch reachability|An accessible http/https instance of the supplied HTML or another explicitly permitted tool source|

Earlier caption errors are not unresolved destinations: M59's P12 Ticket Center label is corrected by P12/P23 captions. Historical Figma authentication failures are resolved and are not an active blocker.

Owner-assisted update, 2026-11-21: the supplied Ready to Claim screenshot confirms a vertical list of milestone quest cards with individual Claim Reward buttons. The owner also reports not finding this full page in Figma. See `10-owner-assisted-runtime-review.md`; Q01 remains open for the exact visual reference, and no agent-executed runtime coverage is implied.

Subsequent owner decision, 2026-11-21: Q01 is resolved for the **Ready to Claim list visual/behavior reference**: use the supplied HTML directly for this page. Confetti, bottom reward notification and Reward claimed state are owner-observed. The Waiting list portion of Q01 remains unresolved. This supersedes the earlier Ready-list hybrid proposal, not the references for other pages. See the additional evidence and scope in `10-owner-assisted-runtime-review.md`.

Games navigation clarification, 2026-11-21: owner explicitly confirms Games Filter → 19167:21934, All games tab → content 19167:21612, For you section buttons → Quest 19167:22711, and Quest button 19167:22933 → outcome 19167:23152. Games Claim Reward shows confetti; identified play actions launch their game. See exact source/control links in `11-owner-confirmed-games-navigation.md`. Q03 is partially clarified by the incoming edge; reward-credit ordering and outcome-page outgoing actions remain unresolved. This clarification does not establish agent-executed runtime coverage.

Subsequent correction, 2026-11-21: the preceding 19167:22933 → 19167:23152 edge is superseded. Owner identifies 19167:22934 as game launch (HTML5 or installed), and 19167:23152 as the fully completed state of Quest page 19167:22711. **Q03 resolved at product-flow level:** Claim Reward receives the game's reward with confetti; View Quests returns to Games 19161:16951. Completion and claiming are distinct. See corrected table and history in `11-owner-confirmed-games-navigation.md`; no launch-to-completion navigation should be inferred.

Surveys clarification, 2026-11-21: owner confirms slider → shared Campaign, survey entry → introduction → repeated question states, leave attempt → confirmation modal, and Completed/Screened Out terminal outcomes. Exact links and saved Figma evidence are in `13-owner-confirmed-surveys-navigation.md`. Q09 terminal-button return destinations, Q10 reward-credit timing and Q08 consent remain open; the described sequence does not settle them.

Owner-requested deferral: ask again later about Surveys Done / More Surveys and exit-modal Leave destinations. Retain these as unresolved under Q09; do not choose defaults or prevent discovery of other branches while awaiting that later review.

Apps review, 2026-11-21: owner confirms banner → Campaign and card header → app details, with downloading as a detail state. Owner selects HTML fallback for other Apps interfaces outside supplied Figma references. Fresh Figma + effective HTML review leaves concrete questions about overview Open app destination, Music Box Sign up (Q07), and app claim result dialog versus bottom message. See `14-owner-apps-reference-and-review.md`. The fallback permission does not invent missing placeholder destinations or authorize copying simulated backend outcomes.

Subsequent Apps answers, 2026-11-21: all three questions in report 14 are resolved. Open app and Music Box Sign up launch the corresponding actual app; card-header entry still opens details. Apps Claim Reward shows confetti plus bottom notification, without the HTML reward-result dialog. Q07's Music Box destination is therefore resolved; retain unrelated launch/integration details and previously deferred questions separately. The owner did not introduce a distinct signup screen.

Platform reference selection, 2026-11-21: owner selects Figma landing frame 19164:18593 with HTML outgoing flows. Q06 View Streak remains unresolved because the HTML action is only soon. Spin and Share invite are also placeholders; Platform Filter delegates to Apps filters. Confirm Platform claim dialog versus toast-only feedback. See `15-owner-platform-reference-and-gaps.md` for sources and precise question scope.

Platform answers, 2026-11-21: View Streak / Spin / Share invite destinations are explicitly deferred. Claim feedback is resolved as confetti + bottom notification only. Filter structure is approved as the existing modal structure; labels/options come from backend, and the filter modal must become a shared component. Exact Platform configuration is deferred, not a request for a new layout. See report 15's owner-answer section. Do not keep the resolved claim/structure choices listed as unanswered.

Scope/Waiting update, 2026-11-21: Q01's Waiting-list reference is now resolved as HTML, with owner screenshot. Claim failure/retry treatment is delegated as a two-button modal (Try Again / Close). QA continuation is deferred; ticketing is excluded from the present stage; unresolved minor controls and previously deferred questions remain open/unbuilt. History identity is clarified as the top-bar history icon, but behavior/scope is not yet settled. Q02 Claim All applicability remains separate. See report 17.

History correction, 2026-11-21: owner confirms the top-bar history icon always opens existing shared History frame **19004:19090**, already implemented. History destination is resolved and is a reuse boundary, not a new Mission-specific page. This supersedes 19167:20320/fmHist as the icon's proposed product target. Do not keep History entry or its internal filters/rows as unanswered requirements for the current Mission scope.
