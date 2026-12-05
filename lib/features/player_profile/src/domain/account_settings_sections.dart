import 'account_menu_data.dart';

enum AccountSettingsRow {
  notifications,
  sound,
  appearance,
  language,
  responsiblePlay,
  tours,
  security,
  twoStep,
  devices,
  privacy,
  linkedAccounts,
  storage,
  support,
  legal,
  about,
  changePassword,
  signInAlerts,
}

enum AccountSettingsSection {
  preferences({
    AccountSettingsRow.notifications,
    AccountSettingsRow.sound,
    AccountSettingsRow.appearance,
    AccountSettingsRow.language,
  }),
  play({AccountSettingsRow.responsiblePlay, AccountSettingsRow.tours}),
  privacyAndSecurity({
    AccountSettingsRow.security,
    AccountSettingsRow.twoStep,
    AccountSettingsRow.devices,
    AccountSettingsRow.privacy,
    AccountSettingsRow.linkedAccounts,
  }),
  data({AccountSettingsRow.storage}),
  about({
    AccountSettingsRow.support,
    AccountSettingsRow.legal,
    AccountSettingsRow.about,
  }),
  password({AccountSettingsRow.changePassword}),
  protection({AccountSettingsRow.twoStep, AccountSettingsRow.signInAlerts}),
  sessions({AccountSettingsRow.devices});

  const AccountSettingsSection(this.supportedRows);

  final Set<AccountSettingsRow> supportedRows;
}

typedef AccountSettingsModule = ({
  AccountSettingsSection section,
  List<AccountSettingsRow> rows,
});

/// The server selects and orders the shipped groups and rows.
List<AccountSettingsModule> readAccountSettingsSections(
  AccountMenuData data, {
  required bool security,
}) {
  final key = security ? 'securitySections' : 'settingsSections';
  final source = data[key];
  if (source == null) return const [];
  final supported = security
      ? const {
          AccountSettingsSection.password,
          AccountSettingsSection.protection,
          AccountSettingsSection.sessions,
        }
      : const {
          AccountSettingsSection.preferences,
          AccountSettingsSection.play,
          AccountSettingsSection.privacyAndSecurity,
          AccountSettingsSection.data,
          AccountSettingsSection.about,
        };
  final sections = <AccountSettingsSection>{};
  final result = <AccountSettingsModule>[];
  if (source is! List) {
    throw FormatException('Invalid account composition: $key');
  }
  for (final item in source) {
    if (item is! Map || item['kind'] is! String || item['rows'] is! List) {
      throw FormatException('Invalid account composition: $key');
    }
    final section = supported
        .where((value) => value.name == item['kind'])
        .firstOrNull;
    if (section == null || !sections.add(section)) {
      throw FormatException('Invalid account composition: $key');
    }
    final rows = <AccountSettingsRow>{};
    for (final raw in item['rows'] as List) {
      final row = section.supportedRows
          .where((value) => value.name == raw)
          .firstOrNull;
      if (row == null || !rows.add(row)) {
        throw FormatException('Invalid account composition: $key');
      }
    }
    if (rows.isNotEmpty) {
      result.add((section: section, rows: List.unmodifiable(rows)));
    }
  }
  return List.unmodifiable(result);
}
