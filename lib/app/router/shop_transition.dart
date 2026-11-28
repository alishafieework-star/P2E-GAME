import 'package:flutter/material.dart';

import 'auth_transition.dart';

/// D-183: Shop drill-down pages use the shared 500ms slide in both directions.
/// Auth's HTML body fade must not hide a whole catalog page during navigation.
class ShopTransitionPage extends Page<void> {
  const ShopTransitionPage({required this.child, super.key});

  final Widget child;
  static const duration = Duration(milliseconds: 500);

  @override
  Route<void> createRoute(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    late final PageRouteBuilder<void> route;
    route = PageRouteBuilder<void>(
      settings: this,
      transitionDuration: reduced ? Duration.zero : duration,
      reverseTransitionDuration: reduced ? Duration.zero : duration,
      pageBuilder: (_, _, _) =>
          Semantics(scopesRoute: true, explicitChildNodes: true, child: child),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (MediaQuery.disableAnimationsOf(context)) return child;
        return sharedAuthPageTransitions.buildTransitions(
          route,
          context,
          animation,
          secondaryAnimation,
          child,
        );
      },
    );
    return route;
  }
}
