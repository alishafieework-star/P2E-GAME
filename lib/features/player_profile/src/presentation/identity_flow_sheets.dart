import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../domain/identity_verification.dart';
import 'identity_birth_date_sheet.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

Future<String?> chooseIdentityCountry(
  BuildContext context,
  List<IdentityCountry> countries,
) {
  final s = AppLocalizations.of(context);
  return AppSheet.show<String>(
    context: context,
    elementId: 'account.identity.country',
    child: Builder(
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.accountIdentityCountry,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          for (final country in countries)
            AppButton(
              elementId: 'account.identity.country.${country.code}',
              family: AppButtonFamily.fill,
              type: AppButtonType.tonal,
              label: country.label,
              onPressed: () => Navigator.of(sheetContext).pop(country.code),
            ),
        ],
      ),
    ),
  );
}

Future<bool> confirmIdentityCameraAccess(
  BuildContext context, {
  required bool needsSettings,
}) async {
  final s = AppLocalizations.of(context);
  final selection = await AppSheet.show<({Future<void> dismissed})>(
    context: context,
    elementId: 'account.identity.camera-permission',
    child: Builder(
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AccountMenuTokens.sectionGap,
        children: [
          Text(
            s.accountIdentityCameraAccessTitle,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          Text(
            needsSettings
                ? s.accountIdentityCameraAccessDenied
                : s.accountIdentityCameraAccessNote,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          AppButton(
            elementId: 'account.identity.camera-permission.accept',
            family: AppButtonFamily.fill,
            label: needsSettings
                ? s.accountIdentityCameraSettings
                : s.accountFlowYes,
            onPressed: () {
              final route = ModalRoute.of(sheetContext)!;
              if (route.isCurrent) {
                Navigator.of(sheetContext).pop((dismissed: route.completed));
              }
            },
          ),
          AppButton(
            elementId: 'account.identity.camera-permission.cancel',
            family: AppButtonFamily.fill,
            type: AppButtonType.tonal,
            label: s.accountDevicesCancel,
            onPressed: () => Navigator.of(sheetContext).pop(),
          ),
        ],
      ),
    ),
  );
  if (selection == null) return false;
  await selection.dismissed;
  return true;
}

Future<DateTime?> chooseIdentityBirthDate(
  BuildContext context,
  IdentityVerificationOptions options,
  DateTime initial,
) {
  final reduceMotion =
      MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.accessibleNavigationOf(context);
  return Navigator.of(context).push<DateTime>(
    PageRouteBuilder<DateTime>(
      opaque: false,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: SettingsProfileInstanceColors.inviteSheetScrim,
      transitionDuration: reduceMotion
          ? Duration.zero
          : HtmlJourneyTokens.sheetEnter,
      reverseTransitionDuration: reduceMotion
          ? Duration.zero
          : HtmlJourneyTokens.sheetExit,
      transitionsBuilder: (context, animation, _, child) =>
          AppSheet.routeTransition(context, animation, child),
      pageBuilder: (sheetContext, _, _) => UiIdentityScope(
        routeName: 'account.identity.birth-date',
        child: IdentityBirthDateSheet(
          minimum: options.minimumBirthDate,
          maximum: options.maximumBirthDate,
          initial: initial,
          onDone: (value) => Navigator.of(sheetContext).pop(value),
          onCancel: () => Navigator.of(sheetContext).pop(),
        ),
      ),
    ),
  );
}
