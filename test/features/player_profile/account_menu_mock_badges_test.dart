import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/missions/src/data/missions_api.dart';
import 'package:mygame_p2e/features/player_profile/src/data/account_menu_content_codec.dart';
import 'package:mygame_p2e/features/player_profile/src/data/http_account_menu_gateway.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

/// Actual common development handler through the production gateway's JSON
/// boundary. Authentication-cookie attachment/validation is tested separately;
/// this bridge does not certify a socket or a real server login.
class _CommonHandlerTransport implements JsonHttpTransport {
  const _CommonHandlerTransport(this.accountKey);
  final String? accountKey;
  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) async {
    final response = await DevMissionsApi.handle(
      MissionsApiRequest(
        method: method == JsonMethod.get ? 'GET' : 'POST',
        path: uri.path,
        body: body == null ? '' : jsonEncode(body),
        accountKey: accountKey,
      ),
    );
    return JsonHttpResponse(status: response.status, body: response.body);
  }
}

void main() {
  setUp(DevMissionsApi.debugReset);
  HttpAccountMenuGateway gateway(String? account) => HttpAccountMenuGateway(
    _CommonHandlerTransport(account),
    Uri.parse('https://development.example/'),
  );
  test(
    'new badge state crosses the real handler/gateway/strict-codec boundary',
    () async {
      final content = decodeAccountMenuContent(
        await gateway('account-a').load(),
      );
      expect(content.savedAddressCount, 2);
      expect(content.activeInventoryCount, 3);
      expect(content.verificationNeeded, isTrue);
      await expectLater(gateway(null).load(), throwsStateError);
    },
  );
  test('client cannot set badge counts or verification outcome through profile save', () async {
    final first = gateway('account-a');
    for (final attempted in [
      <String, Object?>{'savedAddressCount': 900},
      <String, Object?>{'activeInventoryCount': 900},
      <String, Object?>{'verificationNeeded': false},
    ]) {
      await expectLater(first.save(attempted), throwsStateError);
    }
    await first.save({'displayName': 'Changed only on A'});
    final a = decodeAccountMenuContent(await first.load());
    final b = decodeAccountMenuContent(await gateway('account-b').load());
    expect(a.displayName, 'Changed only on A');
    expect(b.displayName, isNot(a.displayName));
    for (final result in [a, b]) {
      expect(result.savedAddressCount, 2);
      expect(result.activeInventoryCount, 3);
      expect(result.verificationNeeded, isTrue);
    }
  });
}
