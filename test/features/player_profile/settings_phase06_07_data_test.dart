import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/missions/src/data/missions_api.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_privacy_data.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_address_data.dart';

Future<Map<String, dynamic>> _load(String account) async {
  final response = await DevMissionsApi.handle(
    MissionsApiRequest(
      method: 'GET',
      path: '/v1/missions/account-menu',
      accountKey: account,
    ),
  );
  expect(response.status, 200);
  return jsonDecode(response.body) as Map<String, dynamic>;
}

void main() {
  test(
    'Address create/edit are server-confirmed, idempotent and account scoped',
    () async {
      const account = 'phase07-save';
      final draft = <String, Object?>{
        'kind': 'other',
        'address': 'Test delivery address',
        'plaque': '12',
        'unit': '2',
        'postalCode': '1234567890',
        'isDefault': true,
      };
      Future<int> save(
        String key,
        Map<String, Object?> values, {
        String user = account,
      }) async => (await DevMissionsApi.handle(
        MissionsApiRequest(
          method: 'POST',
          path: '/v1/missions/account-actions',
          accountKey: user,
          body: jsonEncode({
            'operation': 'saveAddress',
            'values': {'requestId': key, 'address': values},
          }),
        ),
      )).status;
      expect(await save('one', draft), 200);
      expect(await save('one', draft), 200);
      var payload = await _load(account);
      var rows = AccountAddress.readList(payload['addresses']);
      expect(rows, hasLength(3));
      expect(payload['savedAddressCount'], 3);
      final added = rows.singleWhere((row) => row.lastRequestId == 'one');
      expect(rows.where((row) => row.isDefault).single.id, added.id);
      expect(await save('one', {...draft, 'address': 'different'}), 400);
      expect(await save('bad', {...draft, 'postalCode': 'short'}), 400);
      expect(await save('unknown', {...draft, 'id': 'foreign-id'}), 400);
      expect(
        await save('edit', {
          ...draft,
          'id': added.id,
          'address': 'Edited address',
          'isDefault': false,
        }),
        200,
      );
      rows = AccountAddress.readList((await _load(account))['addresses']);
      expect(rows, hasLength(3));
      expect(
        rows.singleWhere((row) => row.id == added.id).address,
        'Edited address',
      );
      expect(
        AccountAddress.readList((await _load('phase07-other'))['addresses']),
        hasLength(2),
      );
      expect(
        await save('foreign', {
          ...draft,
          'id': added.id,
        }, user: 'phase07-other'),
        400,
      );
    },
  );
  test('Privacy server updates are validated and isolated by authenticated account', () async {
    const account = 'phase06-privacy-model';
    final initial = await _load(account);
    final privacy = AccountPrivacyData.fromJson(initial['profilePrivacy']);
    expect(privacy.audiences[PrivacyField.points], PrivacyAudience.friends);
    expect(privacy.toggles[PrivacyToggle.realName], isFalse);
    Future<int> save(String field, Object value) async =>
        (await DevMissionsApi.handle(
          MissionsApiRequest(
            method: 'POST',
            path: '/v1/missions/account-actions',
            accountKey: account,
            body: jsonEncode({
              'operation': 'updatePrivacy',
              'values': {'field': field, 'value': value},
            }),
          ),
        )).status;
    expect(await save('points', 'nobody'), 200);
    expect(await save('realName', true), 200);
    expect(await save('points', 'friendsOfFriends'), 400);
    expect(await save('unknown', true), 400);
    expect(await save('clanRank', 'true'), 400);
    final saved = AccountPrivacyData.fromJson(
      (await _load(account))['profilePrivacy'],
    );
    expect(saved.audiences[PrivacyField.points], PrivacyAudience.nobody);
    expect(saved.toggles[PrivacyToggle.realName], isTrue);
    final other = AccountPrivacyData.fromJson(
      (await _load('phase06-other-account'))['profilePrivacy'],
    );
    expect(other.audiences[PrivacyField.points], PrivacyAudience.friends);
    final rejected = await DevMissionsApi.handle(
      MissionsApiRequest(
        method: 'POST',
        path: '/v1/missions/account-actions',
        body: jsonEncode({
          'operation': 'updatePrivacy',
          'values': {'field': 'points', 'value': 'everybody'},
        }),
      ),
    );
    expect(rejected.status, 401);
  });

  test('Typed privacy rejects incomplete or unsupported server data', () async {
    final data = Map<String, Object?>.from(
      (await _load('phase06-parse'))['profilePrivacy'] as Map,
    );
    expect(() => AccountPrivacyData.fromJson(null), throwsFormatException);
    data['points'] = 'unsupported';
    expect(() => AccountPrivacyData.fromJson(data), throwsFormatException);
    data['points'] = 'everybody';
    data.remove('clanRank');
    expect(() => AccountPrivacyData.fromJson(data), throwsFormatException);
  });

  test(
    'Server addresses preserve absent coordinates and validate list identities',
    () async {
      final data = (await _load('phase07-address-model'))['addresses'] as List;
      final addresses = AccountAddress.readList(data);
      expect(addresses, hasLength(2));
      expect(addresses.first.isDefault, isTrue);
      expect(addresses.first.coordinate, isNull);
      expect(addresses.last.recipient, isNull);
      expect(addresses.first.postalCode, '1991945631');
      expect(() => AccountAddress.readList(null), throwsFormatException);
      expect(
        () => AccountAddress.readList([data.first, data.first]),
        throwsFormatException,
      );
      expect(
        () => AddressCoordinate.fromJson({'latitude': 91, 'longitude': 0}),
        throwsFormatException,
      );
      expect(
        () => AddressCoordinate.fromJson({
          'latitude': double.nan,
          'longitude': 0,
        }),
        throwsFormatException,
      );
      final point = AddressCoordinate.fromJson({
        'latitude': 35.7,
        'longitude': 51.4,
      })!;
      expect(point.latitude, 35.7);
    },
  );
}
