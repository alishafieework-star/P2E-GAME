import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/platform/account_reel_cache.dart';
import 'package:mygame_p2e/app/platform/bounded_account_cache.dart';
import 'package:mygame_p2e/app/platform/dev_games_server.dart';
import 'package:mygame_p2e/core/storage/account_json_store.dart';
import 'package:mygame_p2e/core/storage/file_json_store.dart';
import 'package:mygame_p2e/features/games/src/presentation/widgets/games_reel_video.dart';
import 'package:mygame_p2e/shared/platform/managed_cache.dart';
import 'package:path_provider/path_provider.dart';

// The Play button lives at the centre of the real platform player.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Android WebView plays the measured Reel copy offline and survives Clear',
    (tester) async {
      final directory = await (await getTemporaryDirectory()).createTemp(
        'd353-reel-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final disk = FileJsonStore(Future.value(directory));
      final payload = Uint8List.sublistView(
        await rootBundle.load(devGamesReelAsset),
      );
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final uri = Uri.parse('http://127.0.0.1:${server.port}$devGamesReelPath');
      var requests = 0;
      server.listen((request) async {
        requests++;
        await serveDevReel(request, payload);
      });
      final store = BoundedAccountCache(
        MeasuredAccountJsonStore(disk, 'diagnostic'),
        current: () => true,
      );
      final cache = AccountReelCache(
        store,
        current: () => true,
        developmentOrigins: {uri.origin},
      );
      var progress = 0.0;
      var errors = 0;

      Future<void> until(bool Function() condition) async {
        for (var attempt = 0; attempt < 280 && !condition(); attempt++) {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          await tester.pump();
        }
        expect(
          condition(),
          isTrue,
          reason: 'progress=$progress errors=$errors requests=$requests',
        );
      }

      Future<void> openPlayer(String stage) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox.expand(
                child: GamesReelVideo(
                  key: ValueKey(stage),
                  uri: uri,
                  poster: Uri(),
                  caption: 'Fixture video',
                  playLabel: 'Play',
                  cache: cache,
                  onError: () => errors++,
                  onProgress: (value) => progress = value,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await Future<void>.delayed(const Duration(seconds: 2));
        progress = 0;
        debugPrint('D353_READY_$stage');
      }

      await openPlayer('ONLINE');
      expect(requests, 0);
      await tester.tap(find.byType(GamesReelVideo));
      await until(() => progress > 0.02 || errors != 0);
      expect(errors, 0);
      expect(requests, 1);
      final bytes = (await cache.measure()).measuredBytes;
      expect(bytes, greaterThan(payload.length));
      await server.close(force: true);
      await openPlayer('OFFLINE');
      await tester.tap(find.byType(GamesReelVideo));
      await until(() => progress > 0.02 || errors != 0);
      expect(errors, 0);
      final before = progress;
      final result = await cache.clear({ManagedCacheCategory.reelsAndVideos});
      expect(result.complete, isTrue);
      expect(result.deletedBytes, bytes);
      expect(result.after.measuredBytes, 0);
      await until(() => progress > before + 0.02 || errors != 0);
      expect(errors, 0);
      expect(requests, 1);
      final verdict = {
        'originRequests': requests,
        'videoBytes': payload.length,
        'measuredAndRemovedCacheBytes': result.deletedBytes,
        'remainingCacheBytes': result.after.measuredBytes,
        'offlineProgressBeforeClear': before,
        'offlineProgressAfterClear': progress,
      };
      binding.reportData = verdict;
      debugPrint('D353_NATIVE_RESULT ${jsonEncode(verdict)}');
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
