# Phase 3 — navigation ledger and remaining coverage

This phase starts from `00-progress.md` and `01-static-flow-findings.md`, reread before extraction. All findings below are static source evidence. Live Figma matching and interactive traversal are not complete.

## Artifacts and counting

- `screen-inventory.json` / `screens.csv`: logical pages, sheets, dialogs and boundary markers. Supplied Figma nodes are hypotheses, explicitly unverified.
- `navigation.json` / `navigation.csv`: 133 manually interpreted transition/control groups, with source line and excerpt. One group can represent several conditional controls. These are not 133 individually executed interactions.
- `navigation.mmd`: the same partial static graph. Self-state transitions remain in the ledger rather than overcrowding the diagram.
- `effective-definition-candidates.json`: lexical assignment index. Last assignment can wrap an earlier implementation; this is not an AST reachability proof.
- `control-candidates.json`: 188 source attribute/inline-handler occurrences, including superseded renderers. Dynamic template references are explicitly marked. It is not the denominator for a completed runtime coverage percentage.
- `mission-controls-english-excerpt.txt`: shortened translation calls for reading; numbered original excerpts and original HTML remain authoritative.

The ledger currently has 57 nodes: 28 logical page contexts (including two `fmCat` contexts), 23 overlays and 6 context/boundary markers. These are provisional HTML analysis counts, not Figma frame counts or a final implementation scope. Shared headers and module-boundary continuations remain under review.

## Navigation and dismissal distinctions

1. `go` pushes the current different screen unless `clear` is specified (4572). `back` pops history, with a Home fallback from Mission (4573). Parameters stored in U/WS are mutable and are not restored with history.
2. Generic `data-go` dispatch uses `navTo` for Home/Mission/Games/Social/Shop, otherwise `go` (6084). `navTo` clears history and uses tab mode (5830). Therefore Play actions targeting Games leave the Mission stack, while Profile and Leaderboard use pushes. Returning to the exact prior Mission view is not guaranteed by the prototype's generic navigation.
3. `render` clears the overlay immediately (4586). State refreshes that call render can therefore dismiss an overlay without its close animation. This is a prototype behavior to compare, not an approved target behavior.
4. `sheet` and `wDlg` replace a single overlay container (4734–4737,7986–7987). Picker opened from a filter replaces that filter; it is not a nested overlay stack. Choosing a game closes the picker, refreshes the underlying screen and writes the Game-filter state (8196).
5. Scrim and `data-close` dismiss sheets/dialogs. `closeOverlay` removes them after 280ms (4630–4633). Escape handling is not established for these generic Mission overlays; do not infer it from unrelated helpers.

## State matrix for interactive verification

| Family | Required cases | Static evidence | Interactive status |
|---|---|---|---|
| Mission | five categories; Ready/Waiting View All; claim unclaimed/claimed; aggregate partial-failure/retry; header history and wallet/avatar exits; sliders |7537–7560,8047–8081,8147|Pending|
| Games | For you/All; selected/cleared game; game with no matching WGM entry; disabled Hokm; filters/picker; ordinary and suggested mission sheet; quest; direct claim; Play exit |8178–8196,8491–8512|Pending|
| Quest | game/platform; current/locked/done/claimed/expired step; optional step reward; final ready/claimed; ended; completion; Help; support; Back after context change |8109–8143|Pending|
| Apps | Partner/Taxi/Book; claim and claimed; pending; not-confirmed retry/support; download initial/in-progress/cancel/fail/retry/success; update required/updated; placeholder web app |8199–8247,8515–8525|Pending|
| QA category | active-test absent/present; open/full test; past-tests empty state; help; filter reuse |8271–8273,8528–8538|Pending|
| QA participation | consent disabled/enabled; join; waitlist join/leave; joined no-valid/valid/claimed earnings; paused controls; leave confirmation/stay/leave |8276–8298|Pending|
| QA reporting | required fields/severity; attachment feedback; draft retained; known-issue search; submit; report-another/back; report filters/detail; needs-info reply; rejected/duplicate/dispute/capped-dispute; linked ticket |8299–8347|Pending|
| Surveys | consent; question unanswered/answered; previous; first-question Rarely screen-out; leave/stay/resume; normal completion/claim; quality-review scenario; consolation claim; shared fixed intro across differently named cards |8364–8395,8541–8552|Pending|
| Platform | ready claim; claimed; new-player quest; invite details; Play/Profile/Shop exits; Spin/Go placeholders; reused filter |8398–8420,8555–8564|Pending|
| History | category chips; waiting strip; non-quest fixed reward detail; quest completed/expired; filter chips; game picker; date-range picker; report/support |8433–8464|Pending|
| Support | Mission/QA context; section resets topic; topic/description; send; sent screen; section-specific Back; conversation open/answered/closed; reply; rating/cancel/close; new ticket |8721–8769|Pending|

Scenario toggles and seeded data are not shipping requirements. Test-only simulation must not be mistaken for server authority or real download, verification, claim, attachment or dispute processing.

## Remaining closure work

- Trace shared wallet/avatar/history and carousel controls from the final render helpers, including generic data-act handlers assigned with Object.assign.
- Follow Campaign as a Mission-owned excursion through its task completion/return; do not recursively map the entire Games module.
- Review global keyboard and capture-phase listeners for overrides that affect the listed controls.
- Reconcile source occurrences against active renderer/helper call paths before marking controls covered or unreachable.
- Obtain live Figma access, search across the design file, map every logical context and overlay or explicitly document an actual bounded no-match search.
- Execute interactive cases on an allowed browser source. The local-file attempt was policy-denied, so no alternate local server or other workaround has been used.

No readiness certification or completed-discovery claim is made by these artifacts.
