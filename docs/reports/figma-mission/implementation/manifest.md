# Mission implementation manifest

Behavior baseline: D-193–D-198. D-221 supersedes the appearance reference with read-only file `fIJ70UuEUkL93YMFsNeket`.
The older appearance ids below are historical mappings; current frame evidence and acceptance are tracked in
`docs/reports/Mission/mission-flutter-audit-ledger.json` and `frame-repair-progress.md`.
HTML reference: `docs/Sample/P2E - v2.0.html`, SHA256 `EC44978BC1EE768610D90DE58C33EB1642215D19FF6EA0968104C8A9F1EF3009`.

## Sponsored quest temporary contract — D-222

The existing authenticated `GET /v1/missions/page` can include a `kind: sponsoredQuest`, `variant: hero` module at any
server-selected position. Its fields are `id`, `title`, `gameId`, `presentation`, ordered `rewards`, `action` and `explanation`.
`presentation` uses the existing card payload (heading, subtitle, iconUrl, description, note, progress and supporting panel copy).
Each reward is `{kind: tokens|points, amount: int}`. The decoder preserves repeated currencies and order; unknown kinds fail closed.
The action must be `{intent: launch, targetId: <gameId>}`. A different game target or unsupported presentation fails closed.
`explanation` supplies `{title: string, reasons: string[]}`; the host uses shared AdExplanationContent inside the existing AppSheet.
Fixed sponsorship labels and Got it are localized interface copy. Launch resolves the supplied game through the existing
authenticated launch-target contract; it is not a claim operation. All sample content remains development-only.
Root sample order is slider/sponsored/categories/ready/waiting and beta reverses it, demonstrating server-owned composition.
The Mission root header now has independent History and Bell actions. Bell requests only OS permission via the shared port (D-224); it does not write a backend preference or navigate. Runtime/visual acceptance and complete Sponsored/Notification source artwork remain pending.

D-225 approves all18 Mission tours with the Games first-visit/account persistence and D-220 motion; implementation is pending.
D-226 retains the Ready sample's three green steps and Completed2 of3 label independently. The existing task presentation
`note` is the backend-owned display label; only an absent label uses the client's localized completed-step fallback.

Card presentation also supports optional `subtitleMark` and typed `badgeKind: apps` for the rendered source header.
The existing sample Waiting task provides Apps/mark/100% progress through that contract; the client does not infer its
business completion or award from the full rail. These are display inputs and the state remains waiting/disabled.

Card `stepRewardFormats` can supply automatic/gain/count per step; unknown values fail closed. Missing entries retain
the existing completed-step formatting. This display selection does not change the authoritative quest reward amounts.
The reference Ready task supplies gain/gain/count. D-227 makes the Mission Ready rail fill once and settle solid; Home is unchanged.

Discovery ids in the HTML column are analytical names, not Flutter class names. Every implementation row below is **implemented and repaired; final evidence in status.md and phase10; visual acceptance remains open**.

Shared rules for every active row: server data through the repository; loading, empty, error, offline and success where the page can actually reach them; previous content stays during refresh; one section failure does not blank the page; lazy lists; stable ids; scroll, tab and filter restored on return; RTL; text scale 2.0; bundled fonts; project number formatting; press feedback on active controls; disabled controls do nothing; History uses `/shop/history`.

## Active pages

