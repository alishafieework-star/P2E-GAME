import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/responsible_usage_adapter.dart';
import 'package:mygame_p2e/shared/platform/responsible_usage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = SystemResponsibleUsage.channel;
  const port = SystemResponsibleUsage();

  setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.android);
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(channel, null);
  });

  List<Map<String, Object?>> week() => [
    for (var day = 0; day < 7; day++)
      {
        'date': DateTime.utc(
          2026,
          12,
          day + 1,
        ).toIso8601String().split('T').first,
        'milliseconds': day == 3 ? 3601234 : null,
      },
  ];

  test(
    'opening settings cannot report a grant; each read checks again',
    () async {
      final calls = <String>[];
      var permitted = false;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return switch (call.method) {
          'openSettings' => true,
          _ when permitted => {'status': 'ready', 'days': week()},
          _ => {'status': 'accessRequired'},
        };
      });

      expect(
        (await port.readWeek()).status,
        ResponsibleUsageStatus.accessRequired,
      );
      expect(await port.openSettings(), isTrue);
      expect(
        (await port.readWeek()).status,
        ResponsibleUsageStatus.accessRequired,
      );
      permitted = true;
      final reading = await port.readWeek();
      expect(reading.status, ResponsibleUsageStatus.ready);
      expect(reading.days.first.foreground, isNull);
      expect(reading.days[3].foreground, const Duration(milliseconds: 3601234));
      expect(reading.days[3].date, DateTime.utc(2026, 12, 4));
      expect(reading.days.last.foreground, isNull);
      permitted = false;
      final revoked = await port.readWeek();
      expect(revoked.status, ResponsibleUsageStatus.accessRequired);
      expect(revoked.days, isEmpty);
      expect(calls, [
        'readWeek',
        'openSettings',
        'readWeek',
        'readWeek',
        'readWeek',
      ]);
    },
  );

  test('invalid native days cannot become measured screen time', () async {
    for (final (key, value) in [
      ('date', '2026-12-03'),
      ('date', '2026-11-34'),
      ('milliseconds', 0),
      ('milliseconds', -1),
      ('milliseconds', '3600'),
    ]) {
      final invalid = week();
      invalid[3][key] = value;
      messenger.setMockMethodCallHandler(channel, (_) async {
        return {'status': 'ready', 'days': invalid};
      });
      final reading = await port.readWeek();
      expect(reading.status, ResponsibleUsageStatus.unavailable);
      expect(reading.days, isEmpty);
    }
  });

  test(
    'an absent Android channel reports no data and no settings launch',
    () async {
      expect(
        (await port.readWeek()).status,
        ResponsibleUsageStatus.unavailable,
      );
      expect(await port.openSettings(), isFalse);
    },
  );

  test('iOS reports unsupported without calling the Android channel', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    messenger.setMockMethodCallHandler(channel, (_) async {
      fail('Android Usage Access must not run on iOS');
    });
    expect((await port.readWeek()).status, ResponsibleUsageStatus.unsupported);
    expect(await port.openSettings(), isFalse);
  });
}
