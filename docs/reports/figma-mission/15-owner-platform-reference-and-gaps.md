# Platform reference selection — 2026-11-21

Read the prior Apps clarification before this phase. Owner selects [Platform main frame 19164:18593](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19164-18593) for the landing page appearance and `docs/Sample/P2E - v2.0.html` for outgoing flows. This records the reference selection only; no implementation or Figma mutation is performed.

## Read-only HTML inspection

The effective Platform renderer is screens.wmPlatform at lines 8555–8564, replacing 8404. It consumes WPL at 8398–8403.

|Entry/action|HTML behavior and source|Disposition|
|---|---|---|
|Campaign banner|Shared cBanner, 8561|Reuse shared campaign flow; destination/content remain backend-driven|
|New player journey header/progress/Claim step reward|wmOpen with nplayer, 8562–8563|HTML quest flow reference, not immediate reward credit merely from tapping the entry|
|Claim|plClaim, 8412; wmClaimed, 8067 onward|Prototype confetti plus reward-result dialog; confirm whether newer toast-only feedback also applies to Platform|
|Play|data-go games, 8557|Games destination is supplied|
|Profile Go|data-go profile, 8557|Profile destination is supplied|
|Shop|data-go shop, 8557|Shop destination is supplied|
|Invite|plInvite, 8414–8420|Invite sheet, progress, code copy, explanatory rules; Share invite link is only soon placeholder|
|Spin|data-act soon, 8557|No implemented wheel destination in this effective action|
|Weekly streak Go / current Figma View Streak|HTML soon action, 8557; current visual-action discrepancy previously documented under Q06|HTML cannot provide a complete streak destination|
|Filter|plFilters delegates to waFilters, 8413|Opens Apps-specific filters, not a Platform-specific contract; owner choice still required|

The reference instruction is sufficient to choose sources, but missing placeholder destinations cannot be inferred from it. Do not clone the prototype's fixed login reward or local claimed flags as backend behavior. Existing server-driven rules still apply.

## Questions retained

1. View Streak, Spin and Share invite link have no complete action destination in HTML. Defer these destinations or obtain their intended behavior/reference; do not invent a screen.
2. Should Platform Claim use only confetti + bottom notification, as explicitly approved for Apps/Ready to Claim, or retain the HTML reward dialog? Prior approvals are scoped and are not silently generalized here.
3. HTML Platform Filter incorrectly reuses Apps filters. Which Platform criteria should it show, or should this filter decision be deferred?

The user has not yet answered these questions. Other HTML-backed outgoing flows are recorded without reopening previously supplied Figma appearance references.

## Owner answers and shared-filter requirement

Owner explicitly answered on 2026-11-21:

1. Defer View Streak, Spin and Share invite destinations. Keep them open for the later unresolved-route review; no destination is inferred.
2. Platform Claim shows **confetti + bottom notification only**, without the HTML reward-result dialog.
3. Defer the exact Platform filter labels/options, but **retain the existing filter structure**. Titles/names and options are backend-provided, not fixed Apps copy. The modal must be added to the shared component library as a reusable filter component, rather than copied into individual features.

This supersedes the unanswered status above. The shared-filter requirement is an implementation backlog item, not an implementation performed in this discovery phase. Reuse the existing structural presentation and interactions; concrete filter configuration, stable identifiers, selected values and result application must follow the server contract. HTML's cosmetic close-only Show/Clear handlers do not establish functional server filtering. Do not hard-code Platform or Apps names into the shared component or invent unrestricted server-defined rendering.

No additional blocking reference question is identified for the currently reviewed Platform scope. Deferred destinations and backend filter configuration remain explicitly open. This does not certify every Mission branch or replace future component-contract work.
