import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Source-independent host plumbing. Route barrier and shared AppSheet motion
/// remain in the app router; each supplied source surface owns its identity.
class AccountSheetHost extends StatelessWidget {
  const AccountSheetHost({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => AnimatedPadding(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : ShopMotion.duration(ShopMetrics.transitionMs),
    padding: EdgeInsetsDirectional.only(
      bottom: MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Align(
      alignment: AlignmentDirectional.bottomCenter,
      child: AppSheet.surfaceTransition(
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight:
                MediaQuery.sizeOf(context).height -
                MediaQuery.viewInsetsOf(context).bottom -
                MediaQuery.paddingOf(context).top,
            maxWidth: SizeClass.of(context) == SizeClass.compact
                ? double.infinity
                : AdaptiveTokens.contentMaxWidth,
          ),
          child: ClipRRect(
            borderRadius: const BorderRadiusDirectional.vertical(
              top: Radius.circular(
                SettingsAccountInstanceMetrics.sheetTopRadius,
              ),
            ),
            child: SingleChildScrollView(child: child),
          ),
        ),
      ),
    ),
  );
}
