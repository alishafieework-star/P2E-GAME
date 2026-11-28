import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/dev_otp_transport.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/shop/shop.dart';
import 'package:mygame_p2e/features/shop/shop_data.dart';

import '../../support/shop_identity_image.dart';

final class _RealHttp extends HttpOverrides {}

void main() {
  test(
    'development sign-in credential is shared with Shop and cleared on logout',
    () async {
      final api = await bindDevApiServer(
        loadAsset: (_) async => null,
        mediaBase: 'http://127.0.0.1:8788',
        port: 0,
      );
      final base = Uri.parse('http://127.0.0.1:${api.port}/');
      final transport = IoJsonTransport(
        client: HttpOverrides.runWithHttpOverrides(HttpClient.new, _RealHttp()),
      );
      addTearDown(() async {
        transport.close();
        await api.close(force: true);
      });
      final shop = HttpShopRepository(transport: transport, base: base);
      final before = await shop.physical(action: ShopPhysicalAction.inventory);
      expect(before, isA<Failure<ShopPhysicalSnapshot>>());
      expect((before as Failure).error, isA<UnauthorizedFailure>());
      final auth = IoDevOtpTransport.shared(transport);
      final signedIn = await auth.post(
        base.resolve('auth/otp/verify'),
        jsonEncode({
          'challengeId': 'dev-challenge-1',
          'code': DevOtpApi.acceptedCode,
        }),
        null,
      );
      expect(signedIn.status, 200);
      final after = await shop.physical(
        action: ShopPhysicalAction.start,
        sku: 'iphone-18-pro',
      );
      expect(after, isA<Success<ShopPhysicalSnapshot>>());
      expect(
        (after as Success<ShopPhysicalSnapshot>).value.step,
        ShopPhysicalStep.identity,
      );
      final uploaded = await shop.uploadIdentityPhoto(
        reference: after.value.reference,
        fileName: 'identity.png',
        bytes: base64Decode(shopIdentityImageBase64),
      );
      expect(uploaded, isA<Success<ShopPhysicalPhoto>>());
      final review = await shop.physical(
        action: ShopPhysicalAction.submitIdentity,
        reference: after.value.reference,
        fields: {
          'name': 'Ali Rezaei',
          'nationalId': '0012345678',
          'birthDate': '1990-01-01',
          'phone': '09123456789',
          'idPhoto': (uploaded as Success<ShopPhysicalPhoto>).value.reference,
        },
      );
      expect(
        (review as Success<ShopPhysicalSnapshot>).value.step,
        ShopPhysicalStep.reviewing,
      );
      await HttpOverrides.runWithHttpOverrides(
        transport.clearSession,
        _RealHttp(),
      );
      final loggedOut = await shop.physical(
        action: ShopPhysicalAction.inventory,
      );
      expect((loggedOut as Failure).error, isA<UnauthorizedFailure>());
    },
  );
}
