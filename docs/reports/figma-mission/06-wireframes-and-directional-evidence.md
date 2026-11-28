# Phase 7 — wireframes, captions and directional evidence

Read the previous phase report and progress before starting. All design reads in this phase were nonmutating. No application code changed.

## Important expansion of source coverage

Wireframe page19118:17474 exists. Metadata on this whole page twice returned Transport closed; a bounded read-only Plugin API inventory succeeded instead. Its Mission section19118:26467 contains **all62 numbered M01–M62 frames**, plus63 caption/notes frames and viewport/row annotations. The complete child inventory is saved in figma-live/wireframe-mission-inventory.json. Captions were split into two bounded batches after an initial59079-byte return exceeded the tool limit; both successful batches are saved untruncated.

The modern EN-Dark Mission inventory still has42 screen/state source frames plus1 Flow Arrows container. The62 wireframes are older design states, not62 additional modern product pages. They must not silently override the newer appearance or reintroduce the removed Mission For You layout.

`figma-html-mapping.json` now has40 logical HTML-to-Figma semantic candidate rows. Modern candidates and older wireframe candidates are separate; all rows still require per-state visual/interaction reconciliation. It is not a final match certificate.

## Direct caption evidence

- M18 game picker explicitly returns to M17 filters, including X/swipe dismissal; HTML replaces that overlay and refreshes the underlying Games page instead (8191–8196). This is now a proven source conflict rather than a missing behavior guess.
- M30 QA filters, M47 Survey filters and M57 Platform filters each have their own category-specific designs and apply/reset semantics. HTML routes all of them to App filters. Do not reuse that prototype shortcut as the intended UI.
- M62 custom range Apply returns to M61 with range set, and M59 summary follows the range; HTML does not persist the selection.
- M09 defines loading skeletons followed by a list-load failure and retry/support. This state is in Figma wireframes even though the current HTML has no matching renderer or request branch.
- M44 explicitly shares the Shop P12 ticket form with Mission/QA section and linked report; topic uses P16 and Ticket Center is P23. Shared support therefore has actual design evidence, not merely matching names.
- M43 defines dispute restrictions: three open disputes, seven-day window, and one dispute per report. Those are design notes; backend owns the actual decision. HTML's scenario toggle only demonstrates one limit.
- M54/M55 describe normal completion Claim versus quality-check review. Newer EN-Dark Survey Completed says reward added after quick check and exposes no immediate Claim in the inspected screenshot. Preserve both sources and flag changed behavior; never silently replace newer composition with old dialog.

## Directional arrows and reaction scans

Read-only vectorNetwork evidence for28 Mission Flow vectors provides start CIRCLE_FILLED and end ARROW_LINES caps plus absolute transforms. Derived global endpoints and nearest screen candidates are saved in figma-live/arrow-frame-associations.json. Each endpoint is46px outside a relevant frame edge, consistent with deliberate annotation attachment.

This strengthens flow direction evidence but does not identify the exact control or prove a prototype action. Examples requiring caution:

- QA Full -> QA Joined annotation crosses a waitlist/capacity condition; it does not prove immediate Join on a full test.
- Survey Leave Modal -> Completed arrow is laid out in the row; it cannot override the explicit modal's Leave/Stay meanings.
- Mission expanded annotations point to Mission Details, Claim-All and History. Ready/Waiting View All destinations are not proven by those arrows.

Reaction scans of ten key modern frames and their queried descendants returned no nonempty reactions (stored node counts in mission-vector-and-reactions.json). Do not extrapolate that to the entire document. For these frames, the design uses drawn annotation arrows rather than available prototype reactions.

## More precise current-design differences

Visible text reads (excluding hidden ancestor content) were saved for12 outcome/quest/survey frames. Instance contents are not fully expanded by that query and must be inspected through source context/screenshots before claiming button completeness.

- Modern QA Past Tests says No past tests yet; HTML wQAEmpty says No open tests right now. Shared entry name alone is not a semantic match for an empty active list.
- Modern QA Report Sent is an outcome page with report metadata and says review within3days. HTML qaSend opens a dialog and says within48hours.
- Modern Quest shows5steps and a550-point track with different titles/reward partitions from HTML Railway quest. These are dynamic sample values, but component anatomy and state semantics still require comparison.
- Modern Survey Intro represents Puzzle games/10questions, while Question/Completed represent Gaming habits/8questions; this is a generic survey template with mixed sample contexts, not proof that one survey changes identity mid-flow.
- Modern Screened Out is an outcome with answered2of10 and10point reward. Exact post-result actions still need screenshot/instance review.

## Current remaining work

Review all modern CTA/overlay source and category View All controls, read wireframe support/campaign references to close boundary flows, distinguish modern-versus-wireframe-only states, update final screen/state counts and confidence. HTML interactive verification remains externally gated by the browser local-file policy. No Figma authentication blocker remains in the successful reads, although oversized whole-page metadata transport calls require bounded queries.
