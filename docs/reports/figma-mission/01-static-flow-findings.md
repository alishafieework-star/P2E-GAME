# Phase 2 — static flow analysis

Status: partial; no live Figma matches or browser verification claimed. Read 00-progress.md before this phase. Evidence is the unchanged HTML, numbered excerpts and definition index. Figma appearance takes priority when access returns.

## Source navigation semantics
HTML4572: go pushes a different current screen to history unless clear, then renders.4573: back pops history; fallback from Mission is Home. This is observed prototype stack logic, not an approved Flutter route design.

## Category and nested flow findings
| Entry | Effective target or behavior | Evidence |
|---|---|---|
| Mission Games | wmGames |8147; final presentation8491 |
| Mission Apps | wmApps |8147; final presentation8515 |
| Mission QA | wmQA |8147; final presentation8528 |
| Mission Surveys | wmSurveys |8147; final presentation8541 |
| Mission Platform | wmPlatform |8147; final presentation8555 |
| Ready View All | fmCat with U.fmCat=ready; READY cards |7540,7555–7560,8147 |
| Waiting View All | fmCat with U.fmCat=wait; WAIT cards |7541,7555–7560,8147 |
| Ready card Claim | fmClaim changes claim flag, busy500ms, balance, confetti, toast, history; stays on current page |7544–7545 |
| Mission claim-all strip | wmClaimAll; shared success/partial-failure dialog |8047–8051,8078 onward |
| Game mission card | wmOpen2 -> wmDetail sheet via wmAny |8160–8162; final8491 still needs full control audit |
| Game quest | wmOpen -> wQuest, U.wq=rail_master |8052–8053,8164 |
| Platform new-player quest | wQuest, U.wq=nplayer |8555–8564 |
| Partner app | wApp with U.wapp; per-app step states |8225–8247 |
| QA test | wQA / wQAFull / wQAJoined / wQAEmpty |8271–8293; final category8528 |
| QA reports | wQARep, wQAKnown, wQAMine, wQARepD |8299,8320,8325,8331 |
| Survey start | wSvIntro -> wSvQ |8364–8387 |
| Survey screened out | wSvOut -> consolation claim dialog |8382–8390 |
| Survey complete/review | wSvDone, flag determines reward eligibility |8391–8395 |
| Mission history | fmHist; category chips, quest links, reward detail sheet |8433–8449 |
| Mission/QA support | wTicket -> wTixNew; sec/ref/topic context |8721 onward |

## Distinct state families requiring coverage (not final node counts)
- Quest: current, completed step, locked step, step reward unclaimed/claimed/expired; all steps done before final claim; final claimed; ended; platform versus game token. WQ contains rail_master/nplayer/snack_starter/hokm_pro. Quest final goes wQuestDone; completion may also be viewed by history.
- App: fresh download, downloading, cancelled, first-attempt failure62%, retry installation success; installed, update required, updated; locked/pending/claimable/claimed/not-confirmed steps. waRetry only closes dialog and shows a restart-window toast; server behavior must not be inferred.
- QA: open/full/waitlist/joined/paused/left; report form/draft; known-issue search; report status and filters; needs-info reply; rejected/duplicate; dispute available, dispute cap, dispute opened; claims and support ticket.
- Survey: answer-unselected/selected, previous/next, screen-out branch, leave confirmation/keep-going, completion, quality review, reward claimed, consolation claimed. Runtime only advances through three SVQ entries despite displayed eight-question copy; preserve as prototype discrepancy pending Figma.
- Claim: single success; aggregate success/partial failure; MQ-503 failure and retry; navigation to leaderboard; close/Done refresh.
- History: categories, expired and completed quest contexts, reward detail. Further filters need audit.

## Confirmed prototype limitations / avoid importing as product decisions
- whPending at8445 resets category to all and shows a toast saying waiting rows; no actual status filter is applied.
- whOpen at8447 onward always opens hard-coded Grabby Crab reward detail irrespective of selected non-quest row.
- Survey question count/copy is abbreviated relative to actual three-step control flow (8372–8385).
- wQuest next action for platform and several app/platform controls use soon placeholder. A visible CTA does not prove a real destination.
- wmAny can render WGX missions but wmClaim uses wmById. Claims for WGX entries require explicit reachability/state checks before certification.
- Earlier Mission For You/filter helpers exist but wrapper explicitly says removed15Nov. Do not count these as reachable until actual effective rendering proves entry.
- App update toggle, QA pause/dispute-limit toggles are prototype scenario controls. Distinguish scenario generation from intended shipped user controls.

## Access / verification limits
Figma create_session retried in this phase: UNAUTHORIZED / reauthentication required. Prior phase whoami failed identically. No new Figma evidence.
CUA inventory succeeded. Local file URL open was rejected by browser security policy (http/https only, explicit prohibition of workarounds). No alternate serving/proxy/browser approach attempted. Therefore interactive traversal is unverified; source analysis continues safely.

## Remaining work
Complete effective control/handler closure including shared streak/help/campaign/support and later overrides. Derive structured inventory/edges and coverage with exact line evidence. Resolve live Figma authentication; retrieve cross-file frame inventory and compare candidates beyond adjacent frames. Interactive verification needs an authorized accessible browser source/surface. No full discovery/completion certification yet.
