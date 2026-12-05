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
import 'package:mygame_p2e/features/player_profile/src/domain/account_inactivity_policy.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_menu_data.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_inactivity_actions.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

AccountMenuData policy({
  int months = 6,
  List<Object?> options = const [1, 3, 6, 12],
  bool writable = true,
}) => {
  'inactivitySignOutMonths': months,
  'inactivitySignOutPolicy': {
    'variant': 'month_options_v1',
    'allowedMonths': options,
    'writable': writable,
  },
};

class _RealHttp extends HttpOverrides {}

class _Server implements AccountMenuGateway, AccountOperations {
  final data = policy();
  final writes = <AccountMenuData>[];
  int reads = 0;
  bool apply = true, loseResponse = false;
  Completer<void>? pendingWrite, pendingRead;
  @override
  Future<AccountMenuData> load() async {
    reads++;
    if (pendingRead != null) await pendingRead!.future;
    return data;
  }

  @override
  Future<AccountMenuData> save(AccountMenuData values) =>
      throw UnimplementedError();
  @override
  Future<void> submit(
    AccountOperation operation,
    AccountMenuData values,
  ) async {
    expect(operation, AccountOperation.setDeviceInactivity);
    writes.add(values);
    if (pendingWrite != null) await pendingWrite!.future;
    if (apply) data['inactivitySignOutMonths'] = values['months'];
    if (loseResponse) {
      loseResponse = false;
      throw StateError('Lost after commit');
    }
  }
}

void main() {
  test('Supported month values/order are server-owned; malformed or unsupported policy is rejected', () {
    final parsed = AccountInactivityPolicy.read(
      policy(months: 9, options: [9, 2]),
    )!;
    expect(parsed.allowedMonths, [9, 2]);
    expect(parsed.months, 9);
    expect(() => parsed.allowedMonths.add(3), throwsUnsupportedError);
    expect(AccountInactivityPolicy.read({}), isNull);
    expect(
      AccountInactivityPolicy.read(policy(writable: false))!.writable,
      isFalse,
    );
    for (final data in [
      policy(options: []),
      policy(options: [6, 6]),
      policy(options: [6, 0]),
      policy(options: [6, 3.0]),
      policy(options: [6, '3']),
      policy(options: [3]),
      policy(months: 0),
      {
        ...policy(),
        'inactivitySignOutPolicy': {
          'variant': 'future',
          'writable': true,
          'allowedMonths': [6],
        },
      },
      {
        ...policy(),
        'inactivitySignOutPolicy': {
          'variant': 'month_options_v1',
          'writable': true,
          'allowedMonths': [6],
          'url': 'untrusted',
        },
      },
    ]) {
      expect(() => AccountInactivityPolicy.read(data), throwsFormatException);
    }
  });
  test('Committed-but-lost response retries the same assignment and requires readback', () async {
    final server = _Server()..loseResponse = true;
    final actions = InactivityActions(server, server, () => true);
    await expectLater(actions.setMonths(3), throwsStateError);
    expect(server.data['inactivitySignOutMonths'], 3);
    expect(server.reads, 0);
    expect(await actions.setMonths(3), isTrue);
    expect(server.writes, [
      {'months': 3},
      {'months': 3},
    ]);
    expect(server.reads, 1);
  });
  test(
    'An operation receipt alone cannot confirm a different server policy',
    () async {
      final server = _Server()..apply = false;
      await expectLater(
        InactivityActions(server, server, () => true).setMonths(3),
        throwsFormatException,
      );
      expect(server.data['inactivitySignOutMonths'], 6);
    },
  );
  test(
    'Retired scope cannot submit or start a readback after a pending write',
    () async {
      final server = _Server()..pendingWrite = Completer<void>();
      var current = true;
      final actions = InactivityActions(server, server, () => current);
      final result = actions.setMonths(3);
      current = false;
      server.pendingWrite!.complete();
      expect(await result, isFalse);
      expect(server.reads, 0);
      expect(await actions.setMonths(12), isFalse);
      expect(server.writes, hasLength(1));
    },
  );
  test(
    'Account change during readback discards its apparent confirmation',
    () async {
      final server = _Server()..pendingRead = Completer<void>();
      var current = true;
      final result = InactivityActions(
        server,
        server,
        () => current,
      ).setMonths(3);
      await Future<void>.delayed(Duration.zero);
      expect(server.reads, 1);
      current = false;
      server.pendingRead!.complete();
      expect(await result, isFalse);
    },
  );
  test('Real authenticated HTTP validates supported options, rejects injection and isolates accounts', () async {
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
    for (final io in clients) {
      addTearDown(io.close);
    }
    final ids = <String>[];
    for (final (index, phone) in ['+989120001111', '+989120002222'].indexed) {
      expect(
        (await clients[index].send(
          uri: base.resolve('auth/phone/password'),
          method: JsonMethod.post,
          body: {'phone': phone, 'password': DevOtpApi.phonePassword},
        )).status,
        200,
      );
      ids.add((await HttpDevSessionClient(clients[index], base).current()).id);
    }
    final gateway = HttpAccountMenuGateway(clients[0], base),
        other = HttpAccountMenuGateway(clients[1], base);
    expect(AccountInactivityPolicy.read(await gateway.load())!.months, 6);
    expect(AccountInactivityPolicy.read(await other.load())!.months, 6);
    DevMissionsApi.configureDeviceInactivityFixture(
      ids.first,
      months: 9,
      allowedMonths: [9, 2],
    );
    expect(AccountInactivityPolicy.read(await gateway.load())!.allowedMonths, [
      9,
      2,
    ]);
    final actions = InactivityActions(gateway, gateway, () => true);
    expect(await actions.setMonths(2), isTrue);
    expect(await actions.setMonths(2), isTrue);
    expect(AccountInactivityPolicy.read(await gateway.load())!.months, 2);
    expect(AccountInactivityPolicy.read(await other.load())!.months, 6);
    for (final values in [
      {'months': 3},
      {'months': 0},
      {'months': '2'},
      {'months': 2.0},
      {'months': 2, 'extra': true},
    ]) {
      expect(
        (await clients[0].send(
          uri: base.resolve('v1/missions/account-actions'),
          method: JsonMethod.post,
          body: {'operation': 'setDeviceInactivity', 'values': values},
        )).status,
        400,
      );
    }
    for (final injection in [
      {'inactivitySignOutMonths': 6},
      {
        'inactivitySignOutPolicy': {
          'writable': true,
          'allowedMonths': [6],
        },
      },
    ]) {
      expect(
        (await clients[0].send(
          uri: base.resolve('v1/missions/account-menu'),
          method: JsonMethod.post,
          body: injection,
        )).status,
        400,
      );
    }
    expect(
      (await clients.last.send(
        uri: base.resolve('v1/missions/account-actions'),
        method: JsonMethod.post,
        body: {
          'operation': 'setDeviceInactivity',
          'values': {'months': 6},
        },
      )).status,
      401,
    );
    DevMissionsApi.configureDeviceInactivityFixture(
      ids.first,
      months: 2,
      allowedMonths: [2, 9],
      writable: false,
    );
    await expectLater(actions.setMonths(9), throwsStateError);
    expect(AccountInactivityPolicy.read(await gateway.load())!.months, 2);
    expect(
      (await HttpDevSessionClient(clients[1], base).current()).id,
      ids.last,
    );
    expect(
      jsonDecode(
        (await clients[0].send(
          uri: base.resolve('v1/missions/account-menu'),
          method: JsonMethod.get,
        )).body,
      )['inactivitySignOutMonths'],
      2,
    );
  });
}
