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
    return _ShopTransitionRoute(this, reduced: reduced);
  }
}

class _ShopTransitionRoute extends PageRoute<void> {
  _ShopTransitionRoute(ShopTransitionPage page, {required this.reduced})
    : super(settings: page);

  final bool reduced;

  ShopTransitionPage get page => settings as ShopTransitionPage;

  @override
  bool get maintainState => true;

  @override
  bool get opaque => true;

  @override
  bool get barrierDismissible => false;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration =>
      reduced ? Duration.zero : ShopTransitionPage.duration;

  @override
  Duration get reverseTransitionDuration => transitionDuration;

  /// A sheet route is translucent. It must not run the Cupertino parallax
  /// that slides this page sideways.
  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) {
    return nextRoute is PageRoute<dynamic> &&
        nextRoute.opaque &&
        !nextRoute.fullscreenDialog;
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: page.child,
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (reduced || MediaQuery.disableAnimationsOf(context)) return child;
    return sharedAuthPageTransitions.buildTransitions(
      this,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}
