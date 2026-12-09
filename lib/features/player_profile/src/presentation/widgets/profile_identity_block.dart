import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

/// Prepared identity only; callers own account scope, formatting and media.
class ProfileIdentityBlock extends StatelessWidget {
  const ProfileIdentityBlock({
    super.key,
    required this.elementId,
    required this.avatar,
    required this.username,
    this.memberSince,
  });

  final String elementId, username;
  final String? memberSince;
  final Widget avatar;

  @override
  Widget build(BuildContext context) {
    final persian = Directionality.of(context) == TextDirection.rtl;
    final roles = SkinTheme.of(context).valuesFor(Brightness.dark);
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.profile-identity',
      sourceNode: '23168:224352',
      rawName: 'Avatar Block',
      sourcePath:
          'design/figma/2026-12-01_settings-profile-instances/appearance.json',
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          vertical: SettingsProfileInstanceMetrics.identityPaddingBlock,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: SettingsProfileInstanceMetrics.identityGap,
          children: [
            avatar,
            Text(
              username,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              style: SettingsProfileInstanceText.username(persian: persian)
                  .copyWith(color: roles.color('On Surface/Emphasis')),
            ),
            if (memberSince case final label?)
              Text(
                label,
                textAlign: TextAlign.center,
                style: SettingsProfileInstanceText.member(persian: persian)
                    .copyWith(color: roles.color('On Surface/Muted')),
              ),
          ],
        ),
      ),
    );
  }
}
