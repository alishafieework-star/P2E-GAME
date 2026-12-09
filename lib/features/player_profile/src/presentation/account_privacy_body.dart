import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../domain/account_privacy_data.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'widgets/settings_group.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

String privacyControlId(Enum field) => field.name.replaceAllMapped(
  RegExp('[A-Z]'),
  (match) => '-${match[0]!.toLowerCase()}',
);

String privacyFieldLabel(AppLocalizations s, PrivacyField field) =>
    switch (field) {
      PrivacyField.photo => s.accountPrivacyPhoto,
      PrivacyField.points => s.accountPrivacyPoints,
      PrivacyField.activity => s.accountPrivacyActivity,
      PrivacyField.online => s.accountPrivacyOnline,
      PrivacyField.clan => s.accountPrivacyClan,
      PrivacyField.friendRequests => s.accountPrivacyFriendRequests,
      PrivacyField.challenges => s.accountPrivacyChallenges,
      PrivacyField.clanInvites => s.accountPrivacyClanInvites,
    };
String privacyAudienceLabel(AppLocalizations s, PrivacyAudience value) =>
    switch (value) {
      PrivacyAudience.everybody => s.accountPrivacyEverybody,
      PrivacyAudience.friends => s.accountPrivacyFriends,
      PrivacyAudience.friendsOfFriends => s.accountPrivacyFriendsOfFriends,
      PrivacyAudience.nobody => s.accountPrivacyNobody,
    };

class AccountPrivacyBody extends StatelessWidget {
  const AccountPrivacyBody({
    super.key,
    required this.data,
    required this.busy,
    this.choose,
    this.toggle,
  });
  final AccountPrivacyData data;
  final bool busy;
  final ValueChanged<PrivacyField>? choose;
  final void Function(PrivacyToggle, bool)? toggle;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    SettingsRow audience(
      PrivacyField field,
      int node,
      SettingsAccountArtwork artwork, {
      String? detail,
    }) => SettingsRow(
      elementId: 'account.privacy.${privacyControlId(field)}',
      sourceNode: '23168:$node',
      label: privacyFieldLabel(s, field),
      detail: detail,
      icon: AccountSourceArtwork(artwork),
      value: privacyAudienceLabel(s, data.audiences[field]!),
      extendedValue: field == PrivacyField.clanInvites,
      valueLayout: SettingsValueLayout.sourceIntrinsic,
      onPressed: busy || choose == null ? null : () => choose!(field),
    );
    SettingsRow control(
      PrivacyToggle field,
      int node,
      String label,
      SettingsAccountArtwork artwork, {
      String? detail,
    }) => SettingsRow(
      elementId: 'account.privacy.${privacyControlId(field)}',
      sourceNode: '23168:$node',
      label: label,
      detail: detail,
      icon: AccountSourceArtwork(artwork),
      hasSwitch: true,
      switchState: data.toggles[field]!
          ? AppSwitchState.on
          : AppSwitchState.off,
      onChanged: busy || toggle == null
          ? null
          : (value) => toggle!(field, value == AppSwitchState.on),
    );
    final registry = <String, Widget Function()>{
      'photo': () => audience(
        PrivacyField.photo,
        228579,
        SettingsAccountArtwork.privacyPhoto,
      ),
      'points': () => audience(
        PrivacyField.points,
        228581,
        SettingsAccountArtwork.privacyPoints,
      ),
      'activity': () => audience(
        PrivacyField.activity,
        228583,
        SettingsAccountArtwork.privacyActivity,
        detail: s.accountPrivacyActivityHint,
      ),
      'online': () => audience(
        PrivacyField.online,
        228585,
        SettingsAccountArtwork.privacyOnline,
      ),
      'clan': () => audience(
        PrivacyField.clan,
        228587,
        SettingsAccountArtwork.privacyClan,
      ),
      'publicLeaderboards': () => control(
        PrivacyToggle.publicLeaderboards,
        228591,
        s.accountPrivacyPublicBoards,
        SettingsAccountArtwork.privacyLeaderboard,
      ),
      'realName': () => control(
        PrivacyToggle.realName,
        228593,
        s.accountPrivacyRealName,
        SettingsAccountArtwork.privacyRealName,
        detail: data.toggles[PrivacyToggle.realName]!
            ? s.accountPrivacyRealNameOnHint
            : s.accountPrivacyRealNameHint,
      ),
      'clanRank': () => control(
        PrivacyToggle.clanRank,
        228595,
        s.accountPrivacyClanRank,
        SettingsAccountArtwork.privacyClanRank,
      ),
      'friendRequests': () => audience(
        PrivacyField.friendRequests,
        228599,
        SettingsAccountArtwork.privacyFriendRequests,
      ),
      'challenges': () => audience(
        PrivacyField.challenges,
        228601,
        SettingsAccountArtwork.privacyChallenges,
      ),
      'clanInvites': () => audience(
        PrivacyField.clanInvites,
        228603,
        SettingsAccountArtwork.privacyClanInvites,
      ),
    };
    return SettingsGroupsLayout(
      children: [
        for (final module in data.modules)
          SettingsGroup(
            elementId: 'account.privacy.${module.kind.name}',
            sourceNode: switch (module.kind) {
              PrivacySectionKind.visibility => '23168:228578',
              PrivacySectionKind.leaderboards => '23168:228590',
              PrivacySectionKind.interactions => '23168:228598',
            },
            title: switch (module.kind) {
              PrivacySectionKind.visibility => s.accountPrivacyWhoSees,
              PrivacySectionKind.leaderboards => s.accountPrivacyLeaderboards,
              PrivacySectionKind.interactions => s.accountPrivacyWhoCan,
            },
            rows: [for (final row in module.rows) registry[row]!()],
          ),
        SettingsGroupNote(s.accountPrivacyNote),
      ],
    );
  }
}
