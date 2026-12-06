import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'settings_source_identity.dart';

enum ProfilePageHeadingKind {
  legal,
  linked,
  edit,
  games,
  achievements,
  invite,
  settings,
  security,
  language,
  devices,
  appearance,
  sound,
  twoStep,
  privacy,
  addresses,
  addressManual,
  addressDetails,
  delivery,
  shopVerifyFirst,
  passwordEmail,
  passwordPhone,
  passwordNew,
  deleteReason,
  dataStorage,
  responsiblePlay,
  deleteConfirm,
  deleteCode,
  identityDocument,
  identityName,
  identityDetails,
}

class ProfilePageHeading extends StatelessWidget {
  const ProfilePageHeading({
    super.key,
    required this.elementId,
    required this.kind,
    required this.title,
    this.subtitle,
  });

  final String elementId, title;
  final String? subtitle;
  final ProfilePageHeadingKind kind;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.profile-page-heading',
      sourceNode: switch (kind) {
        ProfilePageHeadingKind.legal => '23168:176380',
        ProfilePageHeadingKind.deleteReason => '23168:229199',
        ProfilePageHeadingKind.dataStorage => '23168:228016',
        ProfilePageHeadingKind.responsiblePlay => '23168:176380',
        ProfilePageHeadingKind.deleteConfirm => '23168:229231',
        ProfilePageHeadingKind.deleteCode => '23168:229252',
        ProfilePageHeadingKind.identityDocument => '23168:227061',
        ProfilePageHeadingKind.identityName => '23168:227250',
        ProfilePageHeadingKind.identityDetails => '23168:227267',
        ProfilePageHeadingKind.delivery => '23168:218196',
        ProfilePageHeadingKind.shopVerifyFirst => '23168:218173',
        ProfilePageHeadingKind.linked => '23168:176380',
        ProfilePageHeadingKind.edit => '23168:224760',
        ProfilePageHeadingKind.games => '23168:224962',
        ProfilePageHeadingKind.achievements => '23168:224892',
        ProfilePageHeadingKind.invite => '23168:176380',
        ProfilePageHeadingKind.settings => '23168:227744',
        ProfilePageHeadingKind.security => '23168:226189',
        ProfilePageHeadingKind.language => '23168:229458',
        ProfilePageHeadingKind.devices => '23168:228265',
        ProfilePageHeadingKind.appearance => '23168:229430',
        ProfilePageHeadingKind.sound => '23168:176380',
        ProfilePageHeadingKind.twoStep => '23168:228393',
        ProfilePageHeadingKind.privacy => '23168:176380',
        ProfilePageHeadingKind.addresses ||
        ProfilePageHeadingKind.addressManual ||
        ProfilePageHeadingKind.addressDetails => '23168:176380',
        ProfilePageHeadingKind.passwordEmail => '23168:229690',
        ProfilePageHeadingKind.passwordPhone => '23168:229716',
        ProfilePageHeadingKind.passwordNew => '23168:229742',
      },
      rawName: 'Page Header',
      variants: {'kind': kind.name},
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: SettingsProfileInstanceMetrics.pageHeadingPaddingInline,
          vertical: SettingsProfileInstanceMetrics.pageHeadingPaddingBlock,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: SettingsProfileInstanceText.pageTitle(persian: persian)
                  .copyWith(color: roles.onSurfaceEmphasis),
            ),
            if (subtitle case final text?)
              Text(
                text,
                style: SettingsProfileInstanceText.pageSubtitle(
                  persian: persian,
                ).copyWith(color: roles.onSurfaceBase),
              ),
          ],
        ),
      ),
    );
  }
}
