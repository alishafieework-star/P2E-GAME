# Search field

`AppSearchField` is a layer-one control with component and structure ID
`field.search`. The detached source is `19265:24546` (empty) and
`19265:24551` (filled) in `fIJ70UuEUkL93YMFsNeket`.

The caller supplies a `TextEditingController`, localized hint and clear label,
and optionally a focus node, Search artwork, and change and submit callbacks.
The keyboard Search action submits the current text. A nonempty query shows
the clear action. Clear updates the controller, calls the change callback once
with the resulting empty text, and focuses the field. Disabled input disables
the clear action. The runtime identity records filled and enabled state, and
the clear control uses the derived `clear` slot.

The live Dark reference provides the 48 px minimum height, 2 px border,
16/20 typography, and the leading icon inset and envelope. Clear uses its own
`19265:24556` visual slot at 32×32 with a 48 dp minimum hit area. Original Search artwork, the focused state,
Light parity and the rendered comparison are open under R-117/R-118.
Collections Gallery and an isolated widget test cover the control.
