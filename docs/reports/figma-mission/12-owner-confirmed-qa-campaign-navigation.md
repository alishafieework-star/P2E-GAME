# Owner-confirmed QA entry and Campaign flow — 2026-11-21

Read the preceding Games clarification before this phase. Evidence: owner's exact Figma links, explicit interaction descriptions, join-confirmation screenshot and annotated Continue campaign screenshot. Targeted read-only HTML inspection corroborates the campaign sequence. No browser interaction was executed by the agent and no app/HTML/Figma source was changed.

## Confirmed scope and mappings

|Context|Trigger|Destination or effect|
|---|---|---|
|[QA Testing page 19163:18308](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19163-18308)|[Slider 19163:18382](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19163-18382)|[Campaign page 19191:23569](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19191-23569)|
|Campaign page|[Join 19191:24193](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19191-24193)|Join campaign, show confetti and join-confirmation message; replace Join with Continue campaign|
|Campaign, joined state|Continue campaign (no exact Figma control node supplied)|Open the campaign's actual game|
|QA Testing page|[Section/control 19163:18508](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19163-18508)|[QA test detail 19170:20467](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19170-20467)|
|QA test detail|Alternate state, not a newly described click transition|[Alternate detail frame 19170:21253](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19170-21253)|

The supplied section nodes identify the intended entry areas; this does not independently prove all descendant/card-body hit areas. The two QA detail frames represent states of the same logical detail page; do not introduce a route between them merely because both were supplied.

## Campaign behavior and explicit layout change

- Before joining: Join campaign CTA.
- On joining: confetti and a confirmation message. Owner screenshot shows “You joined the campaign”.
- After joining: Join disappears and Continue campaign replaces it.
- Continue campaign opens the actual game.
- **Owner-required difference from the HTML screenshot:** Continue campaign must fill the available content width. Do not preserve the narrow intrinsic-width CTA shown in the prototype. Exact final geometry should use shared page/button contracts; no new raw visual values are approved here.
- Current Figma remains the Campaign appearance reference. The HTML explains this join-state sequence; no blanket HTML appearance exception is granted to Campaign.

Static corroboration in `docs/Sample/P2E - v2.0.html`:
- Line 6585 conditionally renders Join or Continue campaign; the joined control carries `data-go="game"` and the selected campaign game id.
- Line 6682 `joinCamp` sets the prototype joined flag, triggers `confetti()`, shows the campaign toast and re-renders the same page.
- The prototype's local joined flag is demonstration logic. Product membership, game selection and campaign outcomes remain backend-owned.

Screenshot evidence: `C:/Users/alish/AppData/Local/Temp/codex-clipboard-67164099-5b1f-465e-a132-5f6b944e168a.png`, plus the browser-comment marker screenshot supplied in the same message (no independent local file path supplied for that marker image).

## Boundary and remaining evidence

Owner explicitly limits this QA review to the entries and states above. Do not request or infer the rest of the QA join/report/consent flow from this message. It does not resolve Q08 consent requirements or establish filter behavior, test-detail actions, modal dismissal, Back restoration or transition timing. Campaign game launch is the required excursion; general Games navigation is outside this entry review.
