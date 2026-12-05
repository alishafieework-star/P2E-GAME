import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_linked_data.dart';

void main() {
  const row = {
    'id': 'steam',
    'name': 'Steam',
    'detail': 'Library',
    'connected': true,
    'accountLabel': 'server-player',
    'artwork': 'controller',
  };
  test('Linked data requires actual server labels and a supported artwork registry', () {
    expect(
      LinkedAccountService.read([row]).single.accountLabel,
      'server-player',
    );
    expect(LinkedAccountService.read([]), isEmpty);
    for (final invalid in [
      null,
      {},
      [row, row],
      [
        {...row, 'accountLabel': ''},
      ],
      [
        {...row, 'artwork': 'unknown'},
      ],
      [
        {...row, 'connected': 'yes'},
      ],
      [
        {...row, 'id': '../other'},
      ],
    ]) {
      expect(() => LinkedAccountService.read(invalid), throwsFormatException);
    }
    expect(
      LinkedAccountService.read([
        {...row, 'connected': false, 'accountLabel': ''},
      ]).single.connected,
      isFalse,
    );
  });
}
