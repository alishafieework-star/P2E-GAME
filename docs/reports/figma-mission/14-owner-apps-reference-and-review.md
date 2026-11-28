# Apps reference selection and read-only review — 2026-11-21

Previous phase report was read before this review. Owner supplies exact navigation links and selects HTML for the remainder of Apps except the Figma references supplied. This establishes implementation references; this review changes reports only, not app/HTML/Figma source.

## Owner-confirmed mappings and reference priority

|Trigger/context|Result/reference|
|---|---|
|[Apps campaign slider 19163:17176](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19163-17176)|[Shared Campaign 19191:23569](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19191-23569), reusing the already documented Join/Continue flow|
|[App card Header 19163:17261](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19163-17261)|[App Details 19170:18368](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19170-18368)|
|Same app detail context during download|[App Details — Downloading 19170:19042](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19170-19042), a state of the same logical page|
|Other Apps interfaces/behavior without an owner-supplied Figma reference|Use `docs/Sample/P2E - v2.0.html` as owner-selected fallback. Do not apply this permission to other Mission categories|

Figma-backed Apps overview remains [19163:17101](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19163-17101). HTML fallback does not override those current supplied designs.

## Fresh Figma evidence

Successfully read the four supplied entry/detail nodes with read-only `use_figma`, session c91e2bc6-2bb7-4449-b19f-a3490d39eef7. Stored returned text/property evidence in `figma-live/apps-owner-review-2026-11-21.json`. Visually reviewed fresh screenshots of Apps overview and both detail states returned by the tool.

- Header 19163:17261 belongs to a Partner App card, not the page App Bar.
- Overview has card-header entry plus separate Claim Reward, Open app, Retry, Download, Open web app and Music Box Sign up controls.
- App Details displays four sample step states and one card-level Claim Reward control. The Downloading variant replaces it with Cancel Download and displays download progress in the Install step.
- These are alternative states of an app context, not two arbitrary destinations selected on every header click. State comes from actual app/download data.
- One visible progress sample is 17 / 38 MB. Numbers, names, step counts and content are backend/runtime data, not hard-coded design constants.

## Effective HTML evidence

Source: `docs/Sample/P2E - v2.0.html`. Final Apps overview definition is line 8515, replacing the earlier 8207 definition.

|Source|Observed implementation|
|---|---|
|8516 and 8518|Card header calls waOpen; banner uses shared campaign action|
|8519 and 8242|Claim is per app step; prototype sets claimed flag, changes points, logs history, then calls wmClaimed|
|8067–8072|wmClaimed triggers confetti and opens a reward-result dialog; it is not only a small bottom toast|
|8520|Overview Open app button calls waOpen, which navigates to wApp (8224), not actual app launch|
|8521 and 8244–8247|Retry opens Not confirmed dialog; retry closes it and displays a 48-hour-window message. The prototype does not establish a real server retry operation|
|8522|Overview Download opens app details; actual download action is inside details|
|8523 and 8227/8232|Open web app and installed-app Open are placeholder soon actions; copy indicates web apps run inside MyGame|
|8524|Music Box has no Sign up CTA/action in the effective HTML, unlike current Figma|
|8221–8223|App filter sheet contains Show, App type, Step type, Reward, Sort by. Chips toggle; Clear and Show merely close the sheet. No genuine result filtering is established|
|8228–8241|Download loading/failure/retry/cancel and update variants exist. 62%, 2200ms forced first failure and a 900ms fake update are demonstration mechanics, not real download/integration contracts|
|8525|How apps work opens shared explanatory content|

HTML structure/animation can be used where selected. Backend ownership of eligibility, app actions, rewards and state remains effective. Do not ship local reward mutation, fake installation completion, placeholder soon behavior or fixed progress as real business outcomes.

## Questions raised for owner

1. Does the overview Open app CTA launch the actual app, while the header opens detail? HTML currently sends both to detail, whereas the separate CTA wording suggests launch.
2. Does Music Box Sign up open the corresponding app/web app to register, or a dedicated in-MyGame interface? Figma adds the CTA, but HTML supplies no destination.
3. Should app-step Claim Reward retain the HTML confetti + reward-result dialog, or use only confetti + bottom message as in the previously confirmed quest-list flow? Do not silently copy the quest-list exception into Apps.

No answers are inferred from missing handlers. App filter's presentation is HTML-backed under the owner's fallback instruction; functional filter outcomes need backend configuration rather than copying the cosmetic demo behavior.

## Owner answers — all three questions resolved

On 2026-11-21, the owner explicitly confirmed:

1. Overview **Open app** launches the corresponding actual app. The card **Header** continues to open app details. This supersedes the HTML overview CTA's waOpen-to-detail behavior for that CTA only.
2. Music Box **Sign up** opens the corresponding actual app for registration. No separate in-MyGame registration page is introduced. Exact launch data remain backend-supplied; no unsupported deep link is invented.
3. Apps **Claim Reward** shows **confetti and a bottom notification only**. Do not open the HTML wmClaimed reward-result dialog. This feedback decision applies to the Apps claim interaction, including the overview and app-detail contexts; it does not change server authority over reward eligibility/crediting.

These answers supersede the unresolved status of the three questions above. They do not resolve unrelated deferred Surveys questions, download integration details, Back restoration or filter data contracts. Reports only were updated; no product implementation occurred in this phase.
