# App Sheet

AppSheet is provisional under D-140 and R-004. The existing standard and edge-to-edge layouts, semantics and Inspector identity apply equally to imperative and router-owned sheets.

Under D-205, a router-owned sheet calls `AppSheet.routeTransition(context, animation, child)` in its route transition builder. The route owns the scrim, dismissal and enter/exit durations. The adapter moves only the sheet surface using the existing HTML curve tokens and bypasses movement under Reduced Motion. `AppSheet.show` keeps its existing contract.

Phase02 / D-230: `AppSheet.surfaceTransition(child)` lets a separately source-contracted feature surface consume the same route-transition scope. It exposes the existing private slide wrapper; it introduces no new duration, curve, surface style, semantics, identity or Gallery family. The consuming surface owns its source identity and the route owns the barrier. The standard AppSheet continues to use that exact same wrapper. With no route scope, or Reduced Motion, the child remains stationary. This is interaction infrastructure rather than an alternative rendered DS component; focused motion tests cover custom source surface and existing DS behavior.
