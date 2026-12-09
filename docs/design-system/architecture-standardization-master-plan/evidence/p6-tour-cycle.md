# P6 — tour feature cycle: read-only classification, no code change

Figma access: none needed (code, registers and the P4 pager/tour cycle). 2 call-site rows (`migration-dedup.json`, feature `tour`).

## Locks
Six tour files are modified (uncommitted) by another agent and `lib/features/tour/src/presentation/tokens/` is untracked new work:
`guided_page_tour.dart`, `mission_tour.dart`, `page_tour_plan.dart`, `games_tour_message.dart`, `games_tour_spotlight.dart`, `source_tour_placement.dart`.

## Rows
| Row | Site | Verdict |
|---|---|---|
| IMP-074 `GamesTourSpotlight` -> FIG-034 (Tour Focus Ring `20047:302`) | `guided_page_tour.dart:590` | Blocked: both the call site and the class file are locked. The L1 target `AppTourSpotlight` (CR-06) does not exist yet; it is its own cycle (see `p4-pager-tour-cycle.md`). D-142/D-220 spotlight motion must stay unchanged. |
| IMP-078 `GamesTourMessage` -> FIG-033 | `guided_page_tour.dart:549` | Blocked: call site and class file are locked. Its step dots still use the legacy width 10; the additive `AppPageIndicator` styles `tourStep`/`tourStepCompact` (Master 12/4/4) exist but migrating them is an appearance change (OD-03 Before/After). |

## Result
No migration possible; no file edited; gates unchanged.

## Open
- Re-classify once the other agent commits or releases the tour files.
- Then: create `AppTourSpotlight` (L1, CR-06) and move the message dots to `AppPageIndicator(tourStep*)` in one Before/After PR; motion JSON diff must stay 0.
