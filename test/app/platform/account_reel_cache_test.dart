import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/account_reel_cache.dart';
import 'package:mygame_p2e/app/platform/bounded_account_cache.dart';
import 'package:mygame_p2e/core/storage/account_json_store.dart';
import 'package:mygame_p2e/core/storage/file_json_store.dart';
import 'package:mygame_p2e/core/time/clock.dart';
import 'package:mygame_p2e/shared/platform/managed_cache.dart';

class _LiveHttp extends HttpOverrides {}

class _Clock implements Clock {
  DateTime value = DateTime.now();
  @override
  DateTime now() => value;
}

void main() {
  const category = ManagedCacheCategory.reelsAndVideos;
  const bytes = [0, 0, 0, 8, 102, 116, 121, 112];
  late FileJsonStore disk;
  late HttpServer server;
  late Uri url;
  late _Clock clock;

  setUp(() async {
    final root = await Directory.systemTemp.createTemp('p2e-reel-cache-test-');
    addTearDown(() => root.delete(recursive: true));
    disk = FileJsonStore(Future.value(root));
    clock = _Clock();
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    url = Uri.parse('http://127.0.0.1:${server.port}/test.mp4');
  });

  AccountReelCache owner(String id, {bool Function()? current}) {
    final valid = current ?? () => true;
    final store = BoundedAccountCache(
      MeasuredAccountJsonStore(disk, id),
      current: valid,
    );
    return AccountReelCache(
      store,
      current: valid,
      developmentOrigins: {url.origin},
      clock: clock,
    );
  }

  Future<String?> play(AccountReelCache cache, {bool Function()? active}) =>
      HttpOverrides.runWithHttpOverrides(
        () => cache.prepare(url, active: active ?? () => true),
        _LiveHttp(),
      );

  void respond(HttpResponse response, {String policy = 'max-age=1209600'}) {
    response.headers
      ..contentType = ContentType('video', 'mp4')
      ..contentLength = bytes.length
      ..set(HttpHeaders.cacheControlHeader, policy);
    response.add(bytes);
  }

  test('replays admitted media, measures real disk bytes, and clears just this account', () async {
    var requests = 0;
    server.listen((request) async {
      requests++;
      expect(request.headers.value(HttpHeaders.authorizationHeader), isNull);
      expect(request.cookies, isEmpty);
      respond(request.response);
      await request.response.close();
    });
    final first = owner('first');
    final second = owner('second');
    expect(await first.readRetention(), CacheRetention.week);
    expect(await first.measure().then((data) => data.measuredBytes), 0);
    final loaded = await play(first);
    expect(base64Decode(loaded!), bytes);
    expect(await play(owner('first')), loaded);
    expect(requests, 1);
    expect(await play(second), loaded);
    expect(requests, 2);
    final physical = (await disk.fileInfo((await disk.keys()).first))!.bytes;
    expect((await first.measure()).measuredBytes, physical);
    final cleared = await first.clear({category});
    expect(cleared.complete, isTrue);
    expect(cleared.deletedBytes, physical);
    expect(cleared.after.measuredBytes, 0);
    expect(base64Decode(loaded), bytes);
    expect((await second.measure()).measuredBytes, physical);
    await expectLater(second.retire(canRemove: () => false), throwsStateError);
    expect((await second.measure()).measuredBytes, physical);
    await second.retire(canRemove: () => true);
    expect(await play(second), isNull);
    expect((await second.measure()).measuredBytes, 0);
  });

  test('rejects no-store, unbounded, and expired HTTP responses', () async {
    var requests = 0;
    server.listen((request) async {
      requests++;
      if (requests == 2) {
        request.response.headers.contentType = ContentType('video', 'mp4');
        request.response.headers.set(
          HttpHeaders.cacheControlHeader,
          'max-age=60',
        );
        request.response.add(bytes);
        await request.response.flush();
      } else {
        respond(
          request.response,
          policy: requests == 1 ? 'no-store, max-age=60' : 'max-age=1',
        );
      }
      await request.response.close();
    });
    final cache = owner('first');
    expect(await play(cache), isNull);
    expect(await play(cache), isNull);
    expect((await cache.measure()).measuredBytes, 0);
    expect(await play(cache), isNotNull);
    clock.value = clock.value.add(const Duration(seconds: 2));
    expect(await play(cache), isNotNull);
    expect(requests, 4);
  });

  test('clearing during a request fences late writes and a retired scope gets no bytes', () async {
    var current = true;
    final cache = owner('first', current: () => current);
    final seen = [Completer<void>(), Completer<void>()];
    final release = [Completer<void>(), Completer<void>()];
    var requests = 0;
    server.listen((request) async {
      final index = requests++;
      seen[index].complete();
      await release[index].future;
      respond(request.response);
      await request.response.close();
    });
    final first = play(cache);
    await seen[0].future;
    expect((await cache.clear({category})).complete, isTrue);
    release[0].complete();
    expect(await first, isNotNull);
    expect((await cache.measure()).measuredBytes, 0);
    final second = play(cache);
    await seen[1].future;
    current = false;
    release[1].complete();
    expect(await second, isNull);
    expect(await disk.keys(), isEmpty);
  });

  test(
    'native file age prunes across restarts and retention stays account local',
    () async {
      server.listen((request) async {
        respond(request.response);
        await request.response.close();
      });
      final cache = owner('first');
      final other = owner('second');
      expect(await play(cache), isNotNull);
      expect(await play(other), isNotNull);
      await cache.saveRetention(CacheRetention.month);
      clock.value = clock.value.add(const Duration(days: 8));
      expect(await owner('first').readRetention(), CacheRetention.month);
      expect((await cache.measure()).measuredBytes, greaterThan(0));
      expect((await other.measure()).measuredBytes, 0);
      await cache.saveRetention(CacheRetention.week);
      expect((await cache.measure()).measuredBytes, 0);
    },
  );
}
