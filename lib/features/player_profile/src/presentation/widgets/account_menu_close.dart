import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';

/// Source40px paint with the shared layout-neutral48px native hit envelope.
/// The top-bar host supplies ButtonHitRegion and the source12px free space.
class AccountMenuClose extends StatelessWidget {
  const AccountMenuClose({
    super.key,
    required this.elementId,
    required this.label,
    required this.onPressed,
  });
  final String elementId;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.menu-close',
      sourceNode: '23168:224116',
      rawName: 'Close Button',
      variants: {'enabled': (onPressed != null).toString()},
      child: ButtonHitTarget(
        child: Semantics(
          label: label,
          child: PressAction(
            onPressed: onPressed,
            style: const ButtonStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.zero),
              minimumSize: WidgetStatePropertyAll(Size.zero),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: WidgetStatePropertyAll(CircleBorder()),
            ),
            child: SizedBox.square(
              dimension: SettingsAccountInstanceMetrics.closeExtent,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: roles.surfaceContainerBase,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: AccountSourceArtwork(SettingsAccountArtwork.close),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
