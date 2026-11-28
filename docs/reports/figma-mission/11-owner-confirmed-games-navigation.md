# Owner-confirmed Games navigation — 2026-11-21

Read the prior owner-assisted review and open questions before recording this phase. Evidence authority: the owner's explicit navigation explanation and exact Figma links in chat. These are confirmed product mappings, not newly agent-executed prototype observations or new live Figma inspections. No application or Figma changes were made.

All links below use file `6j6P4U7CuCpb2veyJfXKoW`. The Games page appearance is Figma-backed; the prior HTML-only reference exception applies exclusively to the Ready to Claim list.

## Confirmed transitions and actions

|Source/context|Trigger node|Result|Classification|
|---|---|---|---|
|[Games page 19161:16951](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19161-16951)|[Filter 19161:17008](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19161-17008)|[Filter modal 19167:21934](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19167-21934)|Open modal|
|Games page tab group|[Tabs 19161:17034](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19161-17034), select All games|[All Games content 19167:21612](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19167-21612)|Switch content/tab state; not evidence for pushing a separate route|
|Games page, For you tab|[Buttons in section 19161:17200](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19161-17200)|[Quest page 19167:22711](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19167-22711)|Navigate to quest; supplied section node is not asserted to identify each individual button|
|Quest page 19167:22711|[Game launch button 19167:22934](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19167-22934)|Open the actual game, supporting HTML5 and installed games|Corrected by owner; supersedes the previously supplied 19167:22933 → outcome mapping|
|Quest page 19167:22711|Entire quest becomes complete|[Completed state 19167:23152](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19167-23152)|Second state of the same logical Quest page, not a separate page reached by the launch button|
|Completed Quest state 19167:23152|Claim Reward (individual control node not supplied)|Receive that game's reward and display confetti|Claim action; completion alone must not be treated as reward already claimed|
|Completed Quest state 19167:23152|View Quests (individual control node not supplied)|[Games page 19161:16951](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19161-16951)|Return to Games, not the Mission landing page|
|Games page|[Claim Reward 19161:17336](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19161-17336)|Confetti, matching the feedback previously described by the owner|Claim feedback; no new destination supplied|
|Games page|[Game action 19161:17388](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19161-17388)|Open the corresponding game|Game launch; concrete launch intent/container not yet specified|
|Games page|[Game action 19161:17543](https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19161-17543)|Open the corresponding game|Game launch; concrete launch intent/container not yet specified|

The owner describes other similar game-opening buttons as launching the game. Do not extrapolate this to every CTA regardless of its backend action. Backend-supplied game/action data remain authoritative; no fixed game or locally invented business outcome is implied.

## Remaining questions

1. Q03 is resolved at the product-flow level by the owner's subsequent clarification: full completion shows the second state; Claim Reward receives the reward with confetti; View Quests returns to Games. Backend eligibility and reward crediting remain authoritative. Exact network, pending/error and retry contracts are not defined by this explanation.
2. Game launches support both HTML5 games and installed games. Concrete hosting/deep-link/fallback contracts remain backend/integration concerns; do not invent them from this navigation explanation.
3. Filter apply/reset/dismiss behavior, Back restoration, exact motion timing, and the hit area of the entire quest card are not established by this explanation.

## Owner correction history

The initial message associated 19167:22933 with opening 19167:23152. The owner explicitly corrected that explanation: launch control 19167:22934 opens the game, while 19167:23152 is the fully completed variant of 19167:22711. The initial edge is superseded and must not enter the canonical product route graph. No new Figma inspection was performed to infer a relationship between control nodes 22933 and 22934.

This owner-confirmed supplement takes precedence over earlier candidate-only associations for the exact edges above. Historical HTML and wireframe graphs retain their source provenance; they must not be rewritten as if the HTML or older design had changed.
