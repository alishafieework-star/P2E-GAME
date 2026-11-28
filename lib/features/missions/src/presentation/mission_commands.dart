import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/balance/balance.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/widgets/mission_reward_feedback.dart';
import '../domain/mission_flow.dart';
import 'providers.dart';

/// One claim policy for all Mission origins. Retry keeps the same operation id.
/// The repository coalesces duplicate requests and resolves ambiguous outcomes.
Future<MissionOperation?> claimMissionReward(
  BuildContext context,
  WidgetRef ref, {
  required String rewardId,
  bool feedback = true,
}) async {
  while (context.mounted) {
    final result = await ref
        .read(missionsRepositoryProvider)
        .claim(rewardId: rewardId, requestId: 'claim-$rewardId');
    if (!context.mounted) return null;
    if (result case Success(:final value) when value.succeeded) {
      ref.invalidate(balanceProvider);
      ref.invalidate(questBoardProvider);
      ref.invalidate(missionPageProvider);
      if (value.fresh && feedback) {
        final amount = formatGain(
          value.rewardPoints,
          languageCode: Localizations.localeOf(context).languageCode,
        );
        showMissionReward(
          context,
          message: AppLocalizations.of(context).missionRewardAdded(amount),
        );
      }
      return value;
    }
    final strings = AppLocalizations.of(context);
    final retry = await AppDialog.show<bool>(
      context: context,
      elementId: 'missions.claim.error',
      title: strings.missionCouldNotClaim,
      body: strings.missionRewardKept,
      actions: [
        AppButton(
          elementId: 'missions.claim.close',
          label: strings.missionClose,
          type: AppButtonType.tonal,
          onPressed: () =>
              Navigator.of(context, rootNavigator: true).pop(false),
        ),
        AppButton(
          elementId: 'missions.claim.retry',
          label: strings.shopRetry,
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
        ),
      ],
    );
    if (retry != true) return null;
  }
  return null;
}
