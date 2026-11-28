# Mission direct paths and deferred implementation scope — 2026-11-21

Read report 16 before this update. Owner supplied the Waiting for Confirmation screenshot and answered the remaining-area list. These explicit scope decisions supersede treating every discovered branch as required for the current implementation stage. Reports only are changed.

## Waiting and direct claim error handling

- Owner selects HTML for the Waiting list/direct-path item under discussion. Screenshot evidence: `C:/Users/alish/AppData/Local/Temp/codex-clipboard-1f9bbd0f-abda-4f1b-b519-270b5671e0f1.png`.
- Visible state: Waiting for Confirmation, partner-confirmation description, app cards with progress/reward information and muted Pending for Confirmation controls. Do not turn a pending state into an eligible claim merely because its card appears here.
- Static HTML lines 7555–7560: `screens.fmCat` with `U.fmCat === 'wait'` renders `WAIT.map(waitCard)` in the generic list shell. `fSub('fmHist', ...)` supplies Back and history chrome. Existing sample app names/progress are dynamic product content.
- Owner delegates claim error/retry handling and specifies a modal containing two buttons. Engineering choice recorded for review: **Try Again** and **Close**. Retry reattempts the failed claim through the authenticated server flow; Close dismisses and retains context. Avoid duplicate requests while pending; no local reward award on failure. Use shared modal/button motion and components; exact implementation has not occurred.
- The owner's instruction resolves the missing Waiting-list reference and delegates error treatment. It does not explicitly confirm Claim All entry/result applicability; keep that separate rather than inferring approval from the grouped previous question.

## Current scope decisions

|Area|Owner direction|
|---|---|
|QA continuation beyond the previously reviewed entry/detail states|Keep open; decide later|
|Ticket/support system|Do not build at this stage, including ticket form/conversation/closure chain|
|Minor unresolved controls (Games Suggested See All, Surveys Filter) and the previously deferred Surveys/Platform questions referenced by the owner|Keep open and do not build these unresolved parts at this stage; retain previously approved base pages/flows|
|Mission History|Owner asks whether this means the top-page icon; clarify identity before assuming its implementation scope is settled|

Deferral is not deletion from the discovered graph, a claim of completion or authorization to invent placeholder destinations. This report does not approve how an unfinished control should appear; preserve that as a future implementation detail if needed.

## History identity clarification

Yes: Mission History is the history/clock-arrow icon in the top app bar, next to the balance controls in these screenshots. Static `tabBar` / `subBar` construction (7483–7484), `histBtn(to)`, and `fSub('fmHist', ...)` establish the entry. The current Figma History frame previously reviewed is [19167:20320](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19167-20320). Its detailed behavior/scope has not been answered by this identity question alone.

## Owner correction — shared History destination

Owner explicitly clarifies that History is already implemented and the top-bar history icon **always opens the existing shared History page [19004:19090](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19004-19090)**. This supersedes the preceding proposed Mission-specific destination 19167:20320 and the HTML fmHist route as the product icon's target.

Reuse the existing History destination across the reviewed Mission-related screens. Do not create a separate Mission History page or reopen its internal row/filter behavior as required Mission discovery work. The existing implementation is owner-reported; no Flutter verification or new live Figma inspection was performed in this correction. Keep older source evidence as historical evidence, not an approved navigation mapping.