| Page | Phase | Route or state | Visual authority | Behavior authority | Acceptance not yet met |
|---|---|---|---|---|---|
| Mission root | 3 | `/missions`, Navigator visible | Figma Expand `19007:31414`. Compact `19007:31244` is not the layout (E-133) | Server module order. Five categories and two View All actions use the routes below | Pixel/motion acceptance; widget/route/live evidence is now in10-verification.md |
| Ready to Claim | 3 | `/missions/ready`, covers Navigator | HTML `fmCat` with `ready`. No standalone Figma page | Milestone quests, per-card claim, claimed state keeps the list. Amounts come from the server | Same |
| Waiting for Confirmation | 3 | `/missions/waiting`, covers Navigator | HTML `fmCat` with `wait`, plus the owner screenshot cited in report 17 | Partner progress and reward. Pending is disabled and creates no local claim | Same |
| Mission detail | 3 | sheet over the current Mission route | Figma `19167:17699` | Selected mission id. Claim follows D-195. Close dismisses the sheet | Same |
| Waiting detail | 3 | sheet | Figma `19167:18446` | Got it dismisses. Do not add HTML Open Partner App | Same |
| Claim failure | 2–3 | modal, not a route | Content from Figma `19167:19609`; container and labels from D-195 / E-135 | Try Again retries that claim. Close keeps the origin. No balance or claimed change | Same |
| Games / For you | 4 | `/missions/games`, tab state `forYou` | Figma `19161:16951` | Quest open and game launch are different actions | Same |
| Games / All games | 4 | same route, tab state `all` | Figma `19167:21612` | Tab change does not push. Each tab keeps its scroll. Access comes from the server | Same |
| Game filter | 2–4 | sheet | Figma `19167:21934` | Type, Status, Reward, Clear, Filter. Draft until Apply. Do not add the HTML game picker (M18) | Same |
| Quest | 4 | existing `/quest/:id`, states `active` and `completed` | Figma `19167:22711` and `19167:23152` | Completion is not a claim. `19167:22934` launches the game. View Quests returns to `/missions/games`. Claim uses D-195 | Same |
| Apps | 5 | `/missions/apps` | Figma `19163:17101` | Header opens detail. Open app and Music Box Sign up launch that app. Claim uses D-195. Group order comes from the server | Same |
| App detail | 5 | `/missions/apps/:id`, states include downloading | Figma `19170:18368` and `19170:19042` | Real adapter or mock progress, cancel, failure, retry. Do not copy a fixed HTML percentage or a forced failure | Same |
| App states without a new Figma frame | 5 | states of the same detail or list | HTML where no newer Figma frame exists: pending, not confirmed, update, web app, filter, help | Retry and partner state come from the mock. Support stays disabled. Claim uses the server reward id | Same |
| QA list | 6 | `/missions/qa` | Figma `19163:18308` | The selected test opens its own detail | Same |
| QA detail | 6 | `/missions/qa/:id`, states `open` and `full` | Figma `19170:20467` and `19170:21253` | Join and Waitlist stay disabled. Do not build Joined | Same |
| Surveys | 6 | `/missions/surveys` | Figma `19164:17385` | In progress, review, new and full come from the server. Full is disabled. Filter stays disabled | Same |
| Survey intro | 6 | state before the attempt route | Figma `19171:19075` | Selected survey, not a fixed Gaming habits sample. Start calls the server. Do not add the HTML checkbox | Same |
| Survey questions | 6 | `/missions/surveys/:attemptId`; a new question is not a new route | Figma `19171:19506` | Back and Next. Answers and position are kept. Next stays disabled until the required answer. No auto-advance | Same |
| Survey leave | 6 | modal | Figma `19171:19754` | Keep Answering returns to the same question. Leave stays disabled. Question Back is not this modal | Same |
| Survey results | 6 | states `completed` and `screenedOut` on the attempt | Figma `19171:20262` and `19171:20614` | The server chooses the outcome, including an early screen-out. Do not add the HTML Claim. More Surveys opens `/missions/surveys`. Done opens `/missions` (D-370) | Same |
| Platform | 7 | `/missions/platform` | Figma `19164:18593` | Quest, Invite, Play, Profile and Shop follow the approved HTML actions and the server action. Claim uses D-195. Filter uses the shared sheet with backend content | Same |
| Invite | 7 | sheet | Figma where a frame exists, otherwise the HTML invite sheet | Copy code and explanation. Share stays disabled. Code, progress and times come from the server | Same |
| Campaign | 4 | `/campaign/:id`, covers Navigator | Figma `19191:23569`, captured Join state | Join waits for the server, then D-195, then the CTA becomes Continue at content width. Continue launches the game. The visible help control stays disabled | Same |
| History | 3, regression | existing `/shop/history` | Figma `19004:19090`, read-only capture this turn | Reuse the existing page. Back returns to the Mission context. Do not build Mission History | Regression of the existing page |

## Explicitly not built

| Item | Status | What the UI does |
|---|---|---|
| QA after the initial detail: Joined, bug report, My Reports, reply, dispute | deferred | Join and Waitlist on the initial detail stay disabled |
| Ticket and new Support | deferred | Support controls stay disabled |
| Claim All and its result | deferred | No entry is added |
| View Streak, Spin, Share invite | deferred | Those controls stay disabled |
| Games Suggested See All | deferred | That control stays disabled |
| Surveys filter | deferred | That control stays disabled |
| Leave destination | deferred | Leave stays disabled. Done and More Surveys follow D-370 |
| M02 and M03 old compositions | excluded | Not restored |
| M18 game picker | excluded | Not added to the new filter |
| M59–M62 as a Mission History product | excluded | Existing History only |
| New Mission Light | deferred | Not designed and not claimed (E-134, R-113) |
| Campaign help | deferred | Disabled. M10 is not opened |
| HTML success dialog | excluded | Confetti and bottom confirmation only |
| Coming soon pages and substitute routes | excluded | Disabled is the only treatment |

## Component ownership

Design System, after a contract: `filter.sheet`, `dialog.app`. Shared: `feedback.confirmation` and the new confetti variant. Mission presentation: claim error, category tile, task card, quest card, campaign banner, and the App, QA and Survey pieces. The Design System does not import Riverpod, the API or a feature. Home components are not restyled to imitate Mission.

## D-200 Profile expansion and D-201 launch boundary

The owner authorized Profile from the effective HTML You page. `/profile` and its Playtime sheet are implemented under `player_profile`, with temporary authenticated read/review data. A partner web app opens its own platform stage, distinct from the HTML5 game stage. See phase9 and the route ledger. All other deferrals above persist.
