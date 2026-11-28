import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';

void main() {
  test(
    'confirmed follow-ups update only the authenticated development account',
    () async {
      Future<MissionsApiResponse> action(
        String? account,
        String operation,
        Map<String, Object?> values,
      ) => DevMissionsApi.handle(
        MissionsApiRequest(
          method: 'POST',
          path: '/v1/missions/account-actions',
          accountKey: account,
          body: jsonEncode({'operation': operation, 'values': values}),
        ),
      );
      Future<Map<String, dynamic>> read(String account) async {
        final response = await DevMissionsApi.handle(
          MissionsApiRequest(
            method: 'GET',
            path: '/v1/missions/account-menu',
            accountKey: account,
          ),
        );
        return jsonDecode(response.body) as Map<String, dynamic>;
      }

      const first = 'followup-contract-first';
      const second = 'followup-contract-second';
      expect(
        (await action(null, 'topUp', {
          'amount': 1000,
          'method': 'card',
        })).status,
        401,
      );
      expect(
        (await action(first, 'topUp', {'amount': 1, 'method': 'card'})).status,
        400,
      );
      expect(
        (await action(first, 'topUp', {
          'amount': 1000,
          'method': 'card',
        })).status,
        200,
      );
      expect((await read(first))['walletMinor'], 2200);
      expect((await read(second))['walletMinor'], 1200);
      expect((await read(first))['walletActivity'][0]['minor'], 1000);
      expect((await action(first, 'signOutOtherDevices', {})).status, 200);
      expect((await read(first))['devices'], hasLength(1));
      expect((await read(second))['devices'], hasLength(3));
      final saved = await DevMissionsApi.handle(
        MissionsApiRequest(
          method: 'POST',
          path: '/v1/missions/account-menu',
          accountKey: first,
          body: jsonEncode({'discoverableByUsername': false}),
        ),
      );
      expect(saved.status, 200);
      expect((await read(first))['discoverableByUsername'], isFalse);
      expect((await read(first))['online'], isTrue);
      expect(
        (await action(first, 'changePassword', {
          'current': 'old',
          'next': 'short',
        })).status,
        400,
      );
      expect(
        (await action(first, 'changePassword', {
          'current': 'old',
          'next': 'Example1!',
        })).status,
        200,
      );
      expect((await read(first))['passwordChangedAt'], isA<String>());
      expect(
        (await action(first, 'linkedAccount', {'id': 'xbox'})).status,
        200,
      );
      expect((await read(first))['linkedAccounts'][1]['connected'], isTrue);
      expect(
        (await action(first, 'responsiblePlay', {
          'key': 'playLimit',
          'value': 2,
        })).status,
        200,
      );
      expect((await read(first))['playLimit'], 2);
      expect((await action(first, 'takeBreak', {'days': 7})).status, 200);
      expect((await read(first))['breakUntil'], isA<String>());
      expect(
        (await action(first, 'supportMessage', {
          'message': 'Help please',
        })).status,
        200,
      );
      expect((await read(first))['supportMessages'], ['Help please']);
      expect((await read(second))['supportMessages'], isEmpty);
      expect((await action(first, 'deleteAccount', {})).revokeSession, isTrue);
      expect((await action(first, 'signOutOtherDevices', {})).status, 401);
      expect((await read(second))['walletMinor'], 1200);
    },
  );

  test(
    'account menu requires a session and isolates edits by account',
    () async {
      const path = '/v1/missions/account-menu';
      Future<MissionsApiResponse> request(
        String? account, {
        String method = 'GET',
        Map<String, Object?>? values,
      }) => DevMissionsApi.handle(
        MissionsApiRequest(
          method: method,
          path: path,
          accountKey: account,
          body: values == null ? '' : jsonEncode(values),
        ),
      );

      expect((await request(null)).status, 401);
      const first = 'account-menu-1';
      const second = 'account-menu-2';
      final updated = await request(
        first,
        method: 'POST',
        values: {'displayName': 'Edited player', 'missionAlerts': false},
      );
      expect(updated.status, 200);
      expect(
        jsonDecode((await request(first)).body)['displayName'],
        'Edited player',
      );
      expect(
        jsonDecode((await request(second)).body)['displayName'],
        isNot('Edited player'),
      );
      expect(jsonDecode((await request(first)).body)['missionAlerts'], false);
      expect(jsonDecode((await request(second)).body)['missionAlerts'], true);
      expect(
        (await request(
          first,
          method: 'POST',
          values: {'displayName': 'Uncommitted', 'walletMinor': 100000},
        )).status,
        400,
      );
      expect(
        jsonDecode((await request(first)).body)['displayName'],
        'Edited player',
      );
    },
  );
}
