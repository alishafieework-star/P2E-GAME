import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/preferences/device_audio_preferences.dart';
import 'package:mygame_p2e/shared/preferences/device_audio_processing.dart';
import 'package:mygame_p2e/shared/preferences/device_game_audio.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'real HTML5 stage acknowledges settings and updated mixer gains',
    (tester) async {
      final receipts = <String>[];
      final hostReceipts = <String>[];
      final processingReceipts = <String>[];
      final originalPrint = debugPrint;
      debugPrint = (message, {wrapWidth}) {
        if (message?.startsWith('Game audio applied:') == true) {
          receipts.add(message!);
        }
        if (message?.startsWith('Host game audio applied:') == true) {
          hostReceipts.add(message!);
        }
        if (message?.startsWith('Game audio processing applied:') == true) {
          processingReceipts.add(message!);
        }
        originalPrint(message, wrapWidth: wrapWidth);
      };
      addTearDown(() => debugPrint = originalPrint);
      final container = ProviderContainer();
      addTearDown(container.dispose);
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
      unawaited(
        Html5GameStage.open(
          navigator.currentContext!,
          gameId: 'sample_html5',
          url: Html5GameRegistry.samplePage,
          gameName: 'Settings audio verification',
        ),
      );

      Future<void> awaitReceipt(
        String master,
        String music,
        String effects,
      ) async {
        for (var attempt = 0; attempt < 200; attempt++) {
          await tester.pump(const Duration(milliseconds: 100));
          if (receipts.any(
            (receipt) =>
                receipt.contains(master) &&
                receipt.contains(music) &&
                receipt.contains(effects),
          )) {
            return;
          }
        }
        fail('Native HTML5 stage did not acknowledge mixer values');
      }

      await awaitReceipt('master=100', 'music=60', 'effects=90');
      expect(hostReceipts.any((value) => value.contains('master=80')), isTrue);
      receipts.clear();
      hostReceipts.clear();
      final gameAudio = container.read(
        deviceGameAudioOverridesProvider.notifier,
      );
      await gameAudio.set(
        'sample_html5',
        GameAudioMultipliers.fromValues({
          AudioVolume.master: 50,
          AudioVolume.music: 50,
          AudioVolume.effects: 20,
        }),
      );
      await awaitReceipt('master=100', 'music=30', 'effects=18');
      expect(hostReceipts.any((value) => value.contains('master=40')), isTrue);
      receipts.clear();
      hostReceipts.clear();
      await gameAudio.set('sample_html5', null);
      await awaitReceipt('master=100', 'music=60', 'effects=90');
      await tester.tapAt(tester.getCenter(find.byType(Html5GameStage)));
      await tester.pump(const Duration(milliseconds: 300));
      final settings = container.read(deviceAudioLevelsProvider.notifier);
      await settings.setLevel(AudioVolume.master, 0);
      await settings.setLevel(AudioVolume.music, 25);
      await settings.setLevel(AudioVolume.effects, 30);
      await awaitReceipt('master=100', 'music=25', 'effects=30');
      expect(hostReceipts.any((value) => value.contains('master=0')), isTrue);
      expect(receipts.every((receipt) => !receipt.contains('voice=')), isTrue);
      Future<void> awaitProcessing(bool mono, bool spatial) async {
        for (var i = 0; i < 200; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          if (hostReceipts.any(
                (line) => line.contains(
                  'master=50, mono=$mono, monoContexts=${mono ? 1 : 0}',
                ),
              ) &&
              processingReceipts.any(
                (line) => line.contains('spatial=$spatial'),
              )) {
            return;
          }
        }
        fail('Native audio graph did not confirm processing');
      }

      final processing = container.read(deviceAudioProcessingProvider.notifier);
      await settings.setLevel(AudioVolume.master, 50);
      hostReceipts.clear();
      processingReceipts.clear();
      await processing.setMono(true);
      await awaitProcessing(true, false);
      hostReceipts.clear();
      processingReceipts.clear();
      await processing.setSpatial(true);
      await awaitProcessing(false, true);
      debugPrint(
        'Native Web Audio Mono downmix and game-positioned HRTF Spatial switches confirmed',
      );
      await settings.reset();
      await tester.pump(const Duration(milliseconds: 300));
      await container.read(activeGameSessionsProvider).endAll();
      await tester.pumpAndSettle();
      expect(find.byType(Html5GameStage), findsNothing);
    },
  );
}
