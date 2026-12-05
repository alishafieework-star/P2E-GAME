import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/missions/src/data/settings_privacy_address_fixture.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_menu_data.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_privacy_data.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_privacy_actions.dart';

class _Server implements AccountMenuGateway, AccountOperations {
  final payload = settingsPrivacyAddressFixture();
  int reads = 0, writes = 0;
  bool apply = false;
  Completer<void>? pending;
  @override
  Future<AccountMenuData> load() async {
    reads++;
    return payload;
  }

  @override
  Future<AccountMenuData> save(AccountMenuData values) async =>
      throw UnimplementedError();
  @override
  Future<void> submit(
    AccountOperation operation,
    AccountMenuData values,
  ) async {
    expect(operation, AccountOperation.updatePrivacy);
    writes++;
    if (pending != null) await pending!.future;
    if (apply) {
      (payload['profilePrivacy'] as Map<String, Object?>)[values['field']
              as String] =
          values['value'];
    }
  }
}

void main() {
  test(
    'Privacy requires matching server readback, then allows idempotent Retry',
    () async {
      final server = _Server();
      final actions = PrivacyActions(server, server, () => true);
      await expectLater(
        actions.setAudience(PrivacyField.points, PrivacyAudience.nobody),
        throwsFormatException,
      );
      server.apply = true;
      expect(
        await actions.setAudience(PrivacyField.points, PrivacyAudience.nobody),
        isTrue,
      );
      expect(
        await actions.setAudience(PrivacyField.points, PrivacyAudience.nobody),
        isTrue,
      );
      expect(server.reads, 3);
      expect(server.writes, 3);
    },
  );
  test(
    'Changed session cannot read or apply a prior privacy response',
    () async {
      final server = _Server()..pending = Completer<void>();
      var current = true;
      final actions = PrivacyActions(server, server, () => current);
      final request = actions.setToggle(PrivacyToggle.realName, true);
      current = false;
      server.pending!.complete();
      expect(await request, isFalse);
      expect(server.reads, 0);
      expect(await actions.setToggle(PrivacyToggle.clanRank, false), isFalse);
      expect(server.writes, 1);
    },
  );
}
