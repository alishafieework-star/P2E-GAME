import 'dart:convert';
import 'dart:async';
import 'dart:io';

import 'package:mygame_p2e/core/storage/json_store.dart';
import 'package:mygame_p2e/app/platform/account_managed_cache.dart';
import 'package:mygame_p2e/core/storage/file_json_store.dart';
import 'package:mygame_p2e/shared/platform/managed_cache.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/core/storage/memory_json_store.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/games/games_data.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

void main() {
  test('Storage cleanup excludes old fetches and the next request rebuilds disk cache', () async {
    final directory = await Directory.systemTemp.createTemp('p2e-redownload-');
    addTearDown(() => directory.delete(recursive: true));
    final store = FileJsonStore(Future.value(directory));
    await store.write(
      'game/en/sample',
      jsonEncode({'body': _body, 'etag': 'old'}),
    );
    final pending = _PendingTransport();
    final base = Uri.parse('https://example.test/');
    final old = CachedGameDetailsRepository(
      source: HttpGameDetailsSource(transport: pending, base: base),
      store: store,
    );
    final oldRead = old.details('sample', languageCode: 'en');
    await pending.entered.future;
    final cache = AccountManagedJsonCache(
      store,
      current: () => true,
      beforeClear: old.drainForStorageCleanup,
    );
    expect(
      (await cache.clear({ManagedCacheCategory.cache})).after.measuredBytes,
      0,
    );
    pending.response.complete(const JsonHttpResponse(status: 200, body: _body));
    expect((await oldRead as Failure).error, isA<UnauthorizedFailure>());
    expect(await store.keys(), isEmpty);
    final source = _ScriptedTransport()
      ..enqueue(const JsonHttpResponse(status: 200, body: _body));
    final fresh = CachedGameDetailsRepository(
      source: HttpGameDetailsSource(transport: source, base: base),
      store: store,
    );
    expect(
      await fresh.details('sample', languageCode: 'en'),
      isA<Success<GameDetailsSnapshot>>(),
    );
    expect(source.lastEtag, isNull);
    expect((await cache.measure()).measuredBytes, greaterThan(0));
  });
  test('offline completion after clear cannot return a previously read private cache', () async {
    final store = MemoryJsonStore();
    await store.write(
      'game/en/sample',
      jsonEncode({'body': _body, 'etag': 'old'}),
    );
    final transport = _PendingTransport();
    final repository = CachedGameDetailsRepository(
      source: HttpGameDetailsSource(
        transport: transport,
        base: Uri.parse('https://example.test/'),
      ),
      store: store,
    );
    final read = repository.details('sample', languageCode: 'en');
    await transport.entered.future;
    await repository.clear();
    transport.response.completeError(const OfflineFailure());
    expect((await read as Failure).error, isA<UnauthorizedFailure>());
    expect(await store.keys(), isEmpty);
  });
  test(
    'clear rejects a late old-account response and never saves it',
    () async {
      final store = MemoryJsonStore();
      final transport = _PendingTransport();
      final repository = CachedGameDetailsRepository(
        source: HttpGameDetailsSource(
          transport: transport,
          base: Uri.parse('https://example.test/'),
        ),
        store: store,
      );
      final read = repository.details('sample', languageCode: 'en');
      await transport.entered.future;
      await repository.clear();
      transport.response.complete(
        const JsonHttpResponse(status: 200, body: _body),
      );
      expect((await read as Failure).error, isA<UnauthorizedFailure>());
      expect(await store.keys(), isEmpty);
    },
  );
  test('clear drains an in-flight cache write before deleting, retaining pending records', () async {
    final store = _DelayedStore();
    await store.memory.write('pending/payment-a', 'server-reference');
    final transport = _ScriptedTransport()
      ..enqueue(const JsonHttpResponse(status: 200, body: _body));
    final repository = CachedGameDetailsRepository(
      source: HttpGameDetailsSource(
        transport: transport,
        base: Uri.parse('https://example.test/'),
      ),
      store: store,
    );
    final read = repository.details('sample', languageCode: 'en');
    await store.entered.future;
    var cleared = false;
    final clearing = repository.clear().then((_) => cleared = true);
    await Future<void>.delayed(Duration.zero);
    expect(cleared, isFalse);
    store.release.complete();
    await clearing;
    expect((await read as Failure).error, isA<UnauthorizedFailure>());
    expect(await store.keys(), ['pending/payment-a']);
    expect(await store.read('pending/payment-a'), 'server-reference');
  });
  test('parser rejects a bad version and a missing field', () {
    expect(
      () => parseGameDetails('{"schemaVersion":2}'),
      throwsFormatException,
    );
    expect(() => parseGameDetails('[]'), throwsFormatException);
  });

  test('event actions preserve campaign identifiers and external URLs', () {
    GameEvent parseEvent(Map<String, String> action) {
      final json = jsonDecode(_body) as Map<String, Object?>;
      json['events'] = [
        {
          'id': 'season',
          'title': 'Season',
          'description': 'Season event',
          'banner': json['icon'],
          'rewardPoints': 100,
          'action': action,
        },
      ];
      return parseGameDetails(jsonEncode(json)).events.single;
    }

    final campaign = parseEvent({
      'type': 'campaign',
      'campaignId': 'campaign-1',
    });
    expect(campaign.campaignId, 'campaign-1');
    expect(campaign.url, isNull);
    final external = parseEvent({
      'type': 'external',
      'url': 'https://example.test/event',
    });
    expect(external.url, Uri.parse('https://example.test/event'));
    expect(external.campaignId, isNull);
    expect(
      () => parseEvent({'type': 'campaign', 'campaignId': ''}),
      throwsFormatException,
    );
  });

  test('cache serves fresh data, then 304, then offline', () async {
    final store = MemoryJsonStore();
    final transport = _ScriptedTransport();
    final repository = CachedGameDetailsRepository(
      source: HttpGameDetailsSource(
        transport: transport,
        base: Uri.parse('http://example.test/'),
      ),
      store: store,
    );
    final body = _body;
    transport.enqueue(
      const JsonHttpResponse(
        status: 200,
        body: _body,
        headers: {'etag': '"one"'},
      ),
    );
    final first = await repository.details('sample', languageCode: 'en');
    final loaded = (first as Success<GameDetailsSnapshot>).value;
    expect(loaded.details.name, 'Sample');
    expect(loaded.offline, isFalse);

    transport.enqueue(const JsonHttpResponse(status: 304, body: ''));
    final second = await repository.details('sample', languageCode: 'en');
    expect((second as Success).value.offline, isFalse);
    expect(transport.lastEtag, '"one"');

    transport.fail(const OfflineFailure());
    final third = await repository.details('sample', languageCode: 'en');
    expect((third as Success<GameDetailsSnapshot>).value.offline, isTrue);

    await repository.clear();
    transport.fail(const OfflineFailure());
    final gone = await repository.details('sample', languageCode: 'en');
    expect(gone, isA<Failure<GameDetailsSnapshot>>());
    expect((gone as Failure).error, isA<OfflineFailure>());

    transport.enqueue(const JsonHttpResponse(status: 404, body: ''));
    final missing = await repository.details('sample', languageCode: 'en');
    expect((missing as Failure).error, isA<NotFoundFailure>());
    expect(body, isNotEmpty);
  });
}

