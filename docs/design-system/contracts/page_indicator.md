# AppPageIndicator contract

- **Status:** provisional. Detached Pagination (D-013, R-100).
- **Figma:** Dark `18457:13149`; Light `18457:14936`. Evidence `evidence/collections.json`.
- **Dart:** `packages/design_system/lib/src/components/collections/app_page_indicator.dart`

## API
| Parameter | Type | Values / default |
|---|---|---|
| elementId | `String` | required |
| count | `int` | at least 1 |
| index | `int` | 0 .. count-1 |
| semanticLabel | `String?` | caller-localized position |
| style | `AppPageIndicatorStyle` | `legacy` (default), `pager` (Master Pager Dots `20490:43`), `tourStep` / `tourStepCompact` (Master Tour Step Dot `20027:285`) |
| animate | `bool` | `false`; tour/pager styles only (D-403) |

The indicator does not change pages. `AppShelf` owns paging.

## Measurements
Active dot 7.5, inactive dot 5, gap 5. Each dot sits in a 7.5 square so the row height is stable.

Tour Step Dot (D-403): slots Regular 20 active / 16, Compact 12 active / 4, height 4, gap 6. Each bar is a 4px round-cap stroke whose caps reach 2 past the slot on each side (Master SVG: a 20 slot draws 24). Done and Active use Action/Accent, Next uses Surface Container/High.

## Roles
| Part | Dark | Light |
|---|---|---|
| active | On Surface/Emphasis | On Surface/Variant |
| inactive | On Surface/Muted | On Surface/Muted |

## Behavior
Dots ignore pointers. With a label, one semantic node reports the position. No text scale effect.

With `animate`, a step change eases bar width and colour over `CollectionMotion.tourStepDuration` (450ms, HTML tour-n ease from `design/engineering/home.json`, D-135/D-403). Reduced motion jumps.

## Inspector spec
```json
{"component": "AppPageIndicator", "componentId": "collection.page-indicator", "status": "provisional", "figma": {"dark": "18457:13149", "light": "18457:14936"}}
```
