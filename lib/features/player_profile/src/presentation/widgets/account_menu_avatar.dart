import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'account_instance_identity.dart';

enum AccountMenuAvatarUsage {
  identityCard,
  accountSwitcher,
  profile,
  editProfile,
}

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
    final persian = Directionality.of(context) == TextDirection.rtl;
    final (style, sourceExtent, sourceNode) = switch (usage) {
      AccountMenuAvatarUsage.identityCard => (
        SettingsAccountInstanceText.menuAvatar(persian: persian),
        SettingsAccountInstanceMetrics.menuAvatarExtent,
        '23168:224122',
      ),
      AccountMenuAvatarUsage.accountSwitcher => (
        SettingsAccountInstanceText.switchAvatar(persian: persian),
        SettingsAccountInstanceMetrics.switchAvatarExtent,
        '23168:224251',
      ),
      AccountMenuAvatarUsage.profile => (
        SettingsProfileInstanceText.avatar(persian: persian),
        SettingsProfileInstanceMetrics.avatarExtent,
        '23168:224353',
      ),
      AccountMenuAvatarUsage.editProfile => (
        SettingsProfileInstanceText.avatar(persian: persian),
        SettingsProfileInstanceMetrics.avatarExtent,
        '23168:224762',
      ),
    };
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
      componentId:
          usage == AccountMenuAvatarUsage.profile ||
              usage == AccountMenuAvatarUsage.editProfile
          ? 'account.profile-avatar'
          : 'account.menu-avatar',
      sourceNode: sourceNode,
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
