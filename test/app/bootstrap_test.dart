import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/bootstrap.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/startup/session_recovery.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/main.dart' as release;
import 'package:mygame_p2e/features/auth/auth.dart';

void main() {
  for (final entrypoint in {'release': release.main}.entries) {
    testWidgets('${entrypoint.key} boots Auth Entry', (tester) async {
      SharedPreferences.setMockInitialValues({'pref.onboardingSeen': true});
      final fixtureRoot = await tester.runAsync(
        () => Directory.systemTemp.createTemp('settings-bootstrap-recovery-'),
      );
      addTearDown(() async {
        final resolved = await fixtureRoot!.resolveSymbolicLinks();
        final parent = await Directory.systemTemp.resolveSymbolicLinks();
        if (Directory(resolved).parent.path != parent ||
            !Directory(resolved).uri.pathSegments
                .where((s) => s.isNotEmpty)
                .last
                .startsWith('settings-bootstrap-recovery-')) {
          throw StateError(
            'Refusing cleanup outside the owned bootstrap fixture',
          );
        }
        await Directory(resolved).delete(recursive: true);
      });
      const cacheChannel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        cacheChannel,
        (_) async => fixtureRoot!.path,
      );
      addTearDown(() => messenger.setMockMethodCallHandler(cacheChannel, null));
      await tester.runAsync(() async {
        entrypoint.value();
        await stopDevFakeStack();
      });
      await tester.pump();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(P2EApp)),
      );
      // A real file-store read must complete in the real async zone; do not
      // bypass the new startup gate or assume fake clock pumping completes IO.
      await tester.runAsync(
        () => container.read(startupSessionRecoveryProvider.future),
      );
      await tester.pumpAndSettle();
      for (var i = 0; i < 9; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(P2EApp), findsOneWidget);
      expect(find.byType(AuthEntryScreen), findsOneWidget);
    });
  }
  for (final language in ['fa', 'en']) {
    for (final brightness in Brightness.values) {
      testWidgets('boots $language $brightness with neutral hooks', (
        tester,
      ) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        var wrapped = false;
        await tester.pumpWidget(
          composeApp(
            config: const AppConfig(environment: AppEnvironment.stage),
            providerOverrides: [
              appLocaleProvider.overrideWithValue(Locale(language)),
            ],
            rootWrapper: (root) {
              wrapped = true;
              return root;
            },
          ),
        );
        await tester.pumpAndSettle();
        final context = tester.element(find.byType(Text).first);
        expect(wrapped, isTrue);
        expect(Theme.of(context).brightness, Brightness.dark);
        expect(
          Directionality.of(context),
          language == 'fa' ? TextDirection.rtl : TextDirection.ltr,
        );
        expect(
          find.text(AppLocalizations.of(context).authTitle),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
