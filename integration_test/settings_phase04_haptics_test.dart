import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/platform/app_haptics_adapter.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/games/src/stage/game_bridge_controller.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/platform/app_haptics.dart';
import 'package:mygame_p2e/shared/preferences/device_haptic_preferences.dart';
import 'package:p2e_design_system/design_system.dart';

final class _NativeHaptics implements AppHapticPort {
  final completed = <HapticStrength>[];

  @override
  Future<void> impact(HapticStrength strength) async {
    await const SystemAppHapticPort().impact(strength);
    completed.add(strength);
    debugPrint('Native impact request completed: ${strength.name}');
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'native impact requests obey app, text-edit and real HTML5 gates',
    (tester) async {
      final port = _NativeHaptics();
      final container = ProviderContainer(
        overrides: [appHapticPortProvider.overrideWithValue(port)],
      );
      addTearDown(container.dispose);
      await container.read(deviceHapticSettingsProvider.future);
      final settings = container.read(deviceHapticSettingsProvider.notifier);
      final navigator = GlobalKey<NavigatorState>();
      var activated = 0;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            navigatorKey: navigator,
            theme: container.read(appDarkThemeProvider),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: UiIdentityScope(
              routeName: 'settings.haptic-probe',
              child: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: 320,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppButton(
                          elementId: 'haptic.probe.action',
                          label: 'Action',
                          onPressed: () => activated++,
                        ),
                        const AppTextField(
                          elementId: 'haptic.probe.text',
                          label: 'Text',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      for (final strength in HapticStrength.values) {
        await settings.setSettings(strength: strength);
        await tester.tap(find.byType(AppButton));
        await tester.pumpAndSettle();
        expect(port.completed.last, strength);
      }
      expect(activated, 3);
      await settings.setSettings(vibration: false);
      final beforeOff = port.completed.length;
      await tester.tap(find.byType(AppButton));
      await tester.pumpAndSettle();
      expect(port.completed, hasLength(beforeOff));
      expect(activated, 4);
      await settings.setSettings(vibration: true, keyboard: true);
      await tester.tap(find.byType(AppTextField));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'probe');
      await tester.pumpAndSettle();
      expect(port.completed.length, beforeOff + 1);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        request.response.headers.contentType = ContentType.html;
        request.response.write('''<!doctype html><html><body><script>
async function probe() {
  await window.flutter_inappwebview.callHandler('onHaptic', {version:1,event:'impact'});
  window.flutter_inappwebview.callHandler('onScore', 101);
}
if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) probe();
else window.addEventListener('flutterInAppWebViewPlatformReady', probe);
</script></body></html>''');
        await request.response.close();
      });
      Future<void> openProbe() async {
        unawaited(
          Html5GameStage.open(
            navigator.currentContext!,
            gameId: 'haptic-native-probe',
            url: Uri.parse('http://127.0.0.1:${server.port}/'),
            gameName: 'Haptic verification',
          ),
        );
        for (var attempts = 0; attempts < 200; attempts++) {
          await tester.pump(const Duration(milliseconds: 100));
          if (container.read(gameBridgeProvider).score == 101) return;
        }
        fail('Real WebView did not complete its haptic request');
      }

      final beforeGame = port.completed.length;
      await openProbe();
      expect(port.completed.length, beforeGame + 1);
      await container.read(activeGameSessionsProvider).endAll();
      await tester.pumpAndSettle();
      await settings.setSettings(game: false);
      await openProbe();
      expect(port.completed.length, beforeGame + 1);
      await container.read(activeGameSessionsProvider).endAll();
      await tester.pumpAndSettle();
    },
  );
}
