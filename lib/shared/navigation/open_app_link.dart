import 'package:go_router/go_router.dart';

import 'app_locations.dart';

/// Opens an in-app [path] that a notification points at.
///
/// A tab root switches tabs: any pushed page (the inbox) is popped first so
/// the future behind its `pushOnce` guard completes and the bell works again,
/// then `go` replaces the stack. Pushing a tab root over a pushed page would
/// duplicate the shell's page keys. Any other path is pushed. A value that is
/// not an in-app path is ignored.
void openAppLink(GoRouter router, String path) {
  if (!AppLocations.isInApp(path)) return;
  if (!AppLocations.tabRoots.contains(path)) {
    // The same page twice on top of itself would reuse its page key.
    final matches = router.routerDelegate.currentConfiguration;
    if (matches.isEmpty || matches.last.matchedLocation != path) {
      router.push(path);
    }
    return;
  }
  if (router.canPop()) router.pop();
  router.go(path);
}
