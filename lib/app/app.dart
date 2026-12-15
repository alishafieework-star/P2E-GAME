import 'package:flutter/gestures.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/games/games.dart';
import '../shared/navigation/app_locations.dart';
import '../shared/navigation/push_once.dart';
import '../shared/notifications/notification_status.dart';
import '../shared/session/session.dart';
import '../shared/notifications/notification_bell_scope.dart';
import '../l10n/generated/app_localizations.dart';
import '../core/platform/device_inputs.dart';
import '../shared/preferences/device_motion_preference.dart';
import '../shared/preferences/device_haptic_preferences.dart';
import '../shared/platform/app_haptics.dart';
import '../shared/preferences/device_locale_preference.dart';
import '../shared/platform/menu_feedback.dart';
import 'notification_delivery_host.dart';
import 'router/app_router.dart';
import 'router/auth_transition.dart';
import 'platform/system_chrome.dart';
import 'startup/splash_overlay.dart';
import 'startup/startup_controller.dart';
import 'startup/session_recovery.dart';
import 'startup/session_recovery_surface.dart';
part 'app.g.dart';

// D-497: Persian is the product default; `en` stays supported. Language
// switching comes later from Settings.
@Riverpod(keepAlive: true)
Locale appLocale(Ref ref) {
  // D-052: observe OS changes. D-497 does not follow them yet.
  ref.watch(deviceLocalesProvider);
  return Locale(ref.watch(deviceLocalePreferenceProvider));
}

// D-046: neutral hosts may override this; product has no skin picker.
@Riverpod(keepAlive: true)
SkinDefinition appSkin(Ref ref) => productSkin;

/// Cached Material themes. The token-heavy build is cached inside
/// [AppThemeFactory]; these keepAlive providers stop P2EApp rebuilds (locale,
/// mouse-drag flag) from re-running the copyWith work, and rebuild only when
/// the skin or the platform target actually changes.
@Riverpod(keepAlive: true)
ThemeData appLightTheme(Ref ref) => _interactionTheme(
  AppThemeFactory.build(
    brightness: Brightness.light,
    skin: ref.watch(appSkinProvider),
  ).copyWith(
    platform: ref.watch(deviceTargetPlatformProvider),
    pageTransitionsTheme: sharedAuthPageTransitions,
  ),
  ref,
);

@Riverpod(keepAlive: true)
ThemeData appDarkTheme(Ref ref) => _interactionTheme(
  AppThemeFactory.build(
    brightness: Brightness.dark,
    skin: ref.watch(appSkinProvider),
  ).copyWith(
    platform: ref.watch(deviceTargetPlatformProvider),
    pageTransitionsTheme: sharedAuthPageTransitions,
  ),
  ref,
);

ThemeData _interactionTheme(ThemeData theme, Ref ref) => theme.copyWith(
  extensions: [
    ...theme.extensions.values,
    ControlFeedback((event) {
      if (!ref.mounted) return;
      if (event == ControlFeedbackEvent.activation) {
        unawaited(ref.read(menuFeedbackProvider).activate());
      }
      unawaited(
        ref.read(appHapticsProvider).emit(switch (event) {
          ControlFeedbackEvent.activation => HapticEvent.activation,
          ControlFeedbackEvent.textEdit => HapticEvent.textEdit,
        }),
      );
    }),
  ],
);

class P2EApp extends ConsumerWidget {
  const P2EApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mouseDrag = ref.watch(deviceMouseDragProvider);
    final reduceMotion = ref.watch(deviceReduceMotionProvider).value ?? false;
    ref.watch(deviceHapticSettingsProvider);
    ref.watch(gameDetailsSessionProvider);
    final startup = ref.watch(startupControllerProvider);
    final recoveryFailed = startup == StartupState.recoveryFailure;
    final recoveryPending =
        startup == StartupState.sessionCheck &&
        ref.read(startupSessionRecoveryProvider).isLoading;
    final signedIn =
        ref.watch(sessionControllerProvider) == SessionStatus.signedIn;
    final unreadNotifications = ref.watch(unreadNotificationCountProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: ref.watch(appLightThemeProvider),
      darkTheme: ref.watch(appDarkThemeProvider),
      themeMode:
          ThemeMode.dark, // D-065: provisional dark until System returns.
      locale: ref.watch(appLocaleProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final page = AppSystemChrome(
          child: MediaQuery(
            data: media.copyWith(
              disableAnimations: reduceMotion || media.disableAnimations,
              textScaler: media.textScaler.clamp(
                maxScaleFactor: contentTextScaleCap,
              ),
            ),
            child: SplashOverlay(
              // D-145: pages move over a solid surface, not a bare window.
              // D-441: the backdrop is the skin's Surface/Base, not the
              // Material default scaffold colour of the product theme.
              child: ColoredBox(
                color: SkinTheme.of(context)
                    .valuesFor(Theme.of(context).brightness)
                    .color('Surface/Base'),
                child: recoveryFailed || recoveryPending
                    ? StartupSessionRecoverySurface(
                        failed: recoveryFailed,
                        onRetry: () =>
                            ref.invalidate(startupSessionRecoveryProvider),
                      )
                    : NotificationBellScope(
                        hasUnread: unreadNotifications > 0,
                        onOpen: signedIn
                            ? (target) => pushOnce<void>(
                                target,
                                AppLocations.notifications,
                                origin: RouteOrigin.account,
                              )
                            : null,
                        child: NotificationDeliveryHost(child: child!),
                      ),
              ),
            ),
          ),
        );
        if (!mouseDrag) return page;
        final behavior = ScrollConfiguration.of(context);
        return ScrollConfiguration(
          behavior: behavior.copyWith(
            dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
          ),
          child: page,
        );
      },
    );
  }
}
