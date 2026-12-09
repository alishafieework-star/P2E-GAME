import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'widgets/settings_group.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _Metrics = SettingsProfileInstanceMetrics;

class AccountLanguageBody extends StatelessWidget {
  const AccountLanguageBody({super.key, this.onSelect});

  final ValueChanged<String>? onSelect;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        _Metrics.invitePageInline,
        0,
        _Metrics.invitePageInline,
        _Metrics.invitePageBottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _Metrics.bioGap,
        children: [
          SettingsGroup(
            elementId: 'account.language.group',
            sourceNode: '23168:229462',
            title: s.accountSettingsAppLanguage,
            rows: [
              for (final (code, node, label, detail) in [
                (
                  'en',
                  '23168:229463',
                  s.accountDetailEnglish,
                  s.accountSettingsLanguageDefault,
                ),
                (
                  'fa',
                  '23168:229465',
                  s.accountDetailPersianNative,
                  s.accountDetailPersian,
                ),
                (
                  'ar',
                  '23168:229467',
                  s.accountDetailArabicNative,
                  s.accountDetailArabic,
                ),
              ])
                SettingsRow(
                  elementId: 'account.language.$code',
                  sourceNode: node,
                  label: label,
                  icon: const AccountSourceArtwork(
                    SettingsAccountArtwork.settingsLanguage,
                  ),
                  labelUsesPersian: code != 'en',
                  detail: detail,
                  selected: locale == code,
                  showChevron: false,
                  onPressed: code == 'ar' || onSelect == null
                      ? null
                      : () => onSelect!(code),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: _Metrics.inviteLabelInset,
            ),
            child: Text(
              s.accountSettingsLanguageNote,
              style: SettingsProfileInstanceText.inviteNote(
                persian: locale == 'fa',
              ).copyWith(color: roles.color('On Surface/Muted')),
            ),
          ),
        ],
      ),
    );
  }
}
