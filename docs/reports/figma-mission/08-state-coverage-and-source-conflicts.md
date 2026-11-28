# Phase 9 — all numbered Mission states reconciled

Previous phase/progress reports were read before this phase. Design and HTML remain unchanged. Only reports and original Figma captures were written.

## Deliverables consolidated

- `mission-state-reconciliation.json` and `.md` account for every M01–M62 state, its exact older Node ID, caption, HTML context/status, current semantic family candidates and state-specific caveats.
- `wireframe-navigation-evidence.json` contains190 caption-directed transition groups. `wireframe-navigation.mmd` is the older design's graph, explicitly separate from the183-group HTML graph. Unnumbered destinations are preserved as descriptions rather than invented Node IDs.
- `modern-control-review.md` covers current visible controls. Modern source links and original screenshots remain the appearance evidence; old diagrams do not override them.

State-specific classification of62 older states:17 have a current same-purpose pictured state;20 have related current frames with material control/semantic changes;23 have only an older exact-state reference established;2 belong to the removed/unentered For You composition. These categories describe source reconciliation, not implementation completeness. A modern parent-family match does not certify all its old states.

HTML source classification:54 have a source path or conditional state identified (runtime unverified);2 have no effective entry after the For You changes;1 list loading/error renderer is absent;2 have renderer branches without a proven normal entry;3 use the wrong generic filter variant. All62 are accounted for, but none is interactively certified.

## Source gaps exposed by reading every caption

1. M38 issue rows are described as opening read-only Issue detail. HTML/current list rows do not establish that destination, and no separate matching current frame was found.
2. M52 describes multi-choice, image choice and ranking variants in addition to pictured rating/text. The final HTML provides a single-choice/rating fixture; these extra type contracts cannot be called implemented or visually specified from the one modern choice frame.
3. M24 says download retry resumes from the reached percentage. HTML simply repeats its fixed62% simulation before failing/succeeding. Do not mistake that for resumable download physics.
4. M44 states support submission changes the report to Disputed/M45. HTML does change the report state, but navigates through Ticket Sent. This is an intermediary difference, not proof of an unrelated form.
5. M59 caption incorrectly calls P12 a Ticket Center; P12/P23 source captions clarify P12 is New Ticket and P23 is Ticket Center. Preserve this cross-reference error instead of following the wrong number.
6. M31/M49 explicitly require consent. Modern visible frames omit it. Current appearance priority does not authorize claiming the requirement has been deliberately removed.
7. Claims fail/retry/partial outcomes exist in design, but HTML only exercises selected seeded failure cases. Real server outcomes/expiry/authorization remain backend-owned; discovery creates no production API behavior.

## Bounded destination search

A read-only EN-Dark FRAME search examined15746 frame records and retained named Ready/Waiting/Issue/Filter/Streak/Quest/Past-test candidates at least300×250. Saved in figma-live/modern-destination-search.json. Matches for Ready/Waiting are embedded section frames, not standalone View All pages. Streak matches include Home's270px Daily Streak sections and Platform's Login streak card, not a standalone Streak screen. This is a bounded negative finding; it does not prove that no differently named design exists.

All42 modern Mission root frames and their queried descendants have empty prototype reactions in the inspected API view. Saved in all-modern-reaction-audit.json. Drawn arrows and explicit labels/captions provide flow evidence; no executable prototype link was available to remove remaining uncertainty. Instance internals may follow library behavior and are not a separate executable end-to-end prototype proof.

## Compact/Expand conflict inside current Figma

Source text sequences match for the five category compact/expanded pairs. This is text evidence only, not visual equality. Mission differs: Compact orders Games/Apps, QA/Surveys, then Platform; Expand orders Games/Apps, Platform, then QA/Surveys. The compact screenshot has ring progress, while expanded category artwork differs. Compact places Navigator at the bottom; expanded source places its Footer before Body near the top.

Both frames remain the same logical Mission destination. Their conflicting composition must be resolved before an exact appearance implementation; do not invent an adaptive breakpoint explanation because both widths are402. Backend owns configured module order, so this is a reference/example disagreement, not permission to hard-code either order.

## Campaign boundary

Mission captions explicitly name C14 in Campaigns section. Its current older caption opens modules for missions, board, lottery, games, videos and community. The approved discovery boundary records these as separate modules rather than mapping the whole app. Mission-owned excursion behavior already traced in HTML is Join/claim/game continuation/Back. C14/C15/C16/C22/C32 source captions show richer join and mission flows; they are not equivalent to HTML's instant local Join/Claim. Broader campaign production scope is not added by this discovery.

## Remaining gates

All source states now have an explicit disposition. Remaining work is current proposed/inferred graph consolidation, confidence/ambiguity reporting, and interactive HTML verification. The last gate still requires a browser-permitted source. No local-file workaround has been attempted, as required by the tool's policy denial.
