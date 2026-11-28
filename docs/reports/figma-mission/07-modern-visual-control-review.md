# Phase 8 — all modern non-twin frames visually inspected

Previous phase report was read before this phase. All Figma calls were read-only. Only discovery reports/source screenshots were written.

## Coverage

All36 non-twin modern Mission source frames have now been visually inspected. Original PNG captures are saved under figma-live/, with SHA256 manifest.42 modern frame records comprise these36 plus6 compact twins; the43rd record is Flow Arrows. This is a source-frame count, not a unique logical page count. Compact/expanded anatomy differences still matter for later implementation.

`modern-control-review.json` / `.md` record visible controls, HTML differences and destination uncertainty for each of36 frames. `frame-links.md` provides exact modern and M01–M62 source links. Never interpret a visible CTA label alone as a verified prototype or backend action.

## Correction to early metadata-only findings

Earlier phase6/7 reports said multiple category section headers contain View All. That observation included hidden layers. Actual current screenshots show Mission Ready/Waiting View All, Games Suggested for you See All, and QA Your tests See All. Other queried header button text is not visibly rendered. The visual review supersedes the broader initial claim. Hidden controls are not new navigation requirements.

## Important newly verified source differences

- Claim-All is a result page with Retry Failed/Done and a failed-row retry glyph. A retry must not imply re-claiming successful entries; final business result belongs to the backend.
- Quest Completed has **Claim Reward**, while HTML arrives there after awarding the final reward. Completion and claiming need distinct state treatment. View Quests destination is not explicitly linked by the available reactions.
- QA Report Sent is a page with My Reports/Done, not Another Bug/Back to Test. My Reports is a strong title-matched target; Done remains context-sensitive/unresolved.
- Screened Out has More Surveys/Done and no separate Claim in the pictured state. Do not conclude from this alone that rewards are automatically posted; the server contract is still authoritative.
- Waiting-for-partner sheet has only Got it; Open Partner App is an older HTML action.
- Game Filter has Type/Status/Reward and no Game selector. Game picker M18 is an older design reference, not a control to insert into this current sheet.
- History Filter has Status/Category/Date chips without custom calendar or game selector. M62 remains an older-only state unless another current entry is found.
- Current App installed detail has card-level Claim Reward. Downloading has Cancel Download. App not-confirmed is a bottom sheet instead of the HTML central dialog.
- Current QA Join and Survey Start screenshots omit the HTML consent checkboxes. This is an explicit source conflict; discovery does not silently decide whether consent should be removed.
- Current QA Joined does not visibly show Leave test or See All reports, though corresponding older flows and modern My Reports page exist.
- My Reports has a new Filter button with no corresponding modern named filter frame found in the current inventory.
- Current Report a Bug form has no visible Known Issues entry, though Known Issues is designed and old HTML/caption navigation points there.
- Platform has a visible View Streak action; HTML corresponding Go is a placeholder. Its actual destination needs source confirmation.
- Music Box Sign up CTA is visible in current Apps but absent from the HTML's already-installed card.
- Current Mission has no pictured Claim-All strip, though Claim-All result is designed and HTML includes the strip. Entry placement is unresolved.

## Nonadjacent design search

An EN-Dark scoped FRAME inventory matched44 candidate names:42 Mission source frames plus2 nested Survey receipt rows. The large Group1 contains only vector arrows, not hidden screens. This adds bounded structural evidence beyond the immediate neighbors. It does not prove no unnamed/frame-differently-named destination could exist. The complete top-level inventory remains available for boundary matching.

## Shared support evidence

Saved captions for P12, P13, P15–P18 and P23, and M44 form text. P23 explicitly names Profile Support/Ticket center as the global entry. HTML account Help opens the old helpme sheet, so the missing Ticket Center entry is a prototype/design discrepancy; do not certify it merely because the renderer exists. P16 has selection then Done, whereas HTML immediately selects/closes. P15/P18 related-order cards are navigable in older design notes but inert in HTML. Keep Mission report context distinct from Shop-specific order receipts.

## Remaining work

Complete modern/older state-by-state mapping and annotated source graph, classify unmatched or changed destinations, audit exact modern entries and old-only fallback proposals. Interactive HTML still has no permitted browser source, so actual runtime branch coverage cannot be claimed. The acceptance audit remains incomplete even though the prior Figma authentication blocker is resolved.
