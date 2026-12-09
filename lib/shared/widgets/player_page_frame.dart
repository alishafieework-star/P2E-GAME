import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Pure player frame. Authenticated data and routing are supplied by its owner.
class PlayerPageFrame extends StatelessWidget {
  const PlayerPageFrame({
    super.key,
    required this.elementId,
    required this.child,
    this.configuration,
    this.root = false,
    this.terminal = false,
  });
  final String elementId;
  final Widget child;
  final AppBarConfiguration? configuration;
  final bool root, terminal;
  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final roles = SkinTheme.of(context).valuesFor(brightness);
    final bar = configuration;
    return Material(
      type: PageMotionScope.maybeOf(context) == null
          ? MaterialType.canvas
          : MaterialType.transparency,
      color: roles.color(terminal ? 'Surface Container/Base' : 'Surface/Base'),
      child: SafeArea(
        bottom: !root,
        child: Column(
          children: [
            // D-175: the Back variant is unavailable until Figma supplies Light.
            if (bar != null &&
                (bar is! BackAppBar ||
                    AppBarSpec.lookup(AppBarCategory.back, brightness) != null))
              AppBarContent(
                elementId: '$elementId.app-bar',
                configuration: bar,
              ),
            Expanded(
              child: DefaultTextStyle(
                style: ShopText.body.copyWith(
                  color: roles.color('On Surface/Emphasis'),
                ),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
