import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/notifications/notifications.dart';
import 'package:mygame_p2e/features/notifications/notifications_data.dart';

import '../../support/scripted_api.dart';

String _ok(Object? data) => jsonEncode({'status': 200, 'data': data});

String _prefs({
  bool master = true,
  List<int> days = const [0, 1],
  bool rewards = true,
}) => _ok({
  'masterOn': master,
  'categories': [
    {'key': 'rewards', 'isOn': rewards},
    {'key': 'walletSecurity', 'isOn': true},
  ],
  'quiet': {'from': '23:00', 'to': '08:00', 'days': days, 'urgentPass': true},
  'pauseUntil': null,
  'push': true,
  'email': false,
  'sms': true,
});

ApiNotificationRepository _repository(
  Map<String, (int, String)> replies, {
  void Function(Uri, Object?)? onSend,
}) => ApiNotificationRepository(
  scriptedApi(replies, onSend: onSend),
  (kind) => kind == 1 ? '/help' : null,
);

void main() {
  const list = '${ApiNotificationRepository.inbox}/List?page=1&pageSize=20';

  test('the captured inbox reads', () async {
    final page = await _repository({list: fixtureReply('inbox-list')}).list();
    expect(page.unreadCount, 0);
    expect(page.nextCursor, isNull);
  });

  test('a notice opens only a route the app chose for its target', () async {
    final page = await _repository({
      list: (
        200,
        _ok({
          'totalCount': 30,
          'unreadCount': 2,
          'items': [
            {
              'id': 9,
              'group': 4,
              'title': 'Answer',
              'createdAt': '2026-12-14T10:00:00',
              'isRead': false,
              'target': {'kind': 1, 'id': '5'},
              'deepLink': '/account/delete',
            },
            {
              'id': 8,
              'group': 1,
              'title': 'Reward',
              'createdAt': '2026-12-14T09:00:00',
              'isRead': true,
              'target': {'kind': 6, 'id': 'x'},
            },
            {'id': 7, 'title': 'no date'},
          ],
        }),
      ),
    }).list();
    expect(page.items.map((item) => item.id), ['9', '8']);
    expect(page.items.first.deepLink, '/help');
    expect(page.items.first.category, NotificationCategory.account);
    expect(page.items.first.createdAt, DateTime.utc(2026, 12, 14, 6, 30));
    expect(page.items.last.deepLink, isNull);
    expect(page.nextCursor, '2');
  });

  test('read, hide and unhide are server calls with numeric ids', () async {
    final sent = <String>[];
    final repository = _repository(
      {
        '${ApiNotificationRepository.inbox}/Read': (200, _ok({'count': 1})),
        '${ApiNotificationRepository.inbox}/Hide': (200, _ok({'count': 0})),
        '${ApiNotificationRepository.inbox}/Unhide': (200, _ok({'count': 1})),
      },
      onSend: (uri, body) =>
          sent.add('${uri.pathSegments.last} ${jsonEncode(body)}'),
    );
    expect(await repository.markRead(ids: ['9']), 1);
    final removed = await repository.remove('9');
    await repository.undoRemove(removed);
    expect(sent, ['Read {"id":9}', 'Hide {"id":9}', 'Unhide {"id":9}']);
  });

  test('quiet days move from a Saturday week to a Sunday week', () async {
    final prefs = await _repository({
      '${ApiNotificationRepository.prefs}/Get': (200, _prefs(rewards: false)),
    }).loadPreferences();
    expect(prefs.quietHours.days, {6, 0});
    expect(prefs.mutedTypes, {NotificationType.rewards});
  });

  test('saving sends only what changed', () async {
    final sent = <String>[];
    final repository = _repository({
      '${ApiNotificationRepository.prefs}/Get': (200, _prefs()),
      '${ApiNotificationRepository.prefs}/SetMaster': (
        200,
        _prefs(master: false),
      ),
    }, onSend: (uri, _) => sent.add(uri.pathSegments.last));
    final current = await repository.loadPreferences();
    final saved = await repository.savePreferences(
      current.copyWith(enabled: false),
    );
    expect(saved.enabled, isFalse);
    expect(sent, ['Get', 'Get', 'SetMaster']);
  });
}
