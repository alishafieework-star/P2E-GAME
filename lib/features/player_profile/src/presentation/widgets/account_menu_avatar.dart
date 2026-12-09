import 'package:flutter/material.dart';

import '../../../../../shared/widgets/account_avatar.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

enum AccountMenuAvatarUsage {
  identityCard,
  accountSwitcher,
  profile,
  editProfile,
  identityResult,
}

/// Source identity wrapper around the app's shared account-avatar renderer.
class AccountMenuAvatar extends StatelessWidget {
  const AccountMenuAvatar({
    super.key,
    required this.elementId,
    required this.initial,
    required this.usage,
    this.image,
  });
  final String elementId, initial;
  final AccountMenuAvatarUsage usage;
  final ImageProvider<Object>? image;

  @override
  Widget build(BuildContext context) => accountInstanceIdentity(
    context,
    elementId: elementId,
    componentId:
        usage == AccountMenuAvatarUsage.identityCard ||
            usage == AccountMenuAvatarUsage.accountSwitcher
        ? 'account.menu-avatar'
        : 'account.profile-avatar',
    sourceNode: switch (usage) {
      AccountMenuAvatarUsage.identityCard => '23168:224122',
      AccountMenuAvatarUsage.accountSwitcher => '23168:224251',
      AccountMenuAvatarUsage.profile => '23168:224353',
      AccountMenuAvatarUsage.editProfile => '23168:224762',
      AccountMenuAvatarUsage.identityResult => '23168:227483',
    },
    rawName: 'Avatar',
    variants: {'usage': usage.name, 'hasImage': (image != null).toString()},
    child: AccountAvatar(
      initial: initial,
      usage: AccountAvatarUsage.values.byName(usage.name),
      image: image,
    ),
  );
}
