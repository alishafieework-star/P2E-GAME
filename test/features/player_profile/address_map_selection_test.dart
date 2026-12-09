import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/address_map_selection.dart';

void main() {
  test('normalized selection rejects missing coordinates/provider/default and duplicate IDs', () {
    const row = {
      'id': 'selection-a',
      'provider': 'neshan',
      'address': 'Backend address',
      'coordinate': {'latitude': 35.7, 'longitude': 51.4},
      'isDefault': false,
    };
    expect(AddressMapSelection.fromJson(row).plaque, isEmpty);
    for (final value in [
      null,
      {},
      {...row, 'coordinate': null},
      {...row, 'provider': 'unknown'},
      {...row, 'isDefault': null},
      {...row, 'postalCode': '123'},
      {...row, 'id': '../foreign'},
    ]) {
      expect(() => AddressMapSelection.fromJson(value), throwsFormatException);
    }
    expect(
      () => AddressMapSelection.readList([row, row]),
      throwsFormatException,
    );
  });

  test('server selection is account-bound; saved coordinate matches selected point and Retry stays idempotent', () async {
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

    Future<MissionsApiResponse> save(
      String account,
      Map<String, Object?> address,
      String request,
    ) => DevMissionsApi.handle(
      MissionsApiRequest(
        method: 'POST',
        path: '/v1/missions/account-actions',
        accountKey: account,
        body: jsonEncode({
          'operation': 'saveAddress',
          'values': {'requestId': request, 'address': address},
        }),
      ),
    );
    final first = await read('details-a'), second = await read('details-b');
    final raw = (first['addressSelections'] as List).single as Map;
    final selection = AddressMapSelection.fromJson(raw);
    expect(
      selection.id,
      isNot((second['addressSelections'] as List).single['id']),
    );
    final payload = <String, Object?>{
      'kind': 'home',
      'address': selection.address,
      'plaque': '24',
      'unit': '7',
      'postalCode': '1991945631',
      'isDefault': selection.isDefault,
      'coordinate': raw['coordinate'],
      'selectionId': selection.id,
    };
    expect((await save('details-b', payload, 'foreign-selection')).status, 400);
    expect(
      (await save('details-a', {
        ...payload,
        'coordinate': {'latitude': 0, 'longitude': 0},
      }, 'wrong-point')).status,
      400,
    );
    // D-373: the chosen point and the user's written address are independent.
    payload['address'] = 'Changed address';
    expect((await save('details-a', payload, 'selected-address')).status, 200);
    expect((await save('details-a', payload, 'selected-address')).status, 200);
    final after = await read('details-a');
    final rows = after['addresses'] as List;
    expect(rows, hasLength(3));
    final result = rows.singleWhere(
      (row) => row['lastRequestId'] == 'selected-address',
    );
    expect(result['coordinate'], raw['coordinate']);
    expect(result['address'], 'Changed address');
    expect(result['selectionId'], selection.id);
    expect(rows.where((row) => row['isDefault'] == true), hasLength(1));
    expect((await read('details-b'))['addresses'], hasLength(2));
  });
}
