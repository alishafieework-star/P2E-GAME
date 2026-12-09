import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'widgets/settings_group.dart';
import 'widgets/settings_two_step_status.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

class AccountTwoStepBody extends StatelessWidget {
  const AccountTwoStepBody({
    super.key,
    required this.enabled,
    this.recoveryEmailDisplay,
    this.hasHint,
    this.onChangePassword,
    this.onTurnOff,
  });

  final bool? enabled, hasHint;
  final String? recoveryEmailDisplay;
  final VoidCallback? onChangePassword, onTurnOff;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final isEnabled = enabled;
    return SettingsGroupsLayout(
      children: [
        if (isEnabled == null)
          Text(s.accountDetailEmpty)
        else
          SettingsTwoStepStatus(
            enabled: isEnabled,
            title: isEnabled ? s.accountTwoStepOnTitle : s.accountSettingsOff,
            detail: isEnabled ? s.accountTwoStepOnNote : null,
          ),
        if (isEnabled == true) ...[
          SettingsGroup(
            elementId: 'account.two-step.manage',
            sourceNode: '23168:228403',
            title: s.accountTwoStepManage,
            rows: [
              SettingsRow(
                elementId: 'account.two-step.change-password',
                sourceNode: '23168:228404',
                label: s.accountFlowChangePassword,
                icon: const AccountSourceArtwork(
                  SettingsAccountArtwork.twoStepPassword,
                ),
                onPressed: onChangePassword,
              ),
              SettingsRow(
                elementId: 'account.two-step.recovery-email',
                sourceNode: '23168:228406',
                label: s.accountTwoStepRecoveryEmail,
                icon: const AccountSourceArtwork(
                  SettingsAccountArtwork.twoStepRecoveryEmail,
                ),
                value: recoveryEmailDisplay,
                extendedValue: true,
              ),
              SettingsRow(
                elementId: 'account.two-step.password-hint',
                sourceNode: '23168:228408',
                label: s.accountTwoStepHint,
                icon: const AccountSourceArtwork(
                  SettingsAccountArtwork.twoStepHint,
                ),
                value: hasHint == true ? s.accountTwoStepHintSet : null,
              ),
            ],
          ),
          SettingsGroup(
            elementId: 'account.two-step.actions',
            sourceNode: '23168:228409',
            rows: [
              SettingsRow(
                elementId: 'account.two-step.turn-off',
                sourceNode: '23168:228410',
                label: s.accountTwoStepTurnOff,
                icon: const AccountSourceArtwork(
                  SettingsAccountArtwork.twoStepTurnOff,
                ),
                destructive: true,
                showChevron: false,
                onPressed: onTurnOff,
              ),
            ],
          ),
          SettingsGroupNote(s.accountTwoStepRecoveryNote),
        ],
      ],
    );
  }
}
