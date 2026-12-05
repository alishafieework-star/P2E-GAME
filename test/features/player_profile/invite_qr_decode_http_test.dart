import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/src/data/account_menu_content_codec.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

import '../../../tool/settings/qr_decode_verifier.dart';

class _RealHttp extends HttpOverrides {}

void main() {
  test('independent decoder reads each authenticated HTTP account QR as its own link', () async {
    DevOtpApi.debugReset();
    DevMissionsApi.debugReset();
    final server = await bindDevApiServer(
      port: 0,
      loadAsset: (_) async => null,
      mediaBase: 'http://127.0.0.1:8788',
    );
    addTearDown(() => server.close(force: true));
    final base = Uri.parse('http://127.0.0.1:${server.port}/');
    final clients = List.generate(
      3,
      (_) => IoJsonTransport(
        cookies: MemorySessionCookieStore(),
        client: HttpOverrides.runWithHttpOverrides(HttpClient.new, _RealHttp()),
      ),
    );
    for (final client in clients) {
      addTearDown(client.close);
    }
    final records = <Map<String, Object?>>[];
    for (final (index, phone) in ['+989120001111', '+989120002222'].indexed) {
      expect(
        (await clients[index].send(
          uri: base.resolve('auth/phone/password'),
          method: JsonMethod.post,
          body: {'phone': phone, 'password': DevOtpApi.phonePassword},
        )).status,
        200,
      );
      final session = HttpDevSessionClient(clients[index], base);
      final identity = await session.current();
      final gateway = HttpAccountMenuGateway(clients[index], base);
      final data = decodeAccountInviteData(await gateway.load());
      final bytes = data.qrPng!;
      final decoded = decodeQrPng(bytes);
      expect(decoded, data.link.toString());
      expect(Uri.parse(decoded).pathSegments.last, data.code);
      expect((await session.current()).id, identity.id);
      records.add({
        'account': index + 1,
        'pngSha256': sha256.convert(bytes).toString(),
        'pngBytes': bytes.length,
        'decodedLink': decoded,
        'matchesAuthenticatedAccountLink': true,
        'matchesAuthenticatedAccountCode': true,
        'serverSessionUnchanged': true,
      });
    }
    expect(records[0]['decodedLink'], isNot(records[1]['decodedLink']));
    expect(records[0]['pngSha256'], isNot(records[1]['pngSha256']));
    expect(
      (await clients.last.send(
        uri: base.resolve('v1/missions/account-menu'),
        method: JsonMethod.get,
      )).status,
      401,
    );
    final output = File(
      'build/product-verification/phase03-independent-qr-http.json',
    );
    await output.parent.create(recursive: true);
    await output.writeAsString(
      '${const JsonEncoder.withIndent('  ').convert({'decoder': 'zxing2 0.2.4', 'encoder': 'backend qr package; no shared decode matrix', 'transport': 'real authenticated loopback HTTP', 'accounts': records, 'unauthenticatedAccountReadStatus': 401, 'cameraVerified': false, 'phaseGate': 'IN_PROGRESS'})}\n',
    );
  });

  test('a valid PNG without QR modules is not accepted as a readable QR', () {
    final blank = image.Image(width: 238, height: 238)
      ..clear(image.ColorRgb8(255, 255, 255));
    expect(() => decodeQrPng(image.encodePng(blank)), throwsException);
  });
}
