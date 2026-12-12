import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../../features/auth/auth_data.dart';
import '../../features/missions/missions_data.dart';
import '../../features/notifications/notifications_data.dart';
import '../../features/shop/shop_data.dart';
import 'dev_games_server.dart';
import 'dev_game_reviews.dart';

/// D-150: the development fake stack bound inside the app process, so a
/// standalone build works without host processes or `adb reverse`. Only the
/// compile-time fake gate in bootstrap reaches these binders; remote builds
/// tree-shake them. The injected asset loader keeps this file free of Flutter
/// imports so tests can serve fixtures without a binding.

typedef DevAssetLoader = Future<ByteData?> Function(String key);

const _mediaRoots = {
  'missions': 'assets/images/missions/',
  'profile': 'assets/images/profile/',
  'home': 'docs/snapshots/2026-10-24_home/assets/',
  'games': 'docs/snapshots/2026-10-25_game-details/assets/',
  'shop': 'assets/images/shop/figma/',
};

final _assetName = RegExp(r'^[a-z0-9_]+\.(png|jpg|svg)$');
final _gameId = RegExp(r'^[a-z0-9_]+$');

/// OTP/account fake plus the `/v1/games/{id}` catalog, mirroring
/// tool/fake_backend/server.dart and game_catalog.dart behavior.
Future<HttpServer> bindDevApiServer({
  required DevAssetLoader loadAsset,
  required String mediaBase,
  int port = DevOtpApi.port,
}) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  server.listen((request) async {
    final segments = request.uri.pathSegments;
    if (isDevGamesPageRequest(request.uri)) {
      await serveDevGamesPage(request, (asset) async {
        final data = await loadAsset(asset);
        return data == null ? null : utf8.decode(Uint8List.sublistView(data));
      }, mediaBase);
      return;
    }
    if (segments.length == 4 &&
        segments[0] == 'v1' &&
        segments[1] == 'games' &&
        segments[3] == 'package.apk' &&
        _gameId.hasMatch(segments[2])) {
      await _servePackage(request, loadAsset, segments[2]);
      return;
    }
    if (segments.length == 3 &&
        segments[0] == 'v1' &&
        segments[1] == 'games' &&
        _gameId.hasMatch(segments[2])) {
      await serveDevGameDetails(request, loadAsset, segments[2], mediaBase);
      return;
    }
    final body = await utf8.decoder.bind(request).join();
    if (request.uri.path.startsWith('/v1/notifications')) {
      final session = _sessionToken(request);
      final identity = session == null
          ? null
          : DevOtpApi.identityForSession(session);
      final response = await DevNotificationsApi.handle(
        method: request.method,
        path: request.uri.path,
        query: request.uri.queryParameters,
        body: body,
        accountKey: identity?['id'],
      );
      request.response.statusCode = response.status;
      request.response.headers.contentType = ContentType.json;
      request.response.write(response.body);
      await request.response.close();
      return;
    }
    if (request.uri.path.startsWith('/v1/missions')) {
      final account = _sessionToken(request);
      final identity = account == null
          ? null
          : DevOtpApi.identityForSession(account);
      final response = await DevMissionsApi.handle(
        MissionsApiRequest(
          method: request.method,
          path: request.uri.path,
          query: request.uri.queryParameters,
          headers: _missionHeaders(request),
          body: body,
          mediaBase: mediaBase.replaceAll(RegExp(r'/+$'), ''),
          accountKey: identity?['id'],
          verifiedIdentity:
              identity != null &&
              DevIdentityVerificationApi.verifiedUser(identity['id']!),
          apiBase: request.requestedUri.replace(
            path: '/',
            query: '',
            fragment: '',
          ),
          accountUsername: identity?['username'],
          accountContact: identity?['contact'],
          accountPasswordChangedAt: account == null
              ? null
              : DevOtpApi.passwordChangedAtForSession(account),
        ),
      );
      if (response.revokeSession && account != null) {
        DevOtpApi.revokeSession(account);
      }
      request.response.statusCode = response.status;
      request.response.headers.contentType = ContentType.json;
      response.headers.forEach(request.response.headers.set);
      request.response.write(response.body);
      await request.response.close();
      return;
    }
    if (request.uri.path.startsWith('/v1/shop')) {
      final token = _sessionToken(request);
      final accountId = token == null
          ? null
          : DevOtpApi.identityForSession(token)?['id'];
      final response = DevShopApi.handle(
        ShopApiRequest(
          method: request.method,
          path: request.uri.path,
          query: request.uri.queryParameters,
          mediaBase: mediaBase.replaceAll(RegExp(r'/+$'), ''),
          body: body,
          accountKey: accountId,
          verifiedIdentity:
              accountId != null &&
              DevIdentityVerificationApi.verifiedUser(accountId),
          resolveDeliveryAddress: accountId == null
              ? null
              : (id) => DevMissionsApi.deliveryAddress(accountId, id),
        ),
      );
      request.response.statusCode = response.status;
      request.response.headers.contentType = ContentType.json;
      request.response.write(response.body);
      await request.response.close();
      return;
    }
    final response = DevOtpApi.handle(
      OtpApiRequest(
        method: request.method,
        path: request.uri.path,
        body: body,
        authToken: _sessionToken(request),
        savedAddressCount: DevMissionsApi.savedAddressCount,
      ),
    );
    if (response.deletedAccountId case final deleted?) {
      DevMissionsApi.eraseDeletedAccount(deleted);
      DevNotificationsApi.eraseAccount(deleted);
    }
    request.response.statusCode = response.status;
    response.headers.forEach(request.response.headers.set);
    request.response.headers.contentType = ContentType.json;
    request.response.write(response.body);
    await request.response.close();
  });
  return server;
}

