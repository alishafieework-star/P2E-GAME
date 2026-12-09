import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'auth_transition.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';

/// D-205/D-212: Account uses the HTML choreography with its own push/pop pace.
class AccountContentPage extends AuthTransitionPage {
  const AccountContentPage({required super.child, super.key});

  @override
  Route<void> createRoute(BuildContext context) => _AccountContentRoute(this);
}

class _AccountContentRoute extends AuthTransitionRoute {
  _AccountContentRoute(super.page);

  @override
  Duration get transitionDuration => super.transitionDuration == Duration.zero
      ? Duration.zero
      : AccountMenuTokens.pagePush;

  @override
  Duration get reverseTransitionDuration => transitionDuration == Duration.zero
      ? Duration.zero
      : AccountMenuTokens.pagePop;

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      nextRoute is _AccountContentRoute;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final surface = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness)
        .color('Surface/Base');
    // Fade and slide the content over a stationary surface. Navigator can
    // paint earlier routes underneath this one until the transition settles.
    return ColoredBox(
      color: surface,
      child: super.buildTransitions(
        context,
        animation,
        secondaryAnimation,
        child,
      ),
    );
  }
}

class AccountMenuTransitionPage extends Page<void> {
  const AccountMenuTransitionPage({required this.child, super.key});

  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) =>
      _AccountMenuRoute(this, MediaQuery.disableAnimationsOf(context));
}

class _AccountMenuRoute extends PageRoute<void> {
  _AccountMenuRoute(this.page, this.reduced) : super(settings: page);

  final AccountMenuTransitionPage page;
  final bool reduced;

  @override
  bool get opaque => false;
  @override
  bool get maintainState => true;
  @override
  bool get barrierDismissible => false;
  @override
  Color? get barrierColor => null;
  @override
  String? get barrierLabel => null;
  @override
  Duration get transitionDuration =>
      reduced ? Duration.zero : AccountMenuTokens.enter;
  @override
  Duration get reverseTransitionDuration =>
      reduced ? Duration.zero : AccountMenuTokens.exit;

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      nextRoute is _AccountContentRoute;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) =>
      Semantics(scopesRoute: true, explicitChildNodes: true, child: page.child);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (reduced || MediaQuery.disableAnimationsOf(context)) return child;
    return AnimatedBuilder(
      animation: Listenable.merge([animation, secondaryAnimation]),
      child: child,
      builder: (context, child) {
        const exit = FlippedCurve(AccountMenuTokens.exitCurve);
        final curve = animation.status == AnimationStatus.reverse
            ? exit
            : AccountMenuTokens.enterCurve;
        final returning = secondaryAnimation.status == AnimationStatus.reverse;
        final total =
            (returning ? AccountMenuTokens.pagePop : AccountMenuTokens.pagePush)
                .inMilliseconds;
        final elapsed =
            total *
            (returning
                ? 1 - secondaryAnimation.value
                : secondaryAnimation.value);
        final double opacity;
        if (returning) {
          opacity = Curves.ease.transform(
            ((elapsed - AccountMenuTokens.coverageReturnDelay.inMilliseconds) /
                    AccountMenuTokens.coverageReturn.inMilliseconds)
                .clamp(0.0, 1.0),
          );
        } else {
          opacity =
              1 -
              AccountMenuTokens.exitCurve.transform(
                (elapsed / AccountMenuTokens.coverageExit.inMilliseconds).clamp(
                  0.0,
                  1.0,
                ),
              );
        }
        return IgnorePointer(
          ignoring: opacity < 1 || !animation.isCompleted,
          child: Opacity(
            opacity: opacity,
            child: FractionalTranslation(
              translation: Offset(0, 1 - curve.transform(animation.value)),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
