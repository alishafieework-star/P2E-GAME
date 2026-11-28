# AppFilterChip contract

- **Status:** provisional (D-032, D-033, D-034, D-044).
- **Figma:** Wireframes file `7BurKbCwclcabEGJ7cLcKz`, node `1:4363` (Filter Chips row), `1:4364` (Chip / This week - selected), `1:4366` (Chip / This month - unselected).
- **Dart:** `packages/design_system/lib/src/components/chips/app_filter_chip.dart`

## API

| Parameter | Type | Values / default | Figma source |
|---|---|---|---|
| `elementId` | `String` | required | identity v1.1 syntax |
| `runtimeLocator` | `UiRuntimeLocator?` | optional context override | route identity |
| `label` | `String` | required | chip text |
| `selected` | `bool` | default `false` | selected / unselected |
| `onSelected` | `ValueChanged<bool>?` | null disables interaction | interactive tap callback |
| `leadingIcon` | `AppIcon?` | optional leading icon | icon slot |
| `count` | `int?` | optional counter badge | e.g. "All (12)" |
| `onDismiss`, `dismissLabel` | `VoidCallback?`, `String?` | optional remove action with a required accessible label | Recent searches |
| `dismissEnabled` | `bool` | default `true` | disables only the remove action |
| `dismissPlacement` | `AppFilterChipDismissPlacement` | `adjacent` (default), `inline` | Games Search chip `19191:22241` |
| `presentation` | `AppFilterChipPresentation` | `standard` (default), `gamesChart`, `gamesRecent` | Games chart group `23115:71638`; Recent Search `23115:70291` |
| `enabled` | `bool` | default `true` | enabled / disabled appearance |
| `size` | `AppFilterChipSize` | `small`, `medium` (default `medium`) | height & padding scale |

Brightness is not a parameter. The chip resolves its colors from `SkinTheme.of(context)` and `Theme.of(context).brightness`.

## Measurements

| Part | Height | Padding (H/V) | Radius | Border | Gap (internal) | Touch target |
|---|---|---|---|---|---|---|
| `medium` (default) | 34 | 14 / 7 | 100 (stadium) | unselected 1.0, selected 0.0 | 6 | min 48 |
| `small` | 28 | 10 / 4 | 100 (stadium) | unselected 1.0, selected 0.0 | 4 | min 48 |
| Games Recent Search with inline remove | 36 at 1.0× | uses the chip text insets | stadium | uses the chip state | shared pill | 48 per action |
| `AppFilterBar` (row) | 48 | start 16, end 16 | 0 | 0 | 8 (between chips) | — |

## Roles

| State | Part | Dark | Light |
|---|---|---|---|
| **Selected** | Background | `On Surface/Emphasis` (`white`) | `On Surface/Emphasis` (`black`) |
| | Border | None (0) | None (0) |
| | Foreground (Text & Icon) | `Alpha/Black` (`#000000`) | `Alpha/White` (`#FFFFFF`) |
| **Unselected** | Background | `Surface Container/Base` (`#171717`) | `Surface Container/Base` (`#FFFFFF` / `#F5F5F5`) |
| | Border | `Outline/Variant` (`#262626`) | `Outline/Variant` (`#E5E5E5`) |
| | Foreground (Text & Icon) | `On Surface/Base` (`#A1A1A1`) | `On Surface/Base` (`#525252`) |
| **Disabled** | Surface | Opacity 0.38 | Opacity 0.38 |
| | Foreground | `On Surface/Disabled` | `On Surface/Disabled` |

## Typography

- **Selected:** `English/Baseline/Label-Small` — Outfit SemiBold (600), size 14, line-height 18, letter-spacing -0.56.
- **Unselected:** `English/Variant/Label-Small` — Outfit Medium (500), size 14, line-height 18, letter-spacing -0.56.
- **Small size:** Font size 12, line-height 16, letter-spacing -0.4.
- **Persian:** Resolved via `BundledTypography.resolve` with automatic Vazirmatn fallback.

