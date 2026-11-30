# Mission feature compositions

## Sponsored quest revision — D-221 / D-222

Read-only source `fIJ70UuEUkL93YMFsNeket`, section `23115:58764`, card `23115:58772`.
The server-selected module owns title, game identity/media, step copy/progress, ordered reward list and ad explanation.
The section composes AppSectionHeader with its existing AD badge slot. The card has a 46px image with 10px radius,
16px outer inset, 12px header gap, 6px-radius Cyan Sponsored badge and original 10px source glyph. Its nested panel
uses 16px horizontal / 12px vertical insets, a 24px title row, 16px gaps, 6px track and 24px reward pills with
4px start / 6px end padding and 12px radius. At source scale the panel is 128px and the card 274px; enlarged text grows.
CTA is the existing small filled accent AppButton (36px, radius10). All visual numbers are generated from the scoped
engineering source. Both sample +5 T slots are intentional (E-138); renderer supports server-selected Points or Tokens.
Start Quest launches only the supplied quest game. Why this ad? reuses shared AdExplanationContent in AppSheet.
Source glyph download and fresh-build visual/accessibility/motion acceptance are pending. Light remains provisional.

Owner: `lib/features/missions/src/presentation/widgets`. These are single-feature compositions (D-067), not new Design System exports. Sources are read-only copy `6j6P4U7CuCpb2veyJfXKoW`; active/deferred scope remains D-193–D-201 and the Mission implementation manifest. Visual acceptance is pending. No new Light source is implied.

| Composition | Source | Contract |
|---|---|---|
| Category |19007:32820,19007:33088 |16px outer radius,12px padding/gap,50px original icon plate,24px title row,6px progress;179px half cards at402px viewport,370px wide Platform. Reward amounts and badge counts are independent inputs. Long content grows. |
| Surface card |19007:33179 and19163:18308 |20px outer radius,16px inset,46px game artwork, separate interactive header and CTA, nested16px panel. Caller prepares all strings and media. |
| Ready/claimed quest |19007:31414; HTML Ready list | Reuse QuestProgress/RewardBadge. Display-ready milestones, status and total; no Home countdown/footer action. Claim is below the panel. A claimed card retains its structure. |
| Reward CTA |19007:33691 |36px minimum visual height,10px radius, source blue/purple/pink paints, complete-surface shared press motion. Claimed/pending use the source inactive36px/radius10 action; command buttons use supported DS variants. Text may grow at2.0x. Identity `mission.reward-button`, provisional until reviewed. |
| Panel/section |19170:18368,19170:20467,19171:19075 | Supported title/body/progress/reward and label/value/bullet slots. The server supplies content and order, not executable widget code or arbitrary style values. |
| Carousel/banner |19007:31414,19163:18308 | Manual PageView; payload count/order and selected dot. Source banner180px. No autoplay and no local invented slides. |
| Campaign hero |19191:23674 | Shared EventOfferCard fullContent variant, original160px artwork before dynamic title/description. No rasterized interface text. |

All card actions use callbacks. These display widgets do not import Riverpod, repositories, localization, routing or platform APIs. Motion comes from generated tokens. Original wallet source artwork is supplied through AppIcon implementations. Dynamic product strings remain in the mock payload; fixed interface copy uses ARB.

## Reconciled detail and terminal contracts

- Page title24/30; group heading18/24; detail section14/18; result22/28. The generated source owns these roles.
- Receipt: four metadata rows produce190px at370px width/1×;20px outer inset,10px row gap,12px footer vertical, original16px reward plate. Long content grows at2×; no clipped values.
- Instructions: typed time/warning/privacy/verified/download/check art42px;12px row inset and original SVG artwork. Product copy remains supplied by the server.
- Status badge:36px minimum, radius10,16px original art, typed timer/full/warning/download, server label. At enlarged text it stacks below the header instead of squeezing the app title.
- Active Quest keeps source66px steps and named-game CTA. Completed Quest is a distinct terminal receipt with no player chrome.
- Profile is a separate HTML composition, documented by D-200 and the phase9 report.

## Hub repair evidence — 2026-11-29

The new reference category rails have full 155px (half card) /346px (wide card) backgrounds even at zero progress.
The filled fraction remains a server input. Reference fixture ratios are65/155,135/155,86/346,95/155,25/155.
Wide Platform rewards align with the bottom of the42px title/summary block. Price Tag pills use source12px radius,
4px start/6px end insets and2px amount/unit gap from the generated scoped facts; campaign insets retain their own contract.
The shared Mission progress fix affects every caller and requires their subsequent frame rechecks.
D-226 keeps the Ready source sample's independent Completed2 of3 label despite three green steps (E-139); the server task
presentation note supplies the display label. The Ready card panel/height, trailing media/badges and sample shelf counts
still need comparison/repair. No new Home card geometry is implied by this Ready repair.

## Ready track source revision — D-221 / D-226

Live read-only context for `23115:58868` confirms a166px nested Quest panel and312px card face. The track Header
has56px above the28px node row and24px below, including its1.5px divider. In the existing flow layout, the22px reward
row plus12px reward/node gap accounts for34px of the top56; Mission therefore uses22px top inset and24px bottom.
Three flex segments share the remaining track width equally. The typed Mission presentation selects this geometry;
Home retains14/16px track insets and its existing fixed50px intermediate segments. At larger text scales the measured
card grows. D-226's server label is independent of the step state. New source10px image radius, registered creator mark,
source gift CTA artwork and exact source reward label inputs remain part of the ongoing card repair.

Source-image headers select the10px-radius presentation and a separate creator mark slot with2px gap. The backend's
`subtitleMark` is optional for card copy; Ready reads the existing registered-mark flag on its server game model.
`MissionSourceTag` supplies the shared Cyan22px-high tag anatomy for Sponsored/Apps, reserving its original10px glyph slot.
`MissionProgressPanel` supplies the shared128px-at-source anatomy with12px vertical inset,24px title row and16px gaps.
Waiting uses its actual rendered274px card rather than the166px base-panel size returned in the instance code context.
Its sample100% rail, Apps label, mark and body copy are backend fixture inputs. Ready's CTA reserves the original20px gift
slot and8px gap; the original glyph is unavailable, so its visual acceptance remains open.

D-227 keeps Mission's one-time fill then a solid green rail, with no recurring stripe controller or static stripe paint.
Home uses its existing default. The settled Mission track is checked for uniform source-green pixels and no recurring frames.
Backend `stepRewardFormats` selects automatic/gain/count formatting per step; absent entries use the prior completed-step
formatting. It changes display formatting only, never reward amounts or claim outcomes. The reference ends with1,000 (no plus).
The existing Shop gift SVG was visually rejected as a different filled/outline variant; never use it as a replacement here.
