import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/notifications/notifications_data.dart';
import 'package:mygame_p2e/features/shop/shop_data.dart';
import 'package:mygame_p2e/app/platform/dev_games_server.dart'
    show isDevGamesPageRequest;

import 'game_catalog.dart';
import 'games_page.dart';

/// Development OTP process plus game-details fixtures. Not packaged.
Future<void> main() async {
  final server = await HttpServer.bind(
    InternetAddress.loopbackIPv4,
    DevOtpApi.port,
  );
  final fixtures = Directory('tool/fake_backend/fixtures/games');
  final mediaPort =
      int.tryParse(Platform.environment['FAKE_MEDIA_PORT'] ?? '') ?? 8788;
  stdout.writeln('dev-api listening on ${server.port}');
  await for (final request in server) {
    final segments = request.uri.pathSegments;
    if (isDevGamesPageRequest(request.uri)) {
      await serveGamesPage(
        request,
        fixtures,
        mediaBaseForHost(
          request.headers.value(HttpHeaders.hostHeader),
          port: mediaPort,
        ),
      );
      continue;
    }
    if (segments.length == 4 &&
        segments[0] == 'v1' &&
        segments[1] == 'games' &&
        segments[3] == 'package.apk') {
      final apk = File('${fixtures.path}/${segments[2]}.apk');
      stdout.writeln(
        'dev-api ${request.method} ${request.uri.path} ${apk.existsSync() ? 200 : 404}',
      );
      if (!apk.existsSync() || request.method != 'GET') {
        request.response.statusCode = apk.existsSync() ? 405 : 404;
        await request.response.close();
        continue;
      }
      request.response.headers.contentType = ContentType(
        'application',
        'vnd.android.package-archive',
      );
      await request.response.addStream(apk.openRead());
      await request.response.close();
      continue;
    }
    if (request.uri.path.startsWith('/v1/games')) {
      final response = handleGameCatalog(
        CatalogRequest(
          method: request.method,
          path: request.uri.path,
          headers: {
            for (final name in ['if-none-match', 'accept-language'])
              if (request.headers.value(name) != null)
                name: request.headers.value(name)!,
          },
          mediaBase: mediaBaseForHost(
            request.headers.value(HttpHeaders.hostHeader),
            port: mediaPort,
          ),
        ),
        fixtures: fixtures,
      );
      stdout.writeln(
        'dev-api ${request.method} ${request.uri.path} ${response.status}',
      );
      request.response.statusCode = response.status;
      response.headers.forEach(request.response.headers.set);
      if (response.body.isNotEmpty) request.response.write(response.body);
      await request.response.close();
      continue;
    }
    final body = await utf8.decoder.bind(request).join();
    if (request.uri.path.startsWith('/v1/notifications')) {
      final session = request.cookies
          .where(
            (cookie) =>
                cookie.name == 'AuthToken' &&
                DevOtpApi.isValidSessionToken(cookie.value),
          )
          .firstOrNull
          ?.value;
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
      continue;
    }
    if (request.uri.path.startsWith('/v1/missions')) {
      final account = request.cookies
          .where(
            (cookie) =>
                cookie.name == 'AuthToken' &&
                DevOtpApi.isValidSessionToken(cookie.value),
          )
          .firstOrNull
          ?.value;
      final identity = account == null
          ? null
          : DevOtpApi.identityForSession(account);
      final response = await DevMissionsApi.handle(
        MissionsApiRequest(
          method: request.method,
          path: request.uri.path,
          query: request.uri.queryParameters,
          headers: {
            for (final name in const [
              'x-mission-fixture',
              'x-mission-read',
              'x-mission-claim',
              'x-mission-outcome',
            ])
              if (request.headers.value(name) != null)
                name: request.headers.value(name)!,
          },
          body: body,
          mediaBase: mediaBaseForHost(
            request.headers.value(HttpHeaders.hostHeader),
            port: mediaPort,
          ),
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
      stdout.writeln(
        'dev-api ${request.method} ${request.uri.path} ${response.status}',
      );
      request.response.statusCode = response.status;
      request.response.headers.contentType = ContentType.json;
      response.headers.forEach(request.response.headers.set);
      request.response.write(response.body);
      await request.response.close();
      continue;
    }
    if (request.uri.path.startsWith('/v1/shop')) {
      final token = request.cookies
          .where((cookie) => cookie.name == 'AuthToken')
          .firstOrNull
          ?.value;
      final accountId = token == null
          ? null
          : DevOtpApi.identityForSession(token)?['id'];
      final response = DevShopApi.handle(
        ShopApiRequest(
          method: request.method,
          path: request.uri.path,
          query: request.uri.queryParameters,
          accountKey: accountId,
          verifiedIdentity:
              accountId != null &&
              DevIdentityVerificationApi.verifiedUser(accountId),
          resolveDeliveryAddress: accountId == null
              ? null
              : (id) => DevMissionsApi.deliveryAddress(accountId, id),
          mediaBase: mediaBaseForHost(
            request.headers.value(HttpHeaders.hostHeader),
            port: mediaPort,
          ),
          body: body,
        ),
      );
      stdout.writeln(
        'dev-api ${request.method} ${request.uri.path} ${response.status}',
      );
      request.response.statusCode = response.status;
      request.response.headers.contentType = ContentType.json;
      request.response.write(response.body);
      await request.response.close();
      continue;
    }
    final response = DevOtpApi.handle(
      OtpApiRequest(
        method: request.method,
        path: request.uri.path,
        body: body,
        authToken: request.cookies
            .where((cookie) => cookie.name == 'AuthToken')
            .firstOrNull
            ?.value,
        savedAddressCount: DevMissionsApi.savedAddressCount,
      ),
    );
    if (response.deletedAccountId case final deleted?) {
      DevMissionsApi.eraseDeletedAccount(deleted);
      DevNotificationsApi.eraseAccount(deleted);
    }
    stdout.writeln(
      'dev-otp ${request.method} ${request.uri.path} ${response.status}',
    );
    request.response.statusCode = response.status;
    response.headers.forEach(request.response.headers.set);
    request.response.headers.contentType = ContentType.json;
    request.response.write(response.body);
    await request.response.close();
  }
}
