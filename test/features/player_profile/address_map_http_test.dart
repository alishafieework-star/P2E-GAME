import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart'
    show AccountOperation;
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/features/shop/shop.dart';
import 'package:mygame_p2e/features/shop/shop_data.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';

import '../../support/shop_identity_image.dart';

class _LiveHttp extends HttpOverrides {}

IoJsonTransport _client() => IoJsonTransport(
  cookies: MemorySessionCookieStore(),
  client: HttpOverrides.runWithHttpOverrides(HttpClient.new, _LiveHttp()),
);

class _PendingTransport implements JsonHttpTransport {
  final reply = Completer<JsonHttpResponse>();
  bool aborted = false;
  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function())? attachAbort,
  }) async {
    attachAbort?.call(() => aborted = true);
    return reply.future;
  }
}

void main() {
  test('Real HTTP Shop resolves only its authenticated saved address and retries without confirming redemption', () async {
    DevOtpApi.debugReset();
    DevMissionsApi.debugReset();
    final server = await bindDevApiServer(
      loadAsset: (_) async => null,
      mediaBase: 'http://127.0.0.1:8788',
      port: 0,
    );
    addTearDown(() => server.close(force: true));
    final base = Uri.parse('http://127.0.0.1:${server.port}/');
    final active = _client(), other = _client(), public = _client();
    addTearDown(active.close);
    addTearDown(other.close);
    addTearDown(public.close);
    for (final (client, phone) in [
      (active, '+989120001111'),
      (other, '+989120002222'),
    ]) {
      expect(
        (await client.send(
          uri: base.resolve('auth/phone/password'),
          method: JsonMethod.post,
          body: {'phone': phone, 'password': DevOtpApi.phonePassword},
        )).status,
        200,
      );
    }
    final account = HttpAccountMenuGateway(active, base);
    await account.load();
    await account.submit(AccountOperation.saveAddress, {
      'requestId': 'shop-saved-address-test',
      'address': {
        'kind': 'other',
        'address': 'Saved test street',
        'plaque': '12',
        'unit': '3',
        'postalCode': '1234567890',
        'isDefault': false,
      },
    });
    final saved = AccountAddress.readList((await account.load())['addresses'])
        .singleWhere((row) => row.lastRequestId == 'shop-saved-address-test');
    Future<ShopPhysicalSnapshot> verified(IoJsonTransport io) async {
      final repository = HttpShopRepository(transport: io, base: base);
      final start = (await repository.physical(
        action: ShopPhysicalAction.start,
        sku: 'iphone-18-pro',
      ) as Success<ShopPhysicalSnapshot>).value;
      final photo = (await repository.uploadIdentityPhoto(
        reference: start.reference,
        fileName: 'identity.png',
        bytes: base64Decode(shopIdentityImageBase64),
      ) as Success<ShopPhysicalPhoto>).value;
      await repository.physical(
        action: ShopPhysicalAction.submitIdentity,
        reference: start.reference,
        fields: {
          'name': 'Test player',
          'nationalId': '1234567890',
          'birthDate': '1990/01/01',
          'phone': '09120001111',
          'idPhoto': photo.reference,
        },
      );
      return (await repository.physical(
        action: ShopPhysicalAction.refreshIdentity,
        reference: start.reference,
      ) as Success<ShopPhysicalSnapshot>).value;
    }

    final first = await verified(active), second = await verified(other);
    final repository = HttpShopRepository(transport: active, base: base),
        otherRepository = HttpShopRepository(transport: other, base: base);
    expect(
      await otherRepository.physical(
        action: ShopPhysicalAction.saveAddress,
        reference: second.reference,
        fields: {'addressId': saved.id},
      ),
      isA<Failure<ShopPhysicalSnapshot>>(),
    );
    expect(
      await repository.physical(
        action: ShopPhysicalAction.saveAddress,
        reference: first.reference,
        fields: {'addressId': saved.id, 'address': 'tampered'},
      ),
      isA<Failure<ShopPhysicalSnapshot>>(),
    );
    final result = (await repository.physical(
      action: ShopPhysicalAction.saveAddress,
      reference: first.reference,
      fields: {'addressId': saved.id},
    ) as Success<ShopPhysicalSnapshot>).value;
    expect(result.step, ShopPhysicalStep.review);
    expect(result.reference, first.reference);
    expect(result.value('addressId'), saved.id);
    expect(result.value('plaque'), '12');
    expect(result.value('unit'), '3');
    expect(result.value('postalCode'), '1234567890');
    expect(result.value('address'), contains('Saved test street'));
    expect(result.value('city'), isEmpty);
    expect(result.value('province'), isEmpty);
    expect(result.value('phone'), '09120001111');
    expect(result.value('balance'), first.value('balance'));
    final retry = (await repository.physical(
      action: ShopPhysicalAction.saveAddress,
      reference: first.reference,
      fields: {'addressId': saved.id},
    ) as Success<ShopPhysicalSnapshot>).value;
    expect(retry.value('addressId'), saved.id);
    expect(retry.value('balance'), result.value('balance'));
    expect(
      await otherRepository.physical(
        action: ShopPhysicalAction.read,
        reference: first.reference,
      ),
      isA<Failure<ShopPhysicalSnapshot>>(),
    );
    expect(
      (await public.send(
        uri: base.resolve('v1/shop/physical'),
        method: JsonMethod.post,
        body: {
          'action': 'saveAddress',
          'reference': first.reference,
          'fields': {'addressId': saved.id},
        },
      )).status,
      401,
    );
  });
  test('Real HTTP map lookup requires authentication and returns only account-bound fixture selections', () async {
    DevOtpApi.debugReset();
    DevMissionsApi.debugReset();
    final server = await bindDevApiServer(
      loadAsset: (_) async => null,
      mediaBase: 'http://127.0.0.1:8788',
      port: 0,
    );
    addTearDown(() => server.close(force: true));
    final base = Uri.parse('http://127.0.0.1:${server.port}/');
    final public = _client(), active = _client(), other = _client();
    addTearDown(public.close);
    addTearDown(active.close);
    addTearDown(other.close);
    final denied = await public.send(
      uri: base.resolve('v1/missions/address-map/search'),
      method: JsonMethod.post,
      body: {'query': 'Sheikh'},
    );
    expect(denied.status, 401);
    for (final (client, phone) in [
      (active, '+989120001111'),
      (other, '+989120002222'),
    ]) {
      final login = await client.send(
        uri: base.resolve('auth/phone/password'),
        method: JsonMethod.post,
        body: {'phone': phone, 'password': DevOtpApi.phonePassword},
      );
      expect(login.status, 200);
    }
    final gateway = HttpDevAddressMapGateway(active, base, () => true),
        second = HttpDevAddressMapGateway(other, base, () => true);
    addTearDown(gateway.dispose);
    addTearDown(second.dispose);
    final found = await gateway.search('Sheikh'),
        otherFound = await second.search('Sheikh');
    expect(found, hasLength(1));
    expect(otherFound, hasLength(1));
    expect(found.single.id, isNot(otherFound.single.id));
    final selected = await gateway.resolve(found.single.coordinate);
    expect(selected?.id, found.single.id);
    expect(await gateway.resolve(const AddressCoordinate(0, 0)), isNull);
    expect(await gateway.search('not-a-known-fixture-place'), isEmpty);
    await expectLater(gateway.search(''), throwsFormatException);
    await expectLater(
      gateway.resolve(const AddressCoordinate(100, 1)),
      throwsFormatException,
    );
    final invalid = await active.send(
      uri: base.resolve('v1/missions/address-map/resolve'),
      method: JsonMethod.post,
      body: {'latitude': 35.756, 'longitude': 51.395, 'unexpected': true},
    );
    expect(invalid.status, 400);
    final account = await HttpAccountMenuGateway(active, base).load();
    expect(
      AddressMapSelection.readList(account['addressSelections']).single.id,
      selected!.id,
    );
  });
  test('Disposing account map gateway aborts pending transport and rejects its late response', () async {
    final transport = _PendingTransport();
    final gateway = HttpDevAddressMapGateway(
      transport,
      Uri.parse('https://mock.test/'),
      () => true,
    );
    final result = gateway.search('street');
    final expectation = expectLater(result, throwsStateError);
    gateway.dispose();
    expect(transport.aborted, isTrue);
    transport.reply.complete(
      const JsonHttpResponse(status: 200, body: '{"results":[]}'),
    );
    await expectation;
    await expectLater(gateway.search('street'), throwsStateError);
  });
}
