import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/mission_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';

import '../../../../shared/balance/balance.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/retry_policy.dart';
import '../domain/mission_flow.dart';
import 'providers.dart';
import '../../../../shared/player_chrome/authenticated_player_page.dart';

Future<Result<MissionPage>> loadMissionPage(
  WidgetRef ref,
  String placement,
) async {
  final repository = ref.read(missionsRepositoryProvider);
  final epoch = repository.accountEpoch;
  var attempt = 0;
  while (ref.context.mounted) {
    final result = await repository.page(placement: placement);
    if (!ref.context.mounted || epoch != repository.accountEpoch) {
      return const Failure(BusinessFailure('stale'));
    }
    if (result is Success<MissionPage>) {
      ref.invalidate(balanceProvider);
      return result;
    }
    final error = (result as Failure<MissionPage>).error;
    final delay = retryTransient(attempt++, error);
    if (delay == null) return result;
    await Future<void>.delayed(delay);
  }
  return const Failure(BusinessFailure('cancelled'));
}

/// Provisional network failure treatment, reusing the approved retry control.
class MissionLoadFailure extends StatelessWidget {
  const MissionLoadFailure({super.key, required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(AppLocalizations.of(context).missionCouldNotLoad),
        const SizedBox(height: MissionMetrics.gap),
        AppButton(
          elementId: 'missions.load.retry',
          label: AppLocalizations.of(context).shopRetry,
          onPressed: onRetry,
        ),
      ],
    ),
  );
}

/// Mission wrapper for the shared authenticated player chrome.
class MissionPageFrame extends AuthenticatedPlayerPage {
  const MissionPageFrame({
    super.key,
    required super.elementId,
    required super.child,
    super.root,
    super.walletVisible,
    super.terminal,
    super.onBack,
    super.notifications,
  });
}
