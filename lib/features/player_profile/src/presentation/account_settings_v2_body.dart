import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/dates.dart';
import '../../../../shared/formatting/digits.dart';
import '../../../../shared/formatting/numbers.dart';
import '../domain/account_menu_data.dart';
import '../domain/account_settings_sections.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import '../../../../shared/widgets/bottom_cta.dart';
import 'widgets/settings_group.dart';
import '../../../../shared/widgets/settings_text_tone.dart';

import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _Metrics = SettingsProfileInstanceMetrics;
typedef _Row = AccountSettingsRow;

final _identityUppercase = RegExp('[A-Z]');
String _identitySegment(Enum value) => value.name.replaceAllMapped(
  _identityUppercase,
  (match) => '-${match[0]!.toLowerCase()}',
);

class AccountSettingsV2Body extends StatelessWidget {
  const AccountSettingsV2Body({
    super.key,
    required this.modules,
    required this.data,
    required this.security,
    required this.actions,
    this.toursEnabled,
    this.onToursChanged,
    this.onRetryTours,
    this.onSignInAlerts,
    this.onDelete,
    this.onLogOut,
  });

  final List<AccountSettingsModule> modules;
  final AccountMenuData data;
  final bool security;
  final Map<AccountSettingsRow, VoidCallback> actions;
  final bool? toursEnabled;
  final ValueChanged<bool>? onToursChanged;
  final VoidCallback? onRetryTours;
  final ValueChanged<bool>? onSignInAlerts;
  final VoidCallback? onDelete, onLogOut;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final languageCode = Localizations.localeOf(context).languageCode;
    final noteStyle =
        SettingsProfileInstanceText.inviteNote(
          persian: AppLocaleProfile.of(context).usesArabicScript,
        ).copyWith(
          color: security
              ? roles.color('On Surface/Muted')
              : HtmlJourneyTokens.obGray,
        );
    final version = data['settingsVersion'];
    final page = security ? 'security' : 'settings';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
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
              if (modules.isEmpty) Text(s.accountDetailEmpty),
              for (final module in modules) ...[
                SettingsGroup(
                  elementId:
                      'account.$page.group.${_identitySegment(module.section)}',
                  sourceNode: '23168:${_section(module.section, s).node}',
                  title: _section(module.section, s).label,
                  emphasizeText: !security,
                  tone: security
                      ? SettingsTextTone.source
                      : SettingsTextTone.uniformGray,
                  rows: [
                    for (final row in module.rows)
                      _row(row, s, languageCode, page),
                  ],
                ),
                if (module.rows.contains(_Row.tours) && onRetryTours != null)
                  AppButton(
                    elementId: 'account.settings.tours-retry',
                    label: s.accountDetailRetry,
                    onPressed: onRetryTours,
                  ),
                if (module.section == AccountSettingsSection.password)
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: _Metrics.inviteLabelInset,
                    ),
                    child: Text(
                      s.accountSettingsPasswordNote,
                      style: noteStyle,
                    ),
                  ),
              ],
            ],
          ),
        ),
        if (!security) ...[
          // D-411: Master Bottom CTA instance `20688:197688` (Rose/500).
          ButtonHitRegion(
            child: BottomCta(
              elementId: 'account.settings.actions',
              secondary: AppButton(
                elementId: 'account.settings.delete',
                label: s.accountSettingsDeleteV2,
                type: AppButtonType.text,
                foregroundColor: roles.rose500,
                onPressed: onDelete,
              ),
              primary: AppButton(
                elementId: 'account.settings.signout',
                label: s.accountSettingsLogoutV2,
                family: AppButtonFamily.fill,
                backgroundColor: roles.rose500,
                foregroundColor: roles.color('Alpha/White'),
                onPressed: onLogOut,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: _Metrics.pageHeadingPaddingInline,
              vertical: _Metrics.pageHeadingPaddingBlock,
            ),
            child: Text(
              [
                if (version is String && version.isNotEmpty)
                  s.accountSettingsVersion(version),
                s.accountSettingsPublisher,
              ].join(' · '),
              style: noteStyle,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ],
    );
  }

  ({int node, String label}) _section(
    AccountSettingsSection section,
    AppLocalizations s,
  ) => switch (section) {
    AccountSettingsSection.preferences => (
      node: 227684,
      label: s.accountSettingsPreferences,
    ),
    AccountSettingsSection.play => (node: 227694, label: s.accountSettingsPlay),
    AccountSettingsSection.privacyAndSecurity => (
      node: 227700,
      label: s.accountSettingsPrivacySecurity,
    ),
    AccountSettingsSection.data => (node: 227712, label: s.accountSettingsData),
    AccountSettingsSection.about => (
      node: 227716,
      label: s.accountSettingsAbout,
    ),
    AccountSettingsSection.password => (
      node: 226193,
      label: s.accountSettingsPassword,
    ),
    AccountSettingsSection.protection => (
      node: 226199,
      label: s.accountSettingsProtection,
    ),
    AccountSettingsSection.sessions => (
      node: 226205,
      label: s.accountSettingsSessions,
    ),
  };

  SettingsRow _row(
    _Row row,
    AppLocalizations s,
    String languageCode,
    String page,
  ) {
    final (node, label) = switch (row) {
      _Row.notifications => (227685, s.accountDetailNotifications),
      _Row.sound => (227687, s.accountSettingsSound),
      _Row.appearance => (227689, s.accountDetailAppearance),
      _Row.language => (227691, s.accountMenuLanguage),
      _Row.responsiblePlay => (227695, s.accountDetailLimits),
      _Row.tours => (227697, s.accountSettingsTours),
      _Row.security => (227701, s.accountDetailSecurity),
      _Row.twoStep => (security ? 226200 : 227703, s.accountFlowTwoStep),
      _Row.devices => (security ? 226206 : 227705, s.accountSettingsDevices),
      _Row.privacy => (227707, s.accountProfilePrivacyV2),
      _Row.linkedAccounts => (227709, s.accountDetailLinked),
      _Row.storage => (227713, s.accountSettingsStorage),
      _Row.support => (227717, s.accountSettingsSupport),
      _Row.legal => (227719, s.accountDetailLegal),
      _Row.about => (227721, s.accountSettingsAboutMyGame),
      _Row.changePassword => (226194, s.accountFlowChangePassword),
      _Row.signInAlerts => (226202, s.accountFlowSignInAlerts),
    };
    String? status(Object? value) => switch (value) {
      true => s.accountSettingsOn,
      false => s.accountSettingsOff,
      _ => null,
    };
    String? count(Object? value) => value is int && value >= 0
        ? formatCount(value, languageCode: languageCode)
        : null;
    final value = switch (row) {
      _Row.notifications => status(data['notificationsEnabled']),
      _Row.sound when data['soundPreset'] == 'custom' =>
        s.accountSettingsCustom,
      _Row.appearance => s.accountDetailDark,
      _Row.language when languageCode == 'en' => s.accountDetailEnglish,
      _Row.language when languageCode == 'fa' => s.accountDetailPersian,
      _Row.twoStep => status(data['twoStepVerification']),
      _Row.devices => switch (count(data['activeDeviceCount'])) {
        final count? => s.accountSettingsDeviceCount(count),
        null => null,
      },
      _Row.linkedAccounts => count(data['linkedAccountCount']),
      _Row.about =>
        data['settingsVersion'] is String
            ? data['settingsVersion'] as String
            : null,
      _ => null,
    };
    final detail = switch (row) {
      _Row.tours => s.accountSettingsToursNote,
      _Row.security || _Row.changePassword => _passwordChanged(s, languageCode),
      _Row.privacy => s.accountProfilePrivacyDetailV2,
      _Row.support => switch (data['supportHours']) {
        {'start': final String start, 'end': final String end} =>
          s.accountSettingsSupportTime(
            localizedDigits(start, languageCode: languageCode),
            localizedDigits(end, languageCode: languageCode),
          ),
        _ => null,
      },
      _Row.devices when security => s.accountSettingsDevicesNote,
      _Row.twoStep when security => s.accountSettingsTwoStepNote,
      _Row.signInAlerts => s.accountSettingsSignInNote,
      _ => null,
    };
    final hasSwitch = row == _Row.tours || row == _Row.signInAlerts;
    final switchValue = switch (row) {
      _Row.tours => toursEnabled,
      _Row.signInAlerts => data['signInAlerts'],
      _ => null,
    };
    final onSwitchChanged = switch (row) {
      _Row.tours => onToursChanged,
      _Row.signInAlerts => onSignInAlerts,
      _ => null,
    };
    return SettingsRow(
      elementId: 'account.$page.${_identitySegment(row)}',
      sourceNode: '23168:$node',
      label: label,
      icon: switch (row) {
        _Row.changePassword when security => const AccountSourceArtwork(
          SettingsAccountArtwork.securityPassword,
        ),
        _Row.twoStep when security => const AccountSourceArtwork(
          SettingsAccountArtwork.securityTwoStep,
        ),
        _Row.signInAlerts when security => const AccountSourceArtwork(
          SettingsAccountArtwork.securityAlerts,
        ),
        _Row.devices when security => const AccountSourceArtwork(
          SettingsAccountArtwork.securityDevices,
        ),
        _Row.notifications => const AccountSourceArtwork(
          SettingsAccountArtwork.settingsNotifications,
        ),
        _Row.sound => const AccountSourceArtwork(
          SettingsAccountArtwork.settingsSound,
        ),
        _Row.appearance => const AccountSourceArtwork(
          SettingsAccountArtwork.settingsAppearance,
        ),
        _Row.language => const AccountSourceArtwork(
          SettingsAccountArtwork.settingsLanguage,
        ),
        _Row.responsiblePlay => const AccountSourceArtwork(
          SettingsAccountArtwork.settingsResponsiblePlay,
        ),
        _Row.security => const AccountSourceArtwork(
          SettingsAccountArtwork.settingsSecurity,
        ),
        _Row.twoStep => const AccountSourceArtwork(
          SettingsAccountArtwork.settingsTwoStep,
        ),
        _Row.devices => const AccountSourceArtwork(
          SettingsAccountArtwork.securityDevices,
        ),
        _Row.privacy => const AccountSourceArtwork(
          SettingsAccountArtwork.settingsPrivacy,
        ),
        _Row.storage => const AccountSourceArtwork(
          SettingsAccountArtwork.settingsStorage,
        ),
        _Row.support => const AccountSourceArtwork(
          SettingsAccountArtwork.settingsHelp,
        ),
        _Row.legal => const AccountSourceArtwork(
          SettingsAccountArtwork.settingsLegal,
        ),
        _Row.about => const AccountSourceArtwork(
          SettingsAccountArtwork.settingsAbout,
        ),
        _Row.tours => const AccountSourceArtwork(
          SettingsAccountArtwork.settingsTourFlag,
        ),
        _Row.linkedAccounts => const AccountSourceArtwork(
          SettingsAccountArtwork.settingsLinked,
        ),
        _ => null,
      },
      tone: security ? SettingsTextTone.source : SettingsTextTone.uniformGray,
      detail: detail,
      value: value,
      onPressed: actions[row],
      hasSwitch: hasSwitch,
      switchState: switch (switchValue) {
        true => AppSwitchState.on,
        false => AppSwitchState.off,
        _ => null,
      },
      onChanged: switchValue is bool && onSwitchChanged != null
          ? (next) => onSwitchChanged(next == AppSwitchState.on)
          : null,
    );
  }

  String? _passwordChanged(AppLocalizations s, String languageCode) {
    final raw = data['passwordChangedAt'];
    final date = raw is String ? DateTime.tryParse(raw) : null;
    if (date == null) return null;
    final formatted = formatMediumDate(date, languageCode: languageCode);
    return security
        ? s.accountSettingsPasswordLastChanged(formatted)
        : s.accountSettingsPasswordChanged(formatted);
  }
}
