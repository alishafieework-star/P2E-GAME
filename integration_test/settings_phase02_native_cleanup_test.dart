import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/platform/webview_data_cleanup.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/games/src/stage/game_bridge_controller.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

/// Device-only probe. Real native WebViews/cookies/storage and the actual Stage
/// shutdown hook are used; there are no plugin or HTTP-client replacements.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const runId = String.fromEnvironment(
    'SETTINGS_NATIVE_WEBVIEW_RUN',
    defaultValue: 'manual',
  );
  testWidgets(
    'real Stage teardown removes native cookie and localStorage before another account game',
    (tester) async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        final first = request.uri.path == '/first';
        request.response.headers.contentType = ContentType.html;
        request.response.write('''<!doctype html><html><body>
<script>
${first ? 'localStorage.setItem("settings-private", "first-account"); document.cookie="settings_session=first-account; path=/";' : ''}
function report() {
  var localPresent = localStorage.getItem("settings-private") !== null;
  var cookiePresent = document.cookie.indexOf("settings_session=") !== -1;
  var score = ${first ? '(localStorage.getItem("settings-private") === "first-account" && document.cookie.indexOf("settings_session=first-account") !== -1 ? 101 : 199)' : '(localPresent && cookiePresent ? 201 : (!localPresent && !cookiePresent ? 202 : 203))'};
  window.flutter_inappwebview.callHandler('onScore', score);
}
if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) report();
else window.addEventListener('flutterInAppWebViewPlatformReady', report);
</script></body></html>''');
        await request.response.close();
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final bridge = container.listen(gameBridgeProvider, (_, _) {});
      addTearDown(bridge.close);
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            navigatorKey: navigator,
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: SizedBox.expand()),
          ),
        ),
      );
      final base = Uri.parse('http://127.0.0.1:${server.port}');
      debugPrint('SETTINGS_NATIVE_WEBVIEW_STARTED_$runId');
      Future<void> open(String path, int expectedScore) async {
        unawaited(
          Html5GameStage.open(
            navigator.currentContext!,
            gameId: 'settings-native-probe',
            url: base.resolve(path),
            gameName: 'Device cleanup probe',
          ),
        );
        for (var attempts = 0; attempts < 300; attempts++) {
          await tester.pump(const Duration(milliseconds: 100));
          final score = container.read(gameBridgeProvider).score;
          if (score == expectedScore) return;
          if (score == 199) {
            fail('Native storage seed did not read back');
          }
          if (score == 203) {
            fail('Native stores differ: only one private store remains');
          }
          if (score == 201) {
            fail('Previous account data remains in native WebView');
          }
        }
        fail('Native WebView did not report its storage state');
      }

      await open('/first', 101);
      debugPrint('SETTINGS_NATIVE_WEBVIEW_SEEDED_$runId');
      expect(
        (await CookieManager.instance().getCookies(url: WebUri.uri(base)))
            .any((cookie) => cookie.name == 'settings_session'),
        isTrue,
      );
      await container.read(activeGameSessionsProvider).endAll();
      await tester.pumpAndSettle();
      expect(find.byType(Html5GameStage), findsNothing);
      // Negative control: the same-origin next native Stage must still read
      // the fixture without cleanup. Closing a route alone is insufficient.
      await open('/second', 201);
      await container.read(activeGameSessionsProvider).endAll();
      await tester.pumpAndSettle();
      expect(find.byType(Html5GameStage), findsNothing);
      debugPrint('SETTINGS_NATIVE_WEBVIEW_NEGATIVE_CONTROL_$runId');
      await const NativeWebViewDataCleanup().clear();
      expect(
        (await CookieManager.instance().getCookies(url: WebUri.uri(base)))
            .any((cookie) => cookie.name == 'settings_session'),
        isFalse,
      );
      await open('/second', 202);
      await container.read(activeGameSessionsProvider).endAll();
      await tester.pumpAndSettle();
      expect(find.byType(Html5GameStage), findsNothing);
      debugPrint(
        'SETTINGS_NATIVE_WEBVIEW_RESULT_$runId:${jsonEncode({
          'realNativeStageUsed': true,
          'loopbackHttpUsed': true,
          'firstCookieAndStorageSeeded': true,
          'nativeSeedReadBackVerified': true,
          'negativeControlWithoutCleanupVerified': true,
          'negativeControlBothStoresRetained': true,
          'gameEndedBeforeCleanup': true,
          'nativeCookieRemoved': true,
          'nextStageLocalStorageAndCookieAbsent': true,
          'testedStores': ['cookie', 'localStorage'],
          'accountSwitcherUiExercised': false,
          'processRestartRecoveryVerified': false,
          'iosVerified': false,
        })}',
      );
    },
  );
}
