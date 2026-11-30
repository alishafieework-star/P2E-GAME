import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'account_instance_identity.dart';

enum AccountMenuAvatarUsage { identityCard, accountSwitcher }

/// Display-only server image/initial. Its caller owns media cache/account scope.
class AccountMenuAvatar extends StatelessWidget {
  const AccountMenuAvatar({
    super.key,
    required this.elementId,
    required this.initial,
    required this.usage,
    this.image,
  });

  final String elementId;
  final String initial;
  final AccountMenuAvatarUsage usage;
  final ImageProvider<Object>? image;

  @override
  Widget build(BuildContext context) {
    assert(
      Theme.of(context).brightness == Brightness.dark,
      'New Settings Light awaits its source design (D-231).',
    );
    assert(initial.characters.length <= 1, 'Pass a display-ready initial.');
    final menu = usage == AccountMenuAvatarUsage.identityCard;
    final persian = Directionality.of(context) == TextDirection.rtl;
    final style = (menu
        ? SettingsAccountInstanceText.menuAvatar(persian: persian)
        : SettingsAccountInstanceText.switchAvatar(persian: persian));
    final sourceExtent = menu
        ? SettingsAccountInstanceMetrics.menuAvatarExtent
        : SettingsAccountInstanceMetrics.switchAvatarExtent;
    // D-044: preserve the source minimum, growing for the actual scaled line.
    // Reserve the same space for a loaded image and its initial/error state.
    final extent = math.max(
      sourceExtent,
      MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!,
    );
    final fallback = Center(
      child: Text(
        initial,
        style: style.copyWith(color: SettingsAccountInstanceColors.avatarInk),
      ),
    );
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.menu-avatar',
      sourceNode: menu ? '23168:224122' : '23168:224251',
      rawName: 'Avatar',
      variants: {'usage': usage.name, 'hasImage': (image != null).toString()},
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: extent,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: SettingsAccountInstanceColors.avatarContainer,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: image == null
                  ? fallback
                  : Image(
                      image: image!,
                      fit: BoxFit.cover,
                      gaplessPlayback: false,
                      frameBuilder: (_, child, frame, synchronous) =>
                          frame != null || synchronous ? child : fallback,
                      errorBuilder: (_, _, _) => fallback,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
