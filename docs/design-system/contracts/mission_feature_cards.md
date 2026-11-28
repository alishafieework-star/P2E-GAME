# Mission feature compositions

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
