import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Source handle strip; content owns its source padding instead of AppSheet.
class ShopSheet extends StatelessWidget {
  const ShopSheet({super.key, required this.child});
  final Widget child;

  static Future<T?> show<T>(
    BuildContext context, {
    required String elementId,
    required Widget child,
  }) => AppSheet.show<T>(
    context: context,
    elementId: elementId,
    layout: AppSheetLayout.edgeToEdge,
    scrim: AppSheetScrim.strong,
    child: ShopSheet(child: child),
  );

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        height: ShopMetrics.handleHeight,
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: ShopRoles.surfaceHighest.resolve(context),
              borderRadius: BorderRadiusDirectional.all(
                Radius.circular(ShopMetrics.handleStroke),
              ),
            ),
            child: SizedBox(
              width: ShopMetrics.handleWidth,
              height: ShopMetrics.handleStroke,
            ),
          ),
        ),
      ),
      child,
    ],
  );
}
