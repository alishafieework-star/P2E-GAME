# App Sheet

AppSheet is provisional under D-140 and R-004. The existing standard and edge-to-edge layouts, semantics and Inspector identity apply equally to imperative and router-owned sheets.

Under D-205, a router-owned sheet calls `AppSheet.routeTransition(context, animation, child)` in its route transition builder. The route owns the scrim, dismissal and enter/exit durations. The adapter moves only the sheet surface using the existing HTML curve tokens and bypasses movement under Reduced Motion. `AppSheet.show` keeps its existing contract.
