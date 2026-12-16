import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:p2e_design_system/design_system.dart';

import '../../l10n/generated/app_localizations.dart';
import '../platform/responsible_break.dart';
import '../platform/daily_play_limit.dart';
import '../platform/game_play_history.dart';
import '../platform/native_game_play.dart';
import '../session/session.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

/// D-337. Read the active restriction from the authenticated server at the
/// launch boundary. Native apps already opened outside MyGame are OS-owned.
Future<bool> allowResponsibleGameLaunch(BuildContext context) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final gateway = container.read(responsibleBreakGatewayProvider);
  final readLimit = container.read(readDailyPlayLimitProvider);
  if (gateway == null && readLimit == null) return true;
  final scope = container.read(sessionScopeProvider);
  bool current() =>
      context.mounted &&
      container.read(sessionScopeProvider) == scope &&
      container.read(sessionControllerProvider) == SessionStatus.signedIn &&
      identical(container.read(responsibleBreakGatewayProvider), gateway);
  if (!current()) return false;
  ResponsibleBreakState? state;
  try {
    state = await gateway?.read();
  } on Object {
    // A failed read cannot release a confirmed game restriction.
  }
  if (!context.mounted || !current()) return false;
  if (gateway != null && (state == null || state.activeUntil != null)) {
    await _showBreakStatus(context, container, scope, state?.activeUntil);
    return false;
  }
  var locked = false;
  try {
    final limit = await readLimit?.call();
    if (!current()) return false;
    if (limit != null &&
        limit.action == DailyPlayLimitAction.lock &&
        limit.duration > Duration.zero) {
      final today = await countedTodayPlay(
        await readTodayGamePlay(container.read(gamePlayHistoryProvider)),
        container.read(nativeGamePlayTodayProvider),
      );
      locked = today != null && today >= limit.duration;
    }
  } on Object {
    if (!context.mounted || !current()) return false;
    await _showBreakStatus(context, container, scope, null);
    return false;
  }
  if (!context.mounted || !current()) return false;
  if (!locked) return true;
  await _showBreakStatus(context, container, scope, null, dailyLock: true);
  return false;
}

Future<void> _showBreakStatus(
  BuildContext context,
  ProviderContainer container,
  SessionScope scope,
  DateTime? until, {
  bool dailyLock = false,
}) async {
  final navigator = Navigator.of(context);
  final reduce = MediaQuery.disableAnimationsOf(context);
  final strings = AppLocalizations.of(context);
  final title = dailyLock
      ? strings.accountResponsibleReached
      : until == null
      ? strings.accountResponsibleBreakUnavailable
      : strings.accountResponsibleBreakActive;
  final detail = dailyLock
      ? strings.accountResponsibleDailyLockTomorrow
      : until == null
      ? null
      : strings.accountResponsibleBreakUntil(
          DateFormat.yMMMd(Localizations.localeOf(context).toString())
              .add_jm()
              .format(until.toLocal()),
        );
  const id = 'game.responsible-break';
  await navigator.push<void>(
    PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: SettingsProfileInstanceColors.inviteSheetScrim,
      transitionDuration: reduce ? Duration.zero : HtmlJourneyTokens.sheetEnter,
      reverseTransitionDuration: reduce
          ? Duration.zero
          : HtmlJourneyTokens.sheetExit,
      transitionsBuilder: (context, animation, _, child) =>
          AppSheet.routeTransition(context, animation, child),
      pageBuilder: (_, _, _) => UncontrolledProviderScope(
        container: container,
        child: UiIdentityScope(
          routeName: id,
          child: Consumer(
            builder: (context, ref, _) {
              final currentScope = ref.watch(sessionScopeProvider);
              final status = ref.watch(sessionControllerProvider);
              if (currentScope != scope || status != SessionStatus.signedIn) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!context.mounted) return;
                  final route = ModalRoute.of(context);
                  if (route != null && route.isActive) {
                    navigator.removeRoute(route);
                  }
                });
                return const SizedBox.shrink();
              }
              final roles = SkinTheme.of(context)
                  .valuesFor(Theme.of(context).brightness);
              final persian = Directionality.of(context) == TextDirection.rtl;
              return AppSheet(
                elementId: '$id.sheet',
                runtimeLocator: UiIdentityScope.resolve(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AccountMenuTokens.detailPanelPadding,
                  children: [
                    Text(
                      title,
                      style: SettingsProfileInstanceText.pageTitle(
                        persian: persian,
                      ).copyWith(color: roles.onSurfaceEmphasis),
                    ),
                    if (detail != null)
                      Text(
                        detail,
                        style: SettingsProfileInstanceText.pageSubtitle(
                          persian: persian,
                        ).copyWith(color: roles.onSurfaceBase),
                      ),
                    AppButton(
                      elementId: '$id.close',
                      label: strings.authHelpClose,
                      onPressed: () {
                        if (ModalRoute.of(context)?.isCurrent == true) {
                          navigator.pop();
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}
