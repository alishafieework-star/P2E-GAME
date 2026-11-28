# M01–M62 implementation disposition

These ids are historical states, not pages. Status is the implementation decision. The older node stays evidence in `../mission-state-reconciliation.md`.

| Id | Status | Implementation meaning |
|---|---|---|
| M01 | superseded reference | Root uses Expand `19007:31414`, not the older For You grid |
| M02 | excluded | Old all-done composition is not restored |
| M03 | excluded | Old For You filter is not restored |
| M04 | active state | In-progress content of sheet `19167:17699` |
| M05 | active state | Ready-to-claim content of the same sheet |
| M06 | superseded behavior | Success dialog is replaced by confetti and the bottom confirmation (D-195) |
| M07 | deferred | Claim All is not built |
| M08 | active, adapted | Failure content informs `19167:19609`; the product is the Try Again / Close modal (E-135) |
| M09 | active state | Loading and error of the Mission page. No separate page |
| M10 | deferred | Help sheet is not given a new entry. The Campaign help control stays disabled |
| M11 | active state | Quest `19167:22711` in progress |
| M12 | active state | Quest steps complete, final claim still separate |
| M13 | superseded behavior | Older already-claimed Quest is not copied over `19167:23152` |
| M14 | active state | Quest ended and unfinished, same page |
| M15 | active page | Games For you `19161:16951` |
| M16 | active state | Games All `19167:21612` on the same route |
| M17 | active sheet | Game filter `19167:21934` |
| M18 | excluded | Old game picker is not added |
| M19 | active page | Apps `19163:17101` |
| M20 | active, HTML where needed | Apps filter uses the shared sheet. Backend supplies options |
| M21 | active state | App installed / downloadable on `19170:18368` |
| M22 | active state | Update available, HTML when the new frame has no twin |
| M23 | active state | Downloading `19170:19042` |
| M24 | active state | Download failed, with retry. No forced HTML failure |
| M25 | active state | Web app, only when the server marks that variant |
| M26 | active sheet | Waiting detail `19167:18446` |
| M27 | active state | Not confirmed, from the server. No local claim |
| M28 | active page | QA list `19163:18308` |
| M29 | active state | Empty QA is data, not a new page |
| M30 | deferred | QA filter is outside the initial QA scope |
| M31 | active state | QA detail before join `19170:20467`. Join stays disabled |
| M32 | active state | QA full `19170:21253`. Waitlist stays disabled |
| M33 | deferred | Joined QA is not built |
| M34 | deferred | Joined, no report yet |
| M35 | deferred | Leave test |
| M36 | deferred | Paused QA |
| M37 | deferred | Report a bug |
| M38 | deferred | Known issues |
| M39 | deferred | Report sent |
| M40 | deferred | My reports |
| M41 | deferred | Report thread |
| M42 | deferred | Dispute available |
| M43 | deferred | Dispute unavailable |
| M44 | deferred | New ticket |
| M45 | deferred | Disputed review |
| M46 | active page | Surveys `19164:17385` |
| M47 | deferred | Surveys filter stays disabled |
| M48 | active state | Review row stays on the list. No extra sheet is invented |
| M49 | active page, adapted | Intro `19171:19075` without the HTML checkbox |
| M50 | active state | Single-choice question `19171:19506` |
| M51 | active modal, adapted | Leave modal `19171:19754`. Leave stays disabled |
| M52 | conditional | Rating and text render only when the HTML renderer and the payload both have that question. No new question type is invented |
| M53 | active state | Screened out `19171:20614`, including an early server outcome. No extra Claim |
| M54 | active state | Completed `19171:20262`. No extra Claim |
| M55 | active state | Under review only when the server returns it. No hard-coded flag |
| M56 | active page | Platform `19164:18593` |
| M57 | active, configured later | Shared filter structure. Platform options come from the backend. Exact options are not invented and are not copied from Apps |
| M58 | active sheet | Invite. Share stays disabled |
| M59 | excluded as a new page | History icon opens existing `/shop/history` (`19004:19090`) |
| M60 | excluded | No Mission history-detail sheet |
| M61 | excluded | No Mission history filter. The existing History page keeps its own filter |
| M62 | excluded | No Mission date-range sheet |

Ended, locked, already claimed, offline and failure are states of the page that already owns that data. They are not extra routes.
