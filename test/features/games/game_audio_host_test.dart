import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/games/src/stage/game_audio_host.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  testWidgets(
    'Unreliable browser never starts unmanaged game audio and Retry rechecks',
    (tester) async {
      var checks = 0;
      final recheck = Completer<bool>();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            gameAudioDocumentStartProvider.overrideWith((_) async {
              checks++;
              return checks == 1 ? false : recheck.future;
            }),
          ],
          child: MaterialApp(
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: UiIdentityScope(
              routeName: 'audio.unsupported-test',
              child: Html5GameStage(
                gameId: 'unsupported',
                url: Uri.parse('https://game.example/'),
                gameName: 'Game',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(checks, 1);
      expect(find.byType(InAppWebView), findsNothing);
      final retry = find.byWidgetPredicate(
        (w) => w is AppButton && w.elementId == 'stage.retry',
      );
      expect(retry, findsOneWidget);
      await tester.tap(retry);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(checks, 2);
      expect(retry, findsNothing);
      expect(find.byType(InAppWebView), findsNothing);
      recheck.complete(false);
      await tester.pumpAndSettle();
      expect(retry, findsOneWidget);
      expect(find.byType(InAppWebView), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  test('host contract validates levels and rejects mismatched acknowledgement', () async {
    expect(() => GameAudioHost.install(-1), throwsRangeError);
    expect(() => GameAudioHost.install(101), throwsRangeError);
    expect(GameAudioHost.install(0), contains('const initialMaster = 0'));
    final result = await GameAudioHost.apply(25, (script) async {
      expect(script, contains('setMaster(25)'));
      return '{"version":1,"master":25,"mono":false,"background":false,"media":2,"contexts":1}';
    });
    expect(result?['master'], 25);
    for (final response in [
      null,
      'invalid',
      '{"version":1,"master":80,"media":0,"contexts":0}',
      '{"version":2,"master":25,"media":0,"contexts":0}',
    ]) {
      expect(await GameAudioHost.apply(25, (_) async => response), isNull);
    }
  });
}
