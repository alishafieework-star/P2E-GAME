import 'dart:convert';
import 'dart:io';

import 'package:mygame_p2e/features/auth/src/data/fake/otp_api.dart';
import 'package:mygame_p2e/features/missions/src/data/missions_api.dart';
import 'package:mygame_p2e/features/player_profile/src/data/account_menu_content_codec.dart';
import 'package:mygame_p2e/features/player_profile/src/data/http_account_menu_gateway.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

/// Exercises the existing gateway/common mock handlers over a real loopback
/// socket. This isolated host is not the product platform transport or an app
/// fallback. It does not certify switching, stale-response guards or v2 UI.
Future<void> main() async {
  void check(bool value, String message) {
    if (!value) throw StateError(message);
  }

  DevMissionsApi.debugReset();
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  final base = Uri.parse('http://127.0.0.1:${server.port}/');
  server.listen((request) async {
    final body = await utf8.decoder.bind(request).join();
    if (request.uri.path.startsWith('/auth/')) {
      final result = DevOtpApi.handle(
        OtpApiRequest(
          method: request.method,
          path: request.uri.path,
          body: body,
          authToken: request.cookies
              .where((cookie) => cookie.name == 'AuthToken')
              .firstOrNull
              ?.value,
        ),
      );
      request.response.statusCode = result.status;
      result.headers.forEach(request.response.headers.set);
      request.response.write(result.body);
    } else {
      // Same token-validation boundary as tool/fake_backend/server.dart.
      final token = request.cookies
          .where(
            (cookie) =>
                cookie.name == 'AuthToken' &&
                DevOtpApi.isValidSessionToken(cookie.value),
          )
          .firstOrNull
          ?.value;
      final result = await DevMissionsApi.handle(
        MissionsApiRequest(
          method: request.method,
          path: request.uri.path,
          body: body,
          accountKey: token == null
              ? null
              : DevOtpApi.identityForSession(token)?['id'],
          accountUsername: token == null
              ? null
              : DevOtpApi.identityForSession(token)?['username'],
          accountContact: token == null
              ? null
              : DevOtpApi.identityForSession(token)?['contact'],
        ),
      );
      request.response.statusCode = result.status;
      request.response.write(result.body);
    }
    await request.response.close();
  });

  final first = _ProbeTransport();
  final second = _ProbeTransport();
  final anonymous = _ProbeTransport();
  try {
    final menu = base.resolve('v1/missions/account-menu');
    check(
      (await anonymous.send(uri: menu, method: JsonMethod.get)).status == 401,
      'Anonymous menu read must be rejected',
    );
    anonymous.cookie = Cookie('AuthToken', 'invalid-settings-probe-token');
    check(
      (await anonymous.send(uri: menu, method: JsonMethod.get)).status == 401,
      'Unknown token must be rejected',
    );
    stdout.writeln(
      'PASS: missing and unknown authentication are rejected over HTTP',
    );

    Future<void> authenticate(_ProbeTransport transport, String phone) async {
      final response = await transport.send(
        uri: base.resolve('auth/phone/password'),
        method: JsonMethod.post,
        body: {'phone': phone, 'password': DevOtpApi.phonePassword},
      );
      check(response.status == 200, 'Mock authentication must succeed');
      check(transport.cookie != null, 'Use the server-issued session cookie');
    }

    await authenticate(first, '+989120001111');
    await authenticate(second, '+989130001111');
    final firstGateway = HttpAccountMenuGateway(first, base);
    final secondGateway = HttpAccountMenuGateway(second, base);
    final initialSecond = decodeAccountMenuContent(await secondGateway.load());
    final saved = decodeAccountMenuContent(
      await firstGateway.save({
        'displayName': 'Settings HTTP probe account A',
        'discoverableByUsername': false,
        'online': true,
      }),
    );
    check(
      saved.displayName == 'Settings HTTP probe account A',
      'Read confirmed save',
    );
    check(saved.discoverableByUsername == false, 'Read confirmed preference');
    check(saved.online == true, 'Preserve independent online state');
    final other = decodeAccountMenuContent(await secondGateway.load());
    check(
      other.displayName == initialSecond.displayName,
      'Isolate account names',
    );
    check(
      other.discoverableByUsername == initialSecond.discoverableByUsername,
      'Isolate account preferences',
    );
    stdout.writeln(
      'PASS: gateway reads/writes carry server cookies and isolate accounts',
    );

    DevOtpApi.revokeSession(first.cookie!.value);
    check(
      (await first.send(uri: menu, method: JsonMethod.get)).status == 401,
      'A revoked token cannot use cached authorization',
    );
    check(
      (await second.send(uri: menu, method: JsonMethod.get)).status == 200,
      'Revocation must not revoke another account',
    );
    stdout.writeln(
      'PASS: revocation rejects one session while the other remains usable',
    );
    stdout.writeln(
      'Settings mock HTTP boundary passed; Flutter/UI checks remain separate.',
    );
  } finally {
    for (final transport in [first, second, anonymous]) {
      final token = transport.cookie?.value;
      if (token != null) DevOtpApi.revokeSession(token);
      transport.client.close(force: true);
    }
    await server.close(force: true);
    DevMissionsApi.debugReset();
  }
}

final class _ProbeTransport implements JsonHttpTransport {
  final client = HttpClient();
  Cookie? cookie;

  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) async {
    final request = await client.openUrl(
      method == JsonMethod.get ? 'GET' : 'POST',
      uri,
    );
    attachAbort?.call(() => request.abort());
    headers.forEach(request.headers.set);
    if (cookie != null) request.cookies.add(cookie!);
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
    }
    final response = await request.close().timeout(
      timeout ?? const Duration(seconds: 10),
    );
    for (final received in response.cookies) {
      if (received.name == 'AuthToken') cookie = received;
    }
    return JsonHttpResponse(
      status: response.statusCode,
      body: await utf8.decoder.bind(response).join(),
    );
  }
}
