import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/session/session.dart';
import 'widgets/account_sheet_host.dart';
import 'widgets/settings_two_step_password_surface.dart';

class AccountTwoStepPasswordSheet extends ConsumerWidget {
  const AccountTwoStepPasswordSheet({super.key, required this.scope});
  final SessionScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(sessionScopeProvider);
    final status = ref.watch(sessionControllerProvider);
    if (current != scope || status != SessionStatus.signedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && ModalRoute.of(context)?.isCurrent == true) {
          Navigator.of(context).pop();
        }
      });
      return const SizedBox.shrink();
    }
    final s = AppLocalizations.of(context);
    return AccountSheetHost(
      child: SettingsTwoStepPasswordSurface(
        title: s.accountFlowChangePassword,
        subtitle: s.accountTwoStepPasswordNote,
        fieldLabel: s.accountFlowCurrentPassword,
        fieldHint: s.accountTwoStepPasswordHint,
        showPassword: s.accountFlowShowPassword,
        hidePassword: s.accountFlowHidePassword,
        cancel: s.accountDevicesCancel,
        continueLabel: s.accountFlowContinue,
        forgot: s.accountTwoStepForgot,
        onCancel: () => Navigator.of(context).pop(),
      ),
    );
  }
}
