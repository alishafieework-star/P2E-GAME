import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/dev_games_server.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';

import '../../../tool/fake_backend/games_page.dart';

class _Headers implements HttpHeaders {
  final values = <String, String>{};

  @override
  int contentLength = -1;

  @override
  set contentType(ContentType? value) {}

  @override
  String? value(String name) => values[name.toLowerCase()];

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {
    values[name.toLowerCase()] = value.toString();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Response implements HttpResponse {
  final data = StringBuffer();
  final bytes = <int>[];

  @override
  final headers = _Headers();

  @override
  int statusCode = 200;
  @override
  int contentLength = -1;

  @override
  void add(List<int> data) => bytes.addAll(data);

  @override
  void write(Object? value) => data.write(value);

  @override
  Future<void> close() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Request extends Stream<Uint8List> implements HttpRequest {
  _Request(this.uri, this.cookies, this.body)
    : method = body == null ? 'GET' : 'POST';

  @override
  final Uri uri;
  @override
  final List<Cookie> cookies;
  final Map<String, Object?>? body;
  @override
  final String method;
  @override
  final _Response response = _Response();
  @override
  final headers = _Headers();

  @override
  StreamSubscription<Uint8List> listen(
    void Function(Uint8List)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) =>
      Stream<Uint8List>.value(Uint8List.fromList(utf8.encode(jsonEncode(body))))
          .listen(
            onData,
            onError: onError,
            onDone: onDone,
            cancelOnError: cancelOnError,
          );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('embedded details ETag follows the delivered media origin', () async {
    Future<ByteData?> asset(String key) async => ByteData.sublistView(
      Uint8List.fromList(
        utf8.encode('{"id":"chess","image":"{{media}}/home/chess.jpg"}'),
      ),
    );
    final first = _Request(Uri.parse('/v1/games/chess'), [], null);
    await serveDevGameDetails(first, asset, 'chess', 'http://127.0.0.1:8788');
    final tag = first.response.headers.value('etag')!;
    final same = _Request(Uri.parse('/v1/games/chess'), [], null);
    same.headers.set('if-none-match', tag);
    await serveDevGameDetails(same, asset, 'chess', 'http://127.0.0.1:8788/');
    expect(same.response.statusCode, 304);
    final moved = _Request(Uri.parse('/v1/games/chess'), [], null);
    moved.headers.set('if-none-match', tag);
    await serveDevGameDetails(moved, asset, 'chess', 'http://10.0.2.2:8788');
    expect(moved.response.statusCode, 200);
    expect(moved.response.headers.value('etag'), isNot(tag));
    expect(
      moved.response.data.toString(),
      contains('http://10.0.2.2:8788/home/chess.jpg'),
    );
  });

  test('embedded development server loads catalog assets and serves Reel byte ranges', () async {
    final catalog = _Request(Uri.parse('/v1/games/catalog'), [], null);
    expect(isDevGamesPageRequest(catalog.uri), true);
    expect(isDevGamesPageRequest(Uri.parse('/v1/games/chess')), false);
    await serveDevGamesPage(catalog, (asset) async {
      final file = File(asset);
      return await file.exists() ? file.readAsString() : null;
    }, 'http://127.0.0.1:8788');
    expect(catalog.response.statusCode, 200);
    final payload = jsonDecode(catalog.response.data.toString()) as Map;
    expect((payload['modules'] as List).length, 10);
    expect(
      (payload['reels'] as List).first['media'],
      'http://127.0.0.1:8788$devGamesReelPath',
    );

    final bytes = await File(devGamesReelAsset).readAsBytes();
    final media = _Request(Uri.parse(devGamesReelPath), [], null);
    media.headers.set('range', 'bytes=4-7');
    await serveDevReel(media, bytes);
    expect(media.response.statusCode, 206);
    expect(
      media.response.headers.value('content-range'),
      'bytes 4-7/${bytes.length}',
    );
    expect(ascii.decode(media.response.bytes), 'ftyp');
    final suffix = _Request(Uri.parse(devGamesReelPath), [], null);
    suffix.headers.set('range', 'bytes=-8');
    await serveDevReel(suffix, bytes);
    expect(suffix.response.bytes, bytes.sublist(bytes.length - 8));
  });
  test(
    'server accounts isolate bookmarks, saved reels and perk eligibility',
    () async {
      Cookie login(String phone) {
        final response = DevOtpApi.handle(
          OtpApiRequest(
            method: 'POST',
            path: '/auth/phone/password',
            body: jsonEncode({
              'phone': phone,
              'password': DevOtpApi.phonePassword,
            }),
          ),
        );
        expect(response.status, 200);
        return Cookie.fromSetCookieValue(response.headers['set-cookie']!);
      }

      final alice = login('+989120001231');
      final bob = login('+989120001232');
      Future<({int status, List<Object?> ids})> send(
        Cookie? cookie,
        String group, {
        String? id,
        bool enabled = true,
      }) async {
        final request = _Request(Uri.parse('/v1/games/account/$group'), [
          ?cookie,
        ], id == null ? null : {'id': id, 'enabled': enabled});
        await serveGamesPage(
          request,
          Directory('tool/fake_backend/fixtures/games'),
          'http://127.0.0.1:8788',
        );
        final response = request.response;
        final raw = response.data.toString();
        return (
          status: response.statusCode,
          ids: raw.isEmpty
              ? []
              : (jsonDecode(raw) as Map)['ids'] as List<Object?>,
        );
      }

      expect((await send(null, 'bookmarks')).status, 401);
      expect((await send(alice, 'bookmarks', id: 'missing')).status, 400);
      expect((await send(alice, 'bookmarks', id: 'chess')).ids, ['chess']);
      expect((await send(alice, 'saved-reels', id: 'sifu_combo')).ids, [
        'sifu_combo',
      ]);
      expect((await send(alice, 'following', id: 'supercell')).ids, [
        'supercell',
      ]);
      expect((await send(alice, 'perks')).ids, ['supercell']);
      expect((await send(bob, 'bookmarks')).ids, []);
      expect((await send(bob, 'saved-reels')).ids, []);
      expect((await send(bob, 'perks')).ids, []);
      expect((await send(null, 'download-preferences')).status, 401);
      expect((await send(alice, 'download-preferences')).ids, []);
      expect(
        (await send(alice, 'download-preferences', id: 'auto_update_wifi')).ids,
        ['auto_update_wifi'],
      );
      expect((await send(alice, 'download-preferences')).ids, [
        'auto_update_wifi',
      ]);
      expect((await send(bob, 'download-preferences')).ids, []);
      expect(
        (await send(
          alice,
          'download-preferences',
          id: 'auto_update_wifi',
          enabled: false,
        )).ids,
        [],
      );
      expect(
        (await send(alice, 'download-preferences', id: 'unknown')).status,
        400,
      );
      DevOtpApi.revokeSession(alice.value);
      expect((await send(alice, 'bookmarks')).status, 401);
      expect((await send(login('+989120001231'), 'bookmarks')).ids, ['chess']);
    },
  );
}
