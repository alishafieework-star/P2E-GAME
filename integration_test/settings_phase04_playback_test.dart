import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/platform/game_audio_policy_adapter.dart';
import 'package:mygame_p2e/app/platform/game_audio_support.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/platform/game_audio_policy.dart';
import 'package:mygame_p2e/shared/preferences/device_audio_playback.dart';
import 'package:p2e_design_system/design_system.dart';

const _page =
    '''<!doctype html><html><body style="background:#111;height:100vh">
<script>
const ctx = new AudioContext();
const oscillator = ctx.createOscillator();
const gain = ctx.createGain(); gain.gain.value = 0.01;
oscillator.connect(gain); gain.connect(ctx.destination); oscillator.start();
const media = new Audio('/tone.wav'); media.loop = true;
const start = () => { ctx.resume(); media.play().catch(() => {}); };
document.addEventListener('pointerdown', start); start();
function report() {
  const state = window.__mygameAudioHost.inspect();
  fetch('/probe', {method:'POST', keepalive:true, body: JSON.stringify({
    ...state, time:ctx.currentTime, contextState:ctx.state, hidden:document.hidden
  })}).catch(() => {});
}
document.addEventListener('visibilitychange', report);
setInterval(report,100);
</script></body></html>''';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('native ringer and actual background WebView obey playback policy', (
    tester,
  ) async {
    final probes = <Map<String, dynamic>>[];
    final wave = await rootBundle.load('assets/audio/menu_click.wav');
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      if (request.uri.path == '/probe') {
        final payload = jsonDecode(
          await utf8.decoder.bind(request).join(),
        ) as Map<String, dynamic>;
        payload['lifecycle'] = WidgetsBinding.instance.lifecycleState?.name;
        probes.add(payload);
        request.response.statusCode = 204;
      } else if (request.uri.path == '/tone.wav') {
        request.response.headers.contentType = ContentType('audio', 'wav');
        request.response.add(
          wave.buffer.asUint8List(wave.offsetInBytes, wave.lengthInBytes),
        );
      } else {
        request.response.headers.contentType = ContentType.html;
        request.response.write(_page);
      }
      await request.response.close();
    });
    final port = SystemGameAudioPolicyPort();
    expect(
      port.supportsBackground,
      isTrue,
      reason:
          'Android-only native target; iOS background remains unimplemented',
    );
    final container = ProviderContainer(
      overrides: [
        gameAudioPolicyPortProvider.overrideWithValue(port),
        gameAudioDocumentStartProvider.overrideWith(
          (_) => supportsGameAudioDocumentStart(),
        ),
      ],
    );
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
        gameId: 'playback-policy',
        url: Uri.parse('http://127.0.0.1:${server.port}/'),
        gameName: 'Playback verification',
      ),
    );

    Future<Map<String, dynamic>> awaitProbe(
      bool Function(Map<String, dynamic>) predicate,
    ) async {
      for (var i = 0; i < 300; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        final candidates = probes.where(predicate);
        if (candidates.isNotEmpty) return candidates.last;
      }
      fail(
        'Native playback probe did not satisfy policy; last=${probes.isEmpty ? 'none' : probes.last}',
      );
    }

    bool output(Map<String, dynamic> p, int master) =>
        p['effectiveMaster'] == master &&
        (p['gains'] as List).isNotEmpty &&
        (p['gains'] as List).every(
          (v) =>
              (v as num) - master / 100 < 0.0001 &&
              (v - master / 100).abs() < 0.0001,
        ) &&
        (p['muted'] as List).isNotEmpty &&
        (p['muted'] as List).every((v) => v == (master == 0));
    await awaitProbe((p) => output(p, 80));
    await tester.tapAt(tester.getCenter(find.byType(Html5GameStage)));
    await awaitProbe((p) => p['contextState'] == 'running' && output(p, 80));
    probes.clear();
    debugPrint('PLAYBACK_STEP SILENT');
    await awaitProbe((p) => output(p, 0));
    final settings = container.read(deviceAudioPlaybackProvider.notifier);
    probes.clear();
    await settings.setSettings(muteWhenSilent: false);
    await awaitProbe((p) => output(p, 80));
    probes.clear();
    await settings.setSettings(muteWhenSilent: true);
    await awaitProbe((p) => output(p, 0));
    probes.clear();
    debugPrint('PLAYBACK_STEP NORMAL');
    await awaitProbe((p) => output(p, 80));

    probes.clear();
    debugPrint('PLAYBACK_STEP BACKGROUND_OFF');
    // The external helper uses actual Android Home/foreground actions. runAsync
    // keeps this wait independent of frame scheduling while Flutter is hidden.
    await tester.runAsync(() async {
      final deadline = DateTime.now().add(const Duration(seconds: 30));
      while (DateTime.now().isBefore(deadline)) {
        if (probes.any((p) => p['hidden'] == true && output(p, 0)) &&
            WidgetsBinding.instance.lifecycleState ==
                AppLifecycleState.resumed) {
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      fail('Background Off did not provide a hidden zero-output native probe');
    });
    await awaitProbe((p) => p['hidden'] == false && output(p, 80));
    probes.clear();
    await settings.setSettings(background: true);
    await awaitProbe((p) => p['background'] == true && output(p, 80));
    probes.clear();
    debugPrint('PLAYBACK_STEP BACKGROUND_ON');
    await tester.runAsync(() async {
      final deadline = DateTime.now().add(const Duration(seconds: 30));
      while (DateTime.now().isBefore(deadline)) {
        final background = probes
            .where(
              (p) => p['lifecycle'] == 'paused' || p['lifecycle'] == 'hidden',
            )
            .toList();
        if (background.length >= 2 &&
            (background.last['time'] as num) -
                    (background.first['time'] as num) >
                1 &&
            background.every(
              (p) => p['contextState'] == 'running' && output(p, 80),
            ) &&
            WidgetsBinding.instance.lifecycleState ==
                AppLifecycleState.resumed) {
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      fail(
        'Background On did not retain actual running Web Audio and host gain; probes=$probes',
      );
    });
    debugPrint(
      'Native ringer change and real background WebView probes passed; no physical audibility claim',
    );
    await container.read(activeGameSessionsProvider).endAll();
    await tester.pumpAndSettle();
    expect(find.byType(Html5GameStage), findsNothing);
  });
}
