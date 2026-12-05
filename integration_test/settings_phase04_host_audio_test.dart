import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/app/platform/game_audio_support.dart';
import 'package:mygame_p2e/features/games/src/stage/game_bridge_controller.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/preferences/device_audio_preferences.dart';
import 'package:mygame_p2e/shared/preferences/device_audio_processing.dart';
import 'package:mygame_p2e/shared/preferences/device_game_audio.dart';
import 'package:p2e_design_system/design_system.dart';

String _probe({required bool child, required int childPort}) =>
    '''
<!doctype html><html><body style="margin:0;height:100vh;background:#111;color:white">
${child ? '' : '<iframe allow="autoplay" src="http://127.0.0.1:$childPort/child"></iframe>'}
<script>
// Deliberately no MyGameAudio SDK. Only ordinary browser audio APIs.
const sample = new Audio('/tone.wav'); sample.loop = true; sample.volume = 0.5;
sample.play().catch(() => {});
const ctx = new AudioContext();
const oscillator = ctx.createOscillator(); oscillator.frequency.value = 220;
const gain = ctx.createGain(); gain.gain.value = 0.02;
oscillator.connect(gain); gain.connect(ctx.destination); oscillator.start();
ctx.resume().catch(() => {});
document.addEventListener('pointerdown', () => { ctx.resume(); sample.play(); });
const childStates = new Map();
let lateFrame = false;
window.addEventListener('message', e => {
  if (e.data?.type === 'host-audio-probe') childStates.set(e.source, e.data);
});
setInterval(() => {
  const host = window.__mygameAudioHost;
  if (!host) return;
  const state = host.inspect();
  // Changing the game's own volume must remain relative to host Master.
  if (state.master === 25) sample.volume = 0.7;
  const base = state.master === 25 ? 0.7 : 0.5;
  if (state.master !== 25) sample.volume = 0.5;
  const actual = host.inspect();
  if (${child ? 'false' : 'true'} && actual.master === 0 && !lateFrame) {
    lateFrame = true;
    const frame = document.createElement('iframe');
    frame.allow = 'autoplay'; frame.src = 'http://127.0.0.1:$childPort/late-child';
    document.body.appendChild(frame);
  }
  const near = (a,b) => Math.abs(a-b) < 0.0001;
  const ok = actual.volumes.length === 1 && actual.gains.length === 1 &&
    near(actual.volumes[0], base * actual.master / 100) &&
    near(actual.gains[0], actual.master / 100) &&
    actual.muted[0] === (actual.master === 0) &&
    actual.channelCounts[0] === (actual.mono ? 1 : 2) &&
    actual.channelModes[0] === (actual.mono ? 'explicit' : 'max');
  if (${child ? 'true' : 'false'}) {
    parent.postMessage({type:'host-audio-probe',master:actual.master,mono:actual.mono,ok}, '*');
  } else if (ok && childStates.size === window.frames.length &&
      Array.from(childStates.values()).every(state => state.ok && state.master === actual.master && state.mono === actual.mono) &&
      window.flutter_inappwebview?.callHandler) {
    window.flutter_inappwebview.callHandler('onScore', 1000 + actual.master + (actual.mono ? 200 : 0));
  }
}, 80);
</script></body></html>
''';

class _SeededGameAudioStore implements GameAudioStore {
  GameAudioOverrides saved = {
    'sdk-free-audio': GameAudioMultipliers.fromValues({AudioVolume.master: 50}),
  };
  @override
  Future<GameAudioOverrides> read() async => saved;
  @override
  Future<void> write(GameAudioOverrides value) async => saved = value;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Host Master controls SDK-free Web Audio/media and cross-origin child',
    (tester) async {
      debugPrint('PER_GAME_NATIVE fixture assets');
      final wave = await rootBundle.load('assets/audio/menu_click.wav');
      debugPrint('PER_GAME_NATIVE fixture servers');
      final child = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => child.close(force: true));
      addTearDown(() => server.close(force: true));
      void serve(HttpServer host, bool isChild) {
        host.listen((request) async {
          // The fixture explicitly permits the cross-origin frame it serves.
          request.response.headers.removeAll('x-frame-options');
          if (request.uri.path == '/tone.wav') {
            request.response.headers.contentType = ContentType('audio', 'wav');
            request.response.add(
              wave.buffer.asUint8List(wave.offsetInBytes, wave.lengthInBytes),
            );
          } else {
            request.response.headers.contentType = ContentType.html;
            request.response.write(
              _probe(child: isChild, childPort: child.port),
            );
          }
          await request.response.close();
        });
      }

      serve(child, true);
      serve(server, false);
      debugPrint('PER_GAME_NATIVE document-start capability');
      expect(await supportsGameAudioDocumentStart(), isTrue);
      debugPrint('PER_GAME_NATIVE create providers');
      final container = ProviderContainer(
        overrides: [
          deviceGameAudioStoreProvider.overrideWithValue(
            _SeededGameAudioStore(),
          ),
          gameAudioDocumentStartProvider.overrideWith(
            (_) => supportsGameAudioDocumentStart(),
          ),
        ],
      );
      addTearDown(container.dispose);
      final gameAudio = container.read(
        deviceGameAudioOverridesProvider.notifier,
      );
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
      debugPrint('PER_GAME_NATIVE open stage');
      unawaited(
        Html5GameStage.open(
          navigator.currentContext!,
          gameId: 'sdk-free-audio',
          url: Uri.parse('http://127.0.0.1:${server.port}/'),
          gameName: 'Host audio verification',
        ),
      );
      Future<void> awaitMaster(int value, {bool mono = false}) async {
        debugPrint('PER_GAME_NATIVE wait master=$value mono=$mono');
        for (var i = 0; i < 200; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          if (container.read(gameBridgeProvider).score ==
              1000 + value + (mono ? 200 : 0)) {
            return;
          }
        }
        fail('SDK-free main and child audio did not confirm Master $value');
      }

      await awaitMaster(40);
      // Updating a different game must leave this live native graph unchanged.
      await gameAudio.set(
        'unrelated-game',
        GameAudioMultipliers.fromValues({AudioVolume.master: 0}),
      );
      await awaitMaster(40);
      await gameAudio.set(
        'sdk-free-audio',
        GameAudioMultipliers.fromValues({AudioVolume.master: 25}),
      );
      await awaitMaster(20);
      await gameAudio.set('sdk-free-audio', null);
      await awaitMaster(80);
      final levels = container.read(deviceAudioLevelsProvider.notifier);
      await levels.setLevel(AudioVolume.master, 0);
      await awaitMaster(0);
      await gameAudio.set(
        'sdk-free-audio',
        GameAudioMultipliers.fromValues({AudioVolume.master: 50}),
      );
      await awaitMaster(0);
      await gameAudio.reset();
      await awaitMaster(0);
      await levels.setLevel(AudioVolume.master, 25);
      await awaitMaster(25);
      await levels.reset();
      await awaitMaster(80);
      final processing = container.read(deviceAudioProcessingProvider.notifier);
      await processing.setMono(true);
      await awaitMaster(80, mono: true);
      await processing.setSpatial(true);
      await awaitMaster(80);
      expect(container.read(gameBridgeProvider).loadFailed, isFalse);
      debugPrint(
        'SDK-free Web Audio + HTMLMediaElement + cross-origin and late child frames confirmed Master 80, 0, 25 and restored 80',
      );
      await container.read(activeGameSessionsProvider).endAll();
      await tester.pumpAndSettle();
      expect(find.byType(Html5GameStage), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
