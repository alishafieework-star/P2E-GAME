import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'widgets/settings_group.dart';
import 'widgets/settings_theme_picker.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

class AccountAppearanceBody extends StatelessWidget {
  const AccountAppearanceBody({
    super.key,
    required this.reduced,
    required this.showHomeBalance,
    this.onReduceMotion,
    this.onRetryMotion,
    this.onHomeBalance,
    this.onRetryHomeBalance,
  });

  final bool? reduced;
  final bool? showHomeBalance;
  final ValueChanged<bool>? onReduceMotion;
  final ValueChanged<bool>? onHomeBalance;
  final VoidCallback? onRetryMotion;
  final VoidCallback? onRetryHomeBalance;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return SettingsGroupsLayout(
      children: [
        SettingsThemePicker(
          heading: s.accountDetailTheme,
          system: s.accountDetailSystem,
          dark: s.accountDetailDark,
          light: s.accountDetailLight,
        ),
        SettingsGroup(
          elementId: 'account.appearance.display',
          sourceNode: '23168:229437',
          title: s.accountAppearanceDisplay,
          rows: [
            SettingsRow(
              elementId: 'account.appearance.text-size',
              sourceNode: '23168:229438',
              label: s.accountAppearanceTextSize,
              icon: const AccountSourceArtwork(
                SettingsAccountArtwork.appearanceTextSize,
              ),
              value: s.accountSettingsLanguageDefault,
            ),
            SettingsRow(
              elementId: 'account.appearance.reduce-motion',
              sourceNode: '23168:229440',
              label: s.accountAppearanceReduceMotion,
              icon: const AccountSourceArtwork(
                SettingsAccountArtwork.appearanceReduceMotion,
              ),
              detail: s.accountAppearanceReduceMotionNote,
              hasSwitch: true,
              switchState: switch (reduced) {
                null => null,
                true => AppSwitchState.on,
                false => AppSwitchState.off,
              },
              onChanged: onReduceMotion == null
                  ? null
                  : (value) => onReduceMotion!(value == AppSwitchState.on),
            ),
            SettingsRow(
              elementId: 'account.appearance.home-balance',
              sourceNode: '23168:229442',
              label: s.accountAppearanceHomeBalance,
              icon: const AccountSourceArtwork(
                SettingsAccountArtwork.appearanceHomeBalance,
              ),
              detail: s.accountAppearanceHomeBalanceNote,
              hasSwitch: true,
              switchState: switch (showHomeBalance) {
                true => AppSwitchState.on,
                false => AppSwitchState.off,
                null => null,
              },
              onChanged: onHomeBalance == null
                  ? null
                  : (value) => onHomeBalance!(value == AppSwitchState.on),
            ),
          ],
        ),
        if (onRetryMotion != null)
          AppButton(
            elementId: 'account.appearance.motion-retry',
            label: s.accountDetailRetry,
            onPressed: onRetryMotion,
          ),
        if (onRetryHomeBalance != null)
          AppButton(
            elementId: 'account.appearance.balance-retry',
            label: s.accountDetailRetry,
            onPressed: onRetryHomeBalance,
          ),
        SettingsGroupNote(s.accountAppearanceSystemNote),
      ],
    );
  }
}
