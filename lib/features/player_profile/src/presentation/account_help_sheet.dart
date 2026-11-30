import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/navigation/app_locations.dart';
import '../../../../shared/navigation/push_once.dart';
import 'widgets/account_sheet_host.dart';
import 'widgets/account_sheet_surface.dart';

/// Existing Help route content only. D-233 intentionally leaves the new Menu
/// trigger open; rendering this surface does not activate Help & FAQ (D-235).
class AccountHelpSheet extends StatelessWidget {
  const AccountHelpSheet({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return AccountSheetHost(
      child: AccountSheetSurface(
        elementId: 'account.help.sheet',
        usage: AccountSheetUsage.help,
        title: s.accountDetailNeedHelp,
        subtitle: s.accountDetailHelpBody,
        primaryLabel: s.accountDetailContact,
        onPrimary: () => pushOnce<void>(
          context,
          AppLocations.accountDestination('support-chat'),
          origin: RouteOrigin.account,
        ),
        secondaryLabel: MaterialLocalizations.of(context).closeButtonLabel,
        onSecondary: () {
          final router = GoRouter.of(context);
          router.canPop() ? router.pop() : router.go(AppLocations.accountMenu);
        },
      ),
    );
  }
}
