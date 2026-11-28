# Change report — component inventory through Games discovery

The Flutter Games pages now consume the existing component families. The
Studio slider is composed from `collection.shelf` and `game.studio-card`.
The page integration adds route identities and component instance locators.
Source asset and visual acceptance remain open for Search and Reel artwork.
The Reel rail and game overlay now share the player surface. Studio sections
are composed from existing section, shelf, row and card identities using
the server section ID. Both changes reuse the registered families.
See [Games Flutter pages](../Games-page/flutter-pages-implementation.md).

Compared with `docs/reference/components/global_component_layer_matrix.md` at revision `7035f33`. Games evidence is in `docs/reports/Games-page/`.

## Already documented, and what the code did with it

The matrix remains a proposal for Shop, Leaderboard, and Missions. It is not edited here.

| Change | Why | Witness |
|---|---|---|
| Layer-1 filter, status, key-value, progress, sticky bar, and segmented tabs exist, at the Design System paths in the baseline rather than only the matrix’s suggested filenames. | They were built after the matrix. | Baseline MX-L1-01–04, 07, 08. |
| Selection tile, banner, timeline, state hero, countdown card, skeleton, and NPS are still only identified. | No matching public widget. | Baseline MX-L1-05, 06, 09, 11–14. |
| Podium, mission card, quest row, coin pack, reward package, order card, chat bubble, dispute card, and referral card were not created at the shared paths the matrix named. | D-101, D-162, and D-163 kept them with their owner, or the shared file was never added. | Those decisions and the missing paths in the baseline. |
| Leaderboard rank presentation exists in `leaderboard_board.dart`. | D-162. | MX-L2-03. |
| Shop and mission layer-3 flows exist under later type names. | The features were built without adopting every matrix type name. | MX-L3 table. |

No matrix row was deleted. Rows that were not built stay “identified”.

## In the code, missing from the matrix

The Design System families `button.base`, text fields, OTP, checkbox, radio, app bar, navigation, sheet, dialog, section header, shelf, page indicator, and page scaffold were already shipping and were absent from the matrix. Shared `game.info-row`, `reward.badge`, `collection.section`, and `PlayerAvatar` were also absent. The games feature already had compact card, expand card, hero, studio card, event card, and Game Details.

Those rows are now in `00-pre-games-baseline.md`. They are not Games inventions.

## Corrections found while classifying Games

| Item | Correction |
|---|---|
| Matrix layer 2 assumed one shared folder for every repeated product widget. | Later decisions override that. Games cards stay in `games` even though Home uses them (D-101). |
| A studio card and a studio page hero are not two entities. | One studio id. Two families, because the anatomy is different: GS-20 and GS-21. |
| Play and Get are not two buttons. | One `button.base` slot. |
| The cited Reels node is not a page. | GS-15 is a tile. GS-31 stays unresolved. |
| The cited modal node is not a modal. | Q-01. |

## What Games adds

| Kind | Keys |
|---|---|
| Extend an existing family | GS-01 app bar category, GS-06 header badge, GS-20 studio-card presentations |
| Proposed families | GS-14–GS-19, GS-21–GS-26, and GS-33–GS-36. `field.search` is GS-17. |
| Reuse without an API change | GS-02–GS-05, GS-07–GS-13, GS-27–GS-29, GS-32 |
| Page compositions deferred to integration | GS-30, GS-31 |

Each proposed family links to a comparison row in `docs/reports/Games-page/02-comparison-ledger.md` and an inventory row in `A-component-inventory.md`.

## What this pass did not do

- No widget, route, token, or register entry was edited.
- No new `componentId` was written into Dart.
- The October matrix file was not rewritten.
- G01 was not merged into the cited Games page.
