# Owner-confirmed Surveys navigation — 2026-11-21

Read the previous QA/Campaign report before this phase. Evidence: owner's exact node links and flow explanation, cross-checked against previously saved read-only Figma metadata for terminal frames. This is not a fresh live Figma read or agent-executed runtime test. No application, HTML or Figma content was edited.

## Confirmed entries and state sequence

|Context|Trigger|Destination/effect|
|---|---|---|
|[Surveys 19164:17385](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19164-17385)|[Slider 19164:17455](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19164-17455)|[Shared Campaign 19191:23569](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19191-23569)|
|Shared Campaign|[Join 19191:24193](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19191-24193)|Same previously confirmed joined state: confetti, confirmation, Join replaced by full-content-width Continue campaign, which opens the game. Reuse the shared flow; no duplicate Campaign page|
|Surveys|[Entry button 19164:17586](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19164-17586)|[Survey introduction 19171:19075](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19171-19075), showing initial information|
|Survey introduction|Proceed into survey; exact trigger node not supplied|[Question page 19171:19506](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19171-19506)|
|Question page|Attempt to leave|[Exit-confirmation modal 19171:19754](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19171-19754)|
|Question flow, owner additionally references [19171:19511](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19171-19511)|Answer current question, then next question|Repeated question/answer states of the survey; do not allocate a distinct route per question or assume immediate auto-advance without a defined interaction|
|Question flow|Survey ends with completed outcome|[Completed 19171:20262](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19171-20262)|
|Question flow|Survey ends with screened-out outcome|[Screened Out 19171:20614](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19171-20614)|

The owner identifies the two possible terminal screens. The client must render backend-provided questions, order and outcomes; no hard-coded question count, answer-based eligibility rule or reward award is approved here.

## Source-supported interpretation of the outcomes

- Saved `figma-live/19171-20262.json`: frame name Survey Completed; Thanks for your answers; quality-check reward copy; sample 8 / 8 questions.
- Saved `figma-live/19171-20614.json`: frame name Survey Screened Out; Not a match this time; small-reward copy; sample 2 of 10 answered; reason The partner needs other players.
- Therefore Screened Out is a qualification/matching outcome and can describe an early termination, not merely a second success illustration after every question. This interpretation comes from design evidence; exact eligibility and credit timing remain server-owned.
- Numbers and survey titles are sample content, not constants. Q10 credit timing is not resolved solely by identifying result pages.

## Still not specified by this clarification

- Exact Done and More Surveys destinations on the terminal pages.
- Exit modal Leave destination, answer preservation/discard semantics and Stay dismissal behavior.
- Whether selecting an answer itself advances or a separate Next action does so; do not infer a new interaction from the wording alone.
- Q08 consent requirements remain unresolved; the introduction-to-question edge does not approve adding/removing consent.

Figma appearance remains authoritative for these pages. HTML may provide interaction evidence but is not granted a full-page appearance exception here.

## Deferred owner question

Owner explicitly requested deferring the question about Done / More Surveys result destinations and Leave modal destination. Keep it open and ask again during the later unresolved-route review; no destination is approved by this deferral. Do not block the next discovery branch on this answer.
