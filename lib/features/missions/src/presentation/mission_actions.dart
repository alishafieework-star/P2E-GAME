import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/confirmation_toast.dart';
import 'launch_port.dart';

final _launching = Expando<Set<String>>();

/// Launch failures are visible and never produce reward feedback.
Future<void> launchMissionTarget(
  BuildContext context,
  WidgetRef ref, {
  required String targetId,
  required String kind,
}) async {
  final port = ref.read(missionLaunchPortProvider);
  final flights = _launching[port] ??= <String>{};
  if (!flights.add(targetId)) return;
  try {
    await port.launch(targetId: targetId, kind: kind);
  } on AppFailure {
    if (context.mounted) {
      ConfirmationToast.show(
        context,
        message: AppLocalizations.of(context).missionLaunchFailed,
        onDismiss: () {},
      );
    }
  } on Exception {
    if (context.mounted) {
      ConfirmationToast.show(
        context,
        message: AppLocalizations.of(context).missionLaunchFailed,
        onDismiss: () {},
      );
    }
  } finally {
    flights.remove(targetId);
  }
}
