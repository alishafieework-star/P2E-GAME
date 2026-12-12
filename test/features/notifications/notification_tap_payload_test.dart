import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/notifications/notifications.dart';

void main() {
  test('a payload round-trips', () {
    final raw = const NotificationTapPayload(
      id: 'n1',
      path: '/missions',
    ).encode();
    final back = NotificationTapPayload.tryDecode(raw);
    expect(back?.id, 'n1');
    expect(back?.path, '/missions');
  });

  test('forged or malformed values are ignored', () {
    for (final raw in <String?>[
      null,
      '',
      '/missions',
      'not json',
      '[]',
      '{"id":"","path":"/x"}',
      '{"id":1,"path":"/x"}',
      '{"id":"a"}',
    ]) {
      expect(NotificationTapPayload.tryDecode(raw), isNull, reason: '$raw');
    }
  });
}