## Behavior

- **Touch target:** Wrapped in `ConstrainedBox` with minimum height and width of 48 dp to meet WCAG 2.5.5 accessibility requirements while preserving visual hug geometry.
- **Press motion:** Uses `PressAction` with `ButtonMotion.pressedScale` (0.97) for smooth tactile response without layout reflow.
- **Directional layout:** All insets and alignments use `EdgeInsetsDirectional` and `AlignmentDirectional`. Icons and counts respect RTL mirroring.
- **Text scaling:** Supports content text scaling up to 2.0x (D-044) without clipping.
- Inline remove is sourced from Games copy `fIJ70UuEUkL93YMFsNeket` at `19191:22241`. The two actions share a pill background and have separate press and focus targets. Identity reports `dismissPlacement: inline` for this usage.
- Games chart chips follow the EN Dark collection at [Popular chip](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71639). The visual is 36 px tall at 1× with 18 px radius, 12 px start and 14 px end inset. The label line is 18 px and vertical padding is 9 px. The accessible target remains 48 px.
- Selected Dark uses source Sky/900 (`#024A71`) and Sky/100 (`#DFF2FE`) text. The generated source paint falls back to Action/Accent in other skins. Both selected and unselected use Outfit Medium 14/18, tracking -0.56, and a 2 px inset on each side of the label. Unselected Dark uses Surface Container/High (`#262626`) and On Surface/Base text, with no stroke. Original icon slots are 20 px with a 6 px gap; vertical inset is 8 px when an icon is supplied, retaining a 36 px visual. This supersedes the older supplied screenshots' chart colors, text, icon dimensions and radius. Fresh context: `implementation/source-20261128/chart-filters.context.txt`, selected `23115:71639`, unselected `23115:71640`.
- Light chart colors retain their provisional pairing pending a source twin. Chart icon slots are supported. Per-filter artwork still needs its exact source export. The filter bar can wrap Search recents while preserving separate select and dismiss targets.
- `gamesRecent` follows the read-only Search context captured on 2026-11-28 (`implementation/source-20261128/search.context.txt`, node `23115:70291`). Its valid combination is medium, unselected, with no leading icon, count or dismiss action. It uses Surface Container/High, On Surface/Base, no stroke, radius 18, start/end padding 12/14 plus a 2 px label inset on each side, and vertical padding 9. Outfit Medium 14/18, tracking -0.56 is generated from that source. Visual height is 36 at 1×; the target stays at least 48 and content grows at 2×. Light/disabled/focus states remain provisional; the Search screen selects this variant only for the source-backed Compact Dark layout.

## Inspector spec

```json
{
  "component": "AppFilterChip",
  "componentId": "chip.filter-chip",
  "status": "provisional",
  "figma": {
    "fileKey": "7BurKbCwclcabEGJ7cLcKz",
    "selected": "1:4364",
    "unselected": "1:4366"
  },
  "variants": ["size", "presentation", "selected", "enabled", "hasIcon", "hasCount"],
  "gamesRecent": {
    "fileKey": "fIJ70UuEUkL93YMFsNeket",
    "node": "23115:70291",
    "height": 36,
    "radius": 18,
    "insetStart": 12,
    "insetEnd": 14,
    "labelInset": 2,
    "lineHeight": 18,
    "verticalPadding": 9
  },
  "gamesChart": {
    "fileKey": "fIJ70UuEUkL93YMFsNeket",
    "group": "23115:71638",
    "selected": "23115:71639",
    "unselected": "23115:71640",
    "height": 36,
    "radius": 18,
    "insetStart": 12,
    "insetEnd": 14,
    "labelInset": 2,
    "labelFontSize": 14,
    "labelWeight": 500,
    "labelTracking": -0.56,
    "iconSize": 20,
    "iconGap": 6,
    "iconVerticalPadding": 8,
    "darkSelectedLabel": "Sky/100",
    "darkSelected": "Sky/900",
    "darkUnselected": "Surface Container/High"
  }
}
```
