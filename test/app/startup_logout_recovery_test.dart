import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/auth_bindings.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/startup/session_recovery.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/features/auth/auth.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/shared/preferences/device_preferences.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import '../support/auth_harness.dart' show ImmediateRepositories;
import '../support/product_capture.dart';

void main() {
  for (final rtl in [false, true]) {
    testWidgets(
      'startup cleanup blocks entry, fails visibly and retries rtl=$rtl',
      (tester) async {
        tester.view.physicalSize = rtl
            ? const Size(320, 640)
            : const Size(402, 874);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = rtl ? 2 : 1;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: rtl);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        final gate = Completer<void>();
        var attempts = 0;
        const config = AppConfig(environment: AppEnvironment.dev);
        final overrides = [
          ...authBindings(config),
          if (rtl) appLocaleProvider.overrideWithValue(const Locale('fa')),
          welcomeOfferRepositoryProvider.overrideWithValue(
            ImmediateRepositories(),
          ),
          devicePreferencesRepositoryProvider.overrideWithValue(
            EphemeralDevicePreferences()
              ..value = const DevicePreferences(onboardingSeen: true),
          ),
          startupSessionRecoveryProvider.overrideWith((_) {
            attempts++;
            return attempts == 1 ? gate.future : Future<void>.value();
          }),
        ];
        final container = ProviderContainer(
          overrides: {
            for (final override in overrides) override.origin: override,
          }.values.toList(),
        );
        addTearDown(container.dispose);
        addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
        await container.read(devicePreferencesProvider.future);
        container.read(splashGateProvider.notifier).collapse();
        final subscription = container.listen(appRouterProvider, (_, _) {});
        addTearDown(subscription.close);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: RepaintBoundary(
              key: const ValueKey('startup.recovery.capture'),
              child: MediaQuery(
                data: MediaQueryData(
                  textScaler: TextScaler.linear(rtl ? 2 : 1),
                  disableAnimations: rtl,
                ),
                child: P2EApp(),
              ),
            ),
          ),
        );
        // Let the existing splash finish; recovery remains independently pending.
        await tester.pump(const Duration(seconds: 5));
        await tester.pump();
        expect(
          subscription.read().routeInformationProvider.value.uri.path,
          '/startup',
        );
        expect(find.byType(AuthEntryScreen), findsNothing);
        expect(attempts, 1);
        final progress = find.byType(AppProgressBar);
        expect(progress, findsOneWidget);
        expect(MediaQuery.disableAnimationsOf(tester.element(progress)), rtl);
        expect(TickerMode.valuesOf(tester.element(progress)).enabled, !rtl);
        await captureProductEvidence(
          tester,
          find.byKey(const ValueKey('startup.recovery.capture')),
          'phase02-startup-recovery-pending-${rtl ? 'rtl-2x' : 'en-1x'}',
          configuration: {
            'request': 'R-128',
            'source': 'provisional startup progress; no supplied Figma frame',
            'reducedMotion': rtl,
          },
        );
        gate.completeError(StateError('Controlled persistent cleanup failure'));
        await tester.pumpAndSettle();
        expect(
          container.read(startupControllerProvider),
          StartupState.recoveryFailure,
        );
        final failure = find.byKey(
          const ValueKey('startup.logout-recovery.failure'),
        );
        expect(failure, findsOneWidget);
        final errorContext = tester.element(failure);
        expect(
          Directionality.of(errorContext),
          rtl ? TextDirection.rtl : TextDirection.ltr,
        );
        expect(MediaQuery.textScalerOf(errorContext).scale(1), rtl ? 2 : 1);
        expect(find.byType(AuthEntryScreen), findsNothing);
        await captureProductEvidence(
          tester,
          find.byKey(const ValueKey('startup.recovery.capture')),
          'phase02-startup-recovery-error-${rtl ? 'rtl-2x' : 'en-1x'}',
          configuration: {
            'request': 'R-128',
            'source': 'provisional existing R-009 SectionError; no supplied startup Figma frame',
            'rtlPlumbing': rtl,
          },
        );
        final retry = find.byWidgetPredicate(
          (widget) =>
              widget is AppButton &&
              widget.elementId == 'startup.logout-recovery.error.retry',
        );
        await tester.tap(retry);
        await tester.pumpAndSettle();
        expect(attempts, 2);
        expect(failure, findsNothing);
        expect(find.byType(AuthEntryScreen), findsOneWidget);
        expect(subscription.read().state.uri.path, '/entry');
        expect(
          container.read(sessionControllerProvider),
          SessionStatus.signedOut,
        );
        expect(container.read(sessionScopeProvider).userId, isNull);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'even an existing signed-in read model cannot bypass pending cleanup',
    (tester) async {
      final pending = Completer<void>();
      final container = ProviderContainer(
        overrides: [
          devicePreferencesRepositoryProvider.overrideWithValue(
            EphemeralDevicePreferences()
              ..value = const DevicePreferences(onboardingSeen: true),
          ),
          startupSessionRecoveryProvider.overrideWith((_) => pending.future),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      container.read(splashGateProvider.notifier).collapse();
      await container.read(devicePreferencesProvider.future);
      final sub = container.listen(appRouterProvider, (_, _) {});
      addTearDown(sub.close);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const P2EApp()),
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      sub.read().go('/account');
      await tester.pump();
      expect(find.byType(AccountMenuScreen), findsNothing);
      expect(find.byType(AppProgressBar), findsOneWidget);
      expect(
        container.read(startupControllerProvider),
        StartupState.sessionCheck,
      );
    },
  );
}
