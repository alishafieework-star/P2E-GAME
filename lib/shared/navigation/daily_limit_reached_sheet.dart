import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../l10n/generated/app_localizations.dart';
import '../formatting/numbers.dart';
import '../widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

/// Returns true only for the explicit 15-minute continuation.
Future<bool> showDailyLimitReached(
  BuildContext context, {
  required Duration limit,
  required bool canContinue,
}) async {
  final s = AppLocalizations.of(context);
  final language = Localizations.localeOf(context).languageCode;
  final total = formatCount(limit.inMinutes, languageCode: language);
  final dark = Theme.of(context).brightness == Brightness.dark;
  final granted = await AppSheet.show<bool>(
    context: context,
    elementId: 'game.daily-limit.reached',
    barrierDismissible: false,
    scrim: AppSheetScrim.strong,
    child: Builder(
      builder: (context) {
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final roles = SkinTheme.of(context)
            .valuesFor(Theme.of(context).brightness);
        void close([bool extended = false]) {
          if (ModalRoute.of(context)?.isCurrent == true) {
            Navigator.of(context).pop(extended);
          }
        }

        return Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: SettingsProfileInstanceMetrics.inviteLabelInset,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AccountMenuTokens.detailPanelPadding,
            children: [
              if (dark)
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _LimitReachedBadge(),
                ),
              Semantics(
                header: true,
                child: Text(
                  s.accountResponsibleLimitReachedTitle,
                  style: SettingsProfileInstanceText.pageTitle(persian: rtl)
                      .copyWith(color: roles.onSurfaceEmphasis),
                ),
              ),
              Text(
                canContinue
                    ? s.accountResponsibleLimitReachedReminder(total)
                    : s.accountResponsibleLimitReachedLocked(total),
                style: SettingsProfileInstanceText.inviteSection(persian: rtl)
                    .copyWith(color: roles.onSurfaceVariant),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: SettingsProfileInstanceMetrics.storageChartGap,
                children: [
                  AppButton(
                    elementId: 'game.daily-limit.break',
                    label: s.accountFlowTakeBreak,
                    tone: AppButtonTone.accent,
                    onPressed: close,
                  ),
                  if (canContinue)
                    AppButton(
                      elementId: 'game.daily-limit.extend',
                      label: s.accountResponsibleLimitContinue,
                      type: AppButtonType.text,
                      onPressed: () => close(true),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
  return granted == true;
}

class _LimitReachedBadge extends StatelessWidget {
  const _LimitReachedBadge();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: SettingsAccountInstanceColors.primaryContainer,
      borderRadius: BorderRadiusDirectional.circular(
        SettingsProfileInstanceMetrics.responsibleLimitBadgeRadius,
      ),
    ),
    child: const Padding(
      padding: EdgeInsetsDirectional.all(
        SettingsProfileInstanceMetrics.responsibleLimitBadgeInset,
      ),
      child: AccountSourceArtwork(SettingsAccountArtwork.responsibleBreakCup),
    ),
  );
}