class _DelayedStore implements JsonStore {
  final memory = MemoryJsonStore();
  final entered = Completer<void>(), release = Completer<void>();
  @override
  Future<void> write(String key, String value) async {
    entered.complete();
    await release.future;
    await memory.write(key, value);
  }

  @override
  Future<String?> read(String key) => memory.read(key);
  @override
  Future<void> delete(String key) => memory.delete(key);
  @override
  Future<List<String>> keys() => memory.keys();
}

class _PendingTransport implements JsonHttpTransport {
  final entered = Completer<void>();
  final response = Completer<JsonHttpResponse>();
  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) {
    entered.complete();
    return response.future;
  }
}

const _body = '''
{
  "schemaVersion": 1,
  "id": "sample",
  "kind": "downloadable",
  "name": "Sample",
  "icon": {"url": "https://example.test/icon.png", "width": 8, "height": 8, "alt": "icon"},
  "access": "freeToPlay",
  "studio": {
    "id": "studio",
    "name": "Studio",
    "registeredMark": false,
    "tagline": "Tag",
    "logo": {"url": "https://example.test/logo.png", "width": 8, "height": 8, "alt": "logo"},
    "cover": {"url": "https://example.test/cover.jpg", "width": 8, "height": 8, "alt": "cover"}
  },
  "rating": {"average": 0, "count": 0, "distribution": {"1": 0, "2": 0, "3": 0, "4": 0, "5": 0}},
  "downloads": 0,
  "installSizeBytes": 1,
  "install": {"method": "external", "url": "https://example.test/install"},
  "media": [],
  "about": {"description": "Short.", "updatedOn": "2026-11-14", "platforms": []},
  "events": [],
  "reviews": {"aiSummary": null, "total": 0, "items": []},
  "similar": [],
  "moreByStudio": []
}
''';

final class _ScriptedTransport implements JsonHttpTransport {
  final _responses = <JsonHttpResponse>[];
  AppFailure? _failure;
  String? lastEtag;

  void enqueue(JsonHttpResponse response) {
    _failure = null;
    _responses.add(response);
  }

  void fail(AppFailure failure) {
    _responses.clear();
    _failure = failure;
  }

  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) async {
    lastEtag = headers['if-none-match'];
    final failure = _failure;
    if (failure != null) throw failure;
    return _responses.removeAt(0);
  }
}
