import 'package:flutter/material.dart';

import '../../identity/element_identity.dart';
import '../../theme/skin_theme.dart';
import '../../tokens/generated/mission_motion.g.dart';

/// Provisional dialog container (D-195, E-135, R-114).
///
/// The HTML `.w-dlg` entrance is the geometry and motion source. The owner
/// chose this container for claim failure instead of the full-screen frame.
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.elementId,
    required this.runtimeLocator,
    required this.title,
    required this.body,
    required this.actions,
    this.cardKey,
  });

  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final String title;
  final String body;
  final List<Widget> actions;
  final Key? cardKey;

  static Future<T?> show<T>({
    required BuildContext context,
    required String elementId,
    required String title,
    required String body,
    required List<Widget> actions,
    bool barrierDismissible = true,
  }) {
    final locator = UiIdentityScope.resolve(context);
    final scrim = SkinTheme.of(context)
        .valuesFor(Theme.of(context).brightness)
        .color('Alpha/Black')
        .withValues(alpha: 0.55);
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Navigator.of(context, rootNavigator: true).push<T>(
      PageRouteBuilder<T>(
        opaque: false,
        barrierDismissible: barrierDismissible,
        barrierColor: scrim,
        barrierLabel: MaterialLocalizations.of(context)
            .modalBarrierDismissLabel,
        transitionDuration: reduced ? Duration.zero : MissionMotion.dialogEnter,
        reverseTransitionDuration: reduced
            ? Duration.zero
            : MissionMotion.dialogExit,
        pageBuilder: (_, _, _) => UiIdentityScope(
          routeName: elementId,
          child: AppDialog(
            elementId: elementId,
            runtimeLocator: locator,
            title: title,
            body: body,
            actions: actions,
          ),
        ),
        transitionsBuilder: (context, animation, _, child) {
          if (MediaQuery.disableAnimationsOf(context)) return child;
          final curved = CurvedAnimation(
            parent: animation,
            curve: MissionMotion.dialogCurve,
            reverseCurve: Curves.easeIn,
          );
          return FadeTransition(
            opacity: animation,
            child: AnimatedBuilder(
              animation: curved,
              builder: (context, child) {
                final t = curved.value;
                return Transform.translate(
                  // PHYSICAL: the HTML dialog rises on the vertical axis.
                  offset: Offset(0, MissionMotion.dialogRise * (1 - t)),
                  child: Transform.scale(
                    scale:
                        MissionMotion.dialogScaleFrom +
                        (1 - MissionMotion.dialogScaleFrom) * t,
                    child: child,
                  ),
                );
              },
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: runtimeLocator,
      componentId: 'dialog.app',
      structureRef: 'dialog.app',
      fileKey: '',
      variantId: null,
      componentSetId: null,
      rawSetName: 'App Dialog',
      rawVariantName: 'provisional',
      variants: const {'status': 'provisional'},
      declared: const {'source': 'html-w-dlg'},
      resolved: const {},
      status: 'provisional',
      child: Semantics(
        namesRoute: true,
        explicitChildNodes: true,
        container: true,
        label: title,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: MissionMotion.dialogMaxWidth,
            ),
            child: Listener(
              key: cardKey,
              behavior: HitTestBehavior.opaque,
              child: Material(
                color: roles.surfaceContainerBase,
                borderRadius: BorderRadius.circular(MissionMotion.dialogRadius),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    MissionMotion.dialogPaddingHorizontal,
                    MissionMotion.dialogPaddingTop,
                    MissionMotion.dialogPaddingHorizontal,
                    MissionMotion.dialogPaddingBottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(title, textAlign: TextAlign.center),
                      SizedBox(height: MissionMotion.dialogGap),
                      Text(body, textAlign: TextAlign.center),
                      SizedBox(height: MissionMotion.dialogGap),
                      ...actions,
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