Future<void> _servePackage(
  HttpRequest request,
  DevAssetLoader loadAsset,
  String id,
) async {
  final response = request.response;
  if (request.method != 'GET' && request.method != 'HEAD') {
    response.statusCode = HttpStatus.methodNotAllowed;
    await response.close();
    return;
  }
  final data = await loadAsset('tool/fake_backend/fixtures/games/$id.apk');
  if (data == null) {
    response.statusCode = HttpStatus.notFound;
    await response.close();
    return;
  }
  response.headers
    ..contentType = ContentType('application', 'vnd.android.package-archive')
    ..contentLength = data.lengthInBytes
    ..set(HttpHeaders.cacheControlHeader, 'no-store');
  if (request.method == 'GET') {
    response.add(data.buffer.asUint8List(data.offsetInBytes));
  }
  await response.close();
}

/// In-process details handler, shared by the server and transport-free tests.
Future<void> serveDevGameDetails(
  HttpRequest request,
  DevAssetLoader loadAsset,
  String id,
  String mediaBase,
) async {
  final response = request.response;
  final headers = {
    'content-type': 'application/json; charset=utf-8',
    'content-language': 'en',
    'cache-control': 'no-cache',
  };
  void finish(int status, [String body = '']) {
    response.statusCode = status;
    headers.forEach(response.headers.set);
    if (body.isNotEmpty) response.write(body);
  }

  if (request.method != 'GET') {
    finish(HttpStatus.methodNotAllowed, '{"error":{"code":"method"}}');
    await response.close();
    return;
  }
  final data = await loadAsset('tool/fake_backend/fixtures/games/$id.json');
  if (data == null) {
    finish(HttpStatus.notFound, '{"error":{"code":"game_not_found"}}');
    await response.close();
    return;
  }
  final raw = devGameReviews.mergeDetails(
    id,
    utf8.decode(Uint8List.sublistView(data)),
  );
  final media = mediaBase.replaceAll(RegExp(r'/+$'), '');
  final body = raw.replaceAll('{{media}}', media);
  final etag = '"${_fnv1a64(utf8.encode(body)).toRadixString(16)}"';
  headers['etag'] = etag;
  if (request.headers.value(HttpHeaders.ifNoneMatchHeader) == etag) {
    finish(HttpStatus.notModified);
    await response.close();
    return;
  }
  finish(HttpStatus.ok, body);
  await response.close();
}

/// Development media origin for the sample Home and Game Details artwork,
/// mirroring tool/fake_media/media_server.dart on the same URL contract.
Future<HttpServer> bindDevMediaServer({
  required DevAssetLoader loadAsset,
  int port = 8788,
}) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  server.listen((request) async {
    if (request.uri.path == devGamesReelPath) {
      final data = await loadAsset(devGamesReelAsset);
      await serveDevReel(
        request,
        data == null ? null : Uint8List.sublistView(data),
      );
      return;
    }
    final document = developmentPartnerAppDocument(request.uri.path);
    if (document != null &&
        (request.method == 'GET' || request.method == 'HEAD')) {
      request.response.headers.contentType = ContentType.html;
      if (request.method == 'GET') request.response.write(document);
      await request.response.close();
      return;
    }
    final segments = request.uri.pathSegments;
    final root = segments.length == 2 ? _mediaRoots[segments.first] : null;
    final match = root == null ? null : _assetName.firstMatch(segments.last);
    final data = (root == null || match == null)
        ? null
        : await loadAsset('$root${segments.last}');
    final response = request.response;
    if ((request.method != 'GET' && request.method != 'HEAD') || data == null) {
      response.statusCode = HttpStatus.notFound;
      await response.close();
      return;
    }
    response.headers
      ..contentType = segments.last.endsWith('.svg')
          ? ContentType('image', 'svg+xml')
          : segments.last.endsWith('.png')
          ? ContentType('image', 'png')
          : ContentType('image', 'jpeg')
      ..contentLength = data.lengthInBytes
      ..set(HttpHeaders.cacheControlHeader, 'no-store');
    if (request.method == 'GET') {
      response.add(data.buffer.asUint8List(data.offsetInBytes));
    }
    await response.close();
  });
  return server;
}

Map<String, String> _missionHeaders(HttpRequest request) => {
  for (final name in const [
    'x-mission-fixture',
    'x-mission-read',
    'x-mission-claim',
    'x-mission-outcome',
  ])
    if (request.headers.value(name) != null) name: request.headers.value(name)!,
};

String? _sessionToken(HttpRequest request) => request.cookies
    .where(
      (cookie) =>
          cookie.name == 'AuthToken' &&
          DevOtpApi.isValidSessionToken(cookie.value),
    )
    .firstOrNull
    ?.value;

BigInt _fnv1a64(List<int> bytes) {
  final mask = (BigInt.one << 64) - BigInt.one;
  final prime = BigInt.parse('100000001b3', radix: 16);
  var hash = BigInt.parse('cbf29ce484222325', radix: 16);
  for (final byte in bytes) {
    hash = ((hash ^ BigInt.from(byte)) * prime) & mask;
  }
  return hash;
}
