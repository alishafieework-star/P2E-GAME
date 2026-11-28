# E — Page-to-component matrix

| Surface | Node | Families | Navigator |
|---|---|---|---|
| Games tab | `19191:20299` | GS-01–GS-16, GS-20, GS-27, GS-29 | Shown |
| Bookmarks | `19391:24234` | GS-02, GS-12, GS-13, GS-16, GS-26 | Hidden |
| Search discover | `19191:21923` | GS-02, GS-06, GS-07, GS-13, GS-14, GS-17, GS-18, GS-19 | Hidden |
| Search results | `19213:23647` | GS-02, GS-03, GS-06, GS-16 `searchResult`, GS-17, GS-33 | Hidden |
| Top charts | `19347:23610` | GS-02, GS-13, GS-16, GS-26 | Hidden |
| Studio | `19191:24728` | GS-02, GS-07, GS-10, GS-12, GS-16, GS-20–GS-25, GS-28 | Hidden |
| Game Details | existing route | Not re-specified here. Destination of game actions. | Existing nested behavior |
| Why Ad? | `19474:27530` | GS-30 composes AppSheet with GS-36 | Host overlay |
| Reels player | `19347:23848` | GS-31 composes GS-34 and GS-35. Tile is GS-15. | Full-screen surface |

## Module presence on the Games tab

The sample order below is the cited frame. Runtime order and inclusion come from the backend (D-184). A missing module is omitted. It is not replaced with a local sample.

| Module in the sample | Families | View All |
|---|---|---|
| Hero | GS-04, GS-05 | None |
| Play instantly | GS-06, GS-07, GS-10 | Control visible. Destination not cited and not found. |
| Discover games | GS-06, GS-03, GS-07, GS-14 | “Why this ad?” visible. Destination not designed. |
| Recommended | GS-06, GS-07, GS-10 | View More. Destination open. |
| Install games | GS-06, GS-07, GS-09, GS-11 | Same unresolved View All. |
| Competitive | GS-06, GS-07, GS-10 | View More. Destination open. |
| Game reels | GS-06, GS-07, GS-15 | Button stays disabled. No route. |
| Featured studios | GS-06, GS-03, GS-07, GS-20 `sponsored` | “Why this ad?” same gap. |
| Search results | `19213:23647` | GS-02, GS-03, GS-06, GS-16 `searchResult`, GS-17, GS-33 | Hidden |
| Top charts | GS-06, GS-13, GS-16 | Opens Top charts. |
| Studios | GS-06, GS-07, GS-20 | Control visible. Destination not cited. The studio page itself opens from a studio card, which is a different control. |

## States that are drawn

| State | Where | Family |
|---|---|---|
| Follow | `19469:26442` | GS-21 |
| Following, notifications active | `19469:26532` | GS-21 |
| Perk locked | `19397:24399` | GS-23 |
| Perk active | `19400:24478` | GS-23 |
| Chart rows 6–9 hidden on the tab, shown on the destination | `19346:23847`, `19347:23705` | GS-16 |
| Several studio header actions hidden | studio page | GS-06 with no action |
| Keyboards hidden | every cited page footer | OS chrome, not built |

## States that are not on the cited high-fidelity frames

Loading, error, empty bookmarks, and search empty have older references (G02, G03, G14, G18). Populated search results have a current reference. They are gaps for appearance, not extra families. See output G.

Light twins of these frames were not in the walked nodes. RTL frames were not in the walked nodes. Both remain product requirements from the architecture, not new visual designs.
