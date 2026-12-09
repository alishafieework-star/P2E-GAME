# P6 — legal feature cycle: classification only, no code change

Figma access: none needed (code and register analysis only; Figma stayed read-only and untouched).

## P6 baseline (`component-reconciliation-final-audit/data/migration-targets.csv`, 438 rows)
player_profile 158, shop 84, missions 76, games 60, auth 20, home 8, legal 8, onboarding 7, tour 2, shared widgets 11, unmapped 4.
Uncommitted edits by other agents today: games 44 files, missions 38, player_profile 15, home 12, shop 7, tour 7, onboarding 2, auth 1, legal 0.

## legal rows (8)
| Row | From -> To | Finding | Decision |
|---|---|---|---|
| MIG-057, MIG-350 | `SourceLegalTabs` -> `AppSegmentedTabs` | Source instance of the Settings frame `23168:226606` (D-229, D-245); spring indicator (`HtmlJourneyTokens.legalIndicator`, `spring`), keys `legal.indicator`/`legal.terms`/`legal.privacy` used by tests | Keep. Master `AppSegmentedTabs` has a different container, pill and motion (OD-03 Before/After + owner approval; "never change motion") |
| MIG-058, 059, 060, 351 | `_Tabs`/`_Tab` -> `AppSegmentedTabs` | HTML prototype `.lg-tabs` for the onboarding legal reader (D-135/D-141: HTML flow wins) | Keep (SANCTIONED, HTML prototype) |
| MIG-153 | `ProfileBackBar` -> `AppBarContent` | `ProfileBackBar` and its Settings source node ids belong to Settings phase-08 (locked: `settings_back_bar.dart`, player_profile widgets) | Blocked until the lock clears |
| MIG-172 | `_Bar` -> `AppBarContent` | HTML legal title bar with close button and centered title | Keep (HTML prototype) |

## Result
No safe, appearance-neutral migration exists in legal. Every row either changes approved Settings/HTML appearance or motion, or depends on a locked file.
The `accountInstanceIdentity` helper (`settings_source_identity.dart`, shared, modified by another agent) still stamps the legacy file key on legal instances; fixing it is part of the R-ID-01 identity work after the Settings lock clears.

## Proposal
Treat legal as "migration deferred (SANCTIONED/locked)" in the register, and take the next feature with appearance-neutral rows first (for example auth Toast, LabeledDivider and Page Header rows once their Before/After is approved), or approve OD-03 Before/After PRs row by row.
