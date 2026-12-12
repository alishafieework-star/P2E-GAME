import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/diagnostics/app_logger.dart';

void main() {
  test('auth secrets are redacted by key and inside JSON text (S-CODE-03)', () {
    final lines = <String>[];
    final logger = AppLogger(sink: lines.add);
    logger.log(
      LogLevel.error,
      'body {"password":"Abcdefg1!x","currentPassword":"Old1!aaaa",'
      '"changeTicket":"player.abc","challengeId":"c-1","code":"P-12345",'
      '"userName":"ali","ticket":"reset.zzz"}',
      fields: {
        'code': 'P-12345',
        'challengeId': 'c-1',
        'ticket': 'reset.zzz',
        'changeTicket': 'player.abc',
        'cookie': 'AuthToken=abc',
        'sessionId': 's-1',
        'username': 'ali',
        'currentPassword': 'Old1!aaaa',
        'status': 401,
      },
    );
    final line = lines.single;
    for (final secret in [
      'Abcdefg1!x',
      'Old1!aaaa',
      'player.abc',
      'reset.zzz',
      'P-12345',
      'c-1',
      'AuthToken=abc',
      's-1',
    ]) {
      expect(line, isNot(contains(secret)), reason: secret);
    }
    final fields =
        (jsonDecode(line) as Map<String, dynamic>)['fields']
            as Map<String, dynamic>;
    expect(fields['status'], '401'); // numbers are logged as text
    for (final key in [
      'code',
      'challengeId',
      'ticket',
      'changeTicket',
      'cookie',
      'sessionId',
      'username',
      'currentPassword',
    ]) {
      expect(fields[key], '[REDACTED]', reason: key);
    }
  });
}
