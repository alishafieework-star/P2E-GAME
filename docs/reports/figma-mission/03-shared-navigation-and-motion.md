# Phase 4 — shared entries, Campaign and motion

Previous reports `00-progress.md`, `01-static-flow-findings.md` and `02-navigation-ledger.md` were read before this phase. All observations remain static. Figma and browser confirmation are outstanding.

## Updated ledger

Current machine-readable ledger: 73 nodes, 183 interaction groups. Types: 29 Page contexts, 17 Sheets, 6 Dialogs, 1 Account Overlay, 18 module boundaries, 1 placeholder marker and 1 contextual return. These supersede the intermediate counts in phase3. Boundaries are not additional Mission pages. None is live-Figma or runtime certified.

Graph endpoints were checked against inventory: no dangling references. This proves internal data consistency only. `wTix` (Ticket center) has no entry in the current Mission graph: keep it as a shared candidate rather than claiming Mission can open it. Ticket form/sent/conversation are source-reachable through Mission/QA support.

## Shared entry findings

- Mission uses `fTab` -> `tabBar` -> `walletBar` (7482–7485,5831–5834). Avatar opens Account; coin-plus enters Shop with cleared history; point/coin balance text has no separate action in that helper. The Help slot is replaced with Mission History.
- Category pages use `cPage` -> `subBar('fmHist')` (8485). Avatar becomes Back, while coin-plus and History remain. Ready/Waiting use `fSub`, and QA empty/History use `wSub`, with the same relevant header exits.
- Account menu has section exits to Profile, Wallet, My games, Invite, purchase History, Settings/Language, Help, legal, account management, Plus, account switching and sign-out (6159–6201). These are global-module boundaries; their unrelated interior navigation does not expand Mission discovery to the whole app.
- Account handlers for achievements/playtime exist but no matching `data-acc` controls were found by full-file search. Do not add reachable edges solely from the unused handler branches.
- Account-menu navigation stores a return marker. The later Back wrapper at7398–7399 restores the Account menu on return to the recorded stack boundary. This refines the original simple history-pop description.
- Mission bottom navigation clears stack when selecting another tab. Selecting the current Mission tab only scrolls to top (5829–5830).
- Mission carousel mount only updates dot classes on scroll (7489–7490). Hero cards have no CTA in the effective Mission renderer; do not invent hero navigation from copy suggesting a campaign.

## Campaign excursion

Category banners use `cBanner` -> campaign handler (8483,6681). Banner title/content can describe different campaigns, but navigation uses fixed game `coc`, with `k` selecting its event. This is a prototype content/routing mismatch, not proof that those differently named campaigns should share final details.

Campaign base renderer6577 is wrapped at6836. Before joining, Join updates local joined state and refreshes. After joining, an active quest card and reward rows are inserted. First step is seeded complete and can be claimed through `campClaim`6851; remaining Play actions call shared gameplay. Continue campaign enters the selected Game detail. Back follows the prior stack; bottom Games navigation exits that stack. Share invokes the browser/native share facility or only displays a fallback toast; it was not executed during this audit.

This is a cross-module excursion associated with Mission. Final game-detail/gameplay implementation behavior and their complete unrelated graph are not certified here.

## Motion and physical interactions

| Interaction | Static source behavior | Evidence |
|---|---|---|
| Page forward/Back | entering body420ms,50ms delay, translate28px; outgoing260ms translate30px and scale.985; mirrored RTL CSS |291–301,1079,4585–4605|
| Tab switch |300ms fade; persistent chrome excluded from that animation |1088–1089,5830|
| Sheet open |460ms up with shared cubic-bezier(.22,1,.36,1); scrim280ms fade |287,400–401|
| Sheet close |280ms down using cubic-bezier(.4,0,1,1); scrim260ms; DOM removal280ms |404–408,4630–4633|
| Dialog open |320ms spring, scale.92/translateY8px to rest; shared scrim |3990–3991,7986|
| Nested picker |replaces overlay; parent filter not retained as an overlay stack |4734,7986,8191|
| Sheet grab tap |movement under6px toggles fullscreen |7632–7636|
| Sheet grab drag |up more than30px expands; down more than90px collapses full sheet or closes compact sheet |7633–7637|
| Sheet background |locks scroll while mounted; restores previous overflow when removed; wheel/touch outside sheet prevented |7627–7631|
| Fullscreen expansion |max-height320ms; transform250ms; radius320ms |3306–3309|
| Account return |Back wrapper reopens menu after60ms, or immediately for reduced motion |7398–7399|
| Reduced motion |render skips page animations; closeOverlay clears immediately; CSS exceptions vary by component |4432,4592–4608,4632; full CSS review remains needed|

These are HTML measurements, not new motion tokens or implementation decisions. CSS cascade, actual event timing, focus, keyboard and Reduced Motion behavior still need runtime verification. In particular, a generic render clears an overlay directly, and the generic sheet/dialog code does not establish Escape handling. The only explicit generic Escape hit found belongs to a different legal overlay helper (4717), so it cannot be generalized to all Mission modals.

## Further discrepancies

- Campaign banner routing is fixed to Clash of Clans despite the displayed title often referencing another campaign.
- Games All can select games absent from `WGM`, resulting in no corresponding Your games group. Do not infer a missing Game-specific Mission detail destination from the visual list alone.
- Sheet drag behavior differs from a simple open/close modal and must be included in interactive scenarios.
- Global account access makes many app pages transitively reachable in a literal graph; module-boundary stopping rules prevent mapping the whole app, while recording the entry and return behavior explicitly.

## Pending gates

Figma is still unauthenticated; no bounded live search has yet established any HTML-only design gap. Browser file navigation is policy-blocked. Owner was asked for an accessible web URL rather than attempting a local serving workaround. Source scan/graph consistency do not replace either gate.
