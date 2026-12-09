# P6 — home feature cycle: read-only classification, no code change

Figma access: none needed (code and registers). 3 call-site rows (`migration-dedup.json`, feature `home`).

## Locks
12 home files are modified (uncommitted) by another agent: `home_reel_screen`, `home_stories_section`, `home_story_screen`, `home_streak_section`,
and widgets `home_event_banner`, `home_reel_tile`, `home_sponsored_card`, `home_story_tile`, `home_streak_card`, `home_streak_sheet`, `home_viewer_chrome`, `home_why_ad_sheet` (Home v2, D-240).

## Rows
| Row | Site | Verdict |
|---|---|---|
| IMP-056 `_CoinTag` -> FIG-029 (Price Tag) | `widgets/home_streak_card.dart:97` | Blocked (locked file). Candidate for the L2 `PriceTag` (`p5-pricetag-cycle.md`) once released; check appearance then (Before/After if it differs). |
| IMP-080 `HomeAppBarContent` -> FIG-035 (App Bar) | `home_screen.dart:44` | Already a thin Riverpod wrapper around the canonical `AppBarContent` (data wiring: balance, profile, avatar, actions). WRAPPER, not a duplicate. No migration. |
| IMP-197 `HomeSponsoredCard` -> FIG-088 | `home_discover_section.dart:57` | The call site is clean, but the class lives in locked `home_sponsored_card.dart`; promotion to L2 (and any merge with the games Sponsored card, FAM-22) edits it. Blocked. |

## Result
No migration possible; no file edited; gates unchanged.

## Open
- Re-classify when the Home v2 files are committed or released: `_CoinTag` -> `PriceTag`, `HomeSponsoredCard` -> L2 with the Games Sponsored card.
- `HomeAppBarContent` can be registered as a WRAPPER (ADR-DS-08) if the owner wants the row closed.
