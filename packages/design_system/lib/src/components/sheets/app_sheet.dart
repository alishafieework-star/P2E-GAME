import 'package:flutter/material.dart';

import '../../identity/element_identity.dart';
import '../../theme/skin_theme.dart';
import '../../tokens/generated/html_journey_tokens.g.dart';
import '../../tokens/generated/shop_components_tokens.g.dart';

enum AppSheetLayout { standard, edgeToEdge }

enum AppSheetScrim { standard, strong }

/// Provisional sheet. Figma has no sheet component (D-140, R-004).
class AppSheet extends StatelessWidget {
  const AppSheet({
    super.key,
    required this.elementId,
    required this.runtimeLocator,
    required this.child,
    this.layout = AppSheetLayout.standard,
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final Widget child;
  final AppSheetLayout layout;

  /// Supplies the HTML slide to a sheet whose route is owned by the app router.
  /// The route retains responsibility for its barrier and dismissal.
  static Widget routeTransition(
    BuildContext context,
    Animation<double> animation,
    Widget child,
  ) => MediaQuery.disableAnimationsOf(context)
      ? child
      : _SheetMotion(animation: animation, applyRouteCurve: true, child: child);

  /// Reuse the approved route motion with a source-specific feature surface.
  /// The caller owns paint/layout/identity; the route owns scrim and dismissal.
  static Widget surfaceTransition(Widget child) => _SheetSlide(child: child);

  static Future<T?> show<T>({
    required BuildContext context,
    required String elementId,
    required Widget child,
    bool barrierDismissible = true,
    AppSheetLayout layout = AppSheetLayout.standard,
    AppSheetScrim scrim = AppSheetScrim.standard,
  }) {
    final locator = UiIdentityScope.resolve(context);
    // D-174: measured strong overlay; the standard prototype remains unchanged.
    final barrier = scrim == AppSheetScrim.strong
        ? SkinTheme.of(context)
              .valuesFor(Theme.of(context).brightness)
              .color('Alpha/Black')
              .withValues(alpha: ShopMetrics.modalScrimAlpha)
        : HtmlJourneyTokens.launchBackground.withValues(alpha: 0.55);
    return Navigator.of(context).push<T>(
      PageRouteBuilder<T>(
        opaque: false,
        barrierDismissible: barrierDismissible,
        barrierColor: barrier,
        barrierLabel: MaterialLocalizations.of(context)
            .modalBarrierDismissLabel,
        transitionDuration: HtmlJourneyTokens.sheetEnter,
        reverseTransitionDuration: HtmlJourneyTokens.sheetExit,
        // The sheet is its own route, so its content needs its own scope.
        pageBuilder: (context, _, _) => UiIdentityScope(
          routeName: elementId,
          child: AppSheet(
            elementId: elementId,
            runtimeLocator: locator,
            layout: layout,
            child: child,
          ),
        ),
        transitionsBuilder: (context, animation, _, sheet) {
          if (MediaQuery.disableAnimationsOf(context)) return sheet;
          final curved = CurvedAnimation(
            parent: animation,
            curve: HtmlJourneyTokens.ease,
            reverseCurve: HtmlJourneyTokens.easeIn,
          );
          return _SheetMotion(animation: curved, child: sheet);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final edgeToEdge = layout == AppSheetLayout.edgeToEdge;
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: runtimeLocator,
      componentId: 'sheet.app',
      structureRef: 'sheet.app',
      fileKey: '',
      variantId: null,
      componentSetId: null,
      rawSetName: 'App Sheet',
      rawVariantName: 'provisional',
      variants: const {'status': 'provisional'},
      declared: const {'source': 'html-prototype'},
      resolved: const {},
      status: 'provisional',
      child: AnimatedPadding(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : ShopMotion.duration(ShopMetrics.transitionMs),
        padding: EdgeInsetsDirectional.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: _SheetSlide(
            child: Material(
              color: roles.surfaceContainerBase,
              borderRadius: const BorderRadiusDirectional.vertical(
                top: Radius.circular(HtmlJourneyTokens.sheetTopRadius),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: edgeToEdge
                      ? MediaQuery.sizeOf(context).height -
                            MediaQuery.viewInsetsOf(context).bottom -
                            MediaQuery.paddingOf(context).top
                      : (MediaQuery.sizeOf(context).height -
                                MediaQuery.viewInsetsOf(context).bottom) *
                            HtmlJourneyTokens.shMaxFraction,
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!edgeToEdge) ...[
                        const SizedBox(height: HtmlJourneyTokens.shPadTop),
                        Center(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: roles.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: const SizedBox(
                              width: HtmlJourneyTokens.shGrabW,
                              height: HtmlJourneyTokens.shGrabH,
                            ),
                          ),
                        ),
                        const SizedBox(height: HtmlJourneyTokens.shGap),
                      ],
                      Flexible(
                        child: SingleChildScrollView(
                          padding: edgeToEdge
                              ? EdgeInsets.zero
                              : const EdgeInsetsDirectional.only(
                                  start: HtmlJourneyTokens.shPadH,
                                  end: HtmlJourneyTokens.shPadH,
                                  bottom: HtmlJourneyTokens.shPadBottom,
                                ),
                          child: child,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetMotion extends InheritedWidget {
  const _SheetMotion({
    required this.animation,
    this.applyRouteCurve = false,
    required super.child,
  });
  final Animation<double> animation;
  final bool applyRouteCurve;
  @override
  bool updateShouldNotify(_SheetMotion oldWidget) =>
      oldWidget.animation != animation ||
      oldWidget.applyRouteCurve != applyRouteCurve;
}

class _SheetSlide extends StatelessWidget {
  const _SheetSlide({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final motion = context.dependOnInheritedWidgetOfExactType<_SheetMotion>();
    if (motion == null) return child;
    if (motion.applyRouteCurve) {
      return AnimatedBuilder(
        animation: motion.animation,
        child: child,
        builder: (context, child) {
          const exit = FlippedCurve(HtmlJourneyTokens.easeIn);
          final curve = motion.animation.status == AnimationStatus.reverse
              ? exit
              : HtmlJourneyTokens.ease;
          return FractionalTranslation(
            translation: Offset(0, 1 - curve.transform(motion.animation.value)),
            child: child,
          );
        },
      );
    }
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(motion.animation),
      child: child,
    );
  }
}
