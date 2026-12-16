import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/native_game_play_adapter.dart';
import 'package:mygame_p2e/core/storage/account_json_store.dart';
import 'package:mygame_p2e/core/storage/json_store.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations_fa.dart';
import 'package:mygame_p2e/shared/platform/daily_play_limit.dart';
import 'package:mygame_p2e/shared/platform/native_game_play.dart';

final class _Store implements JsonStore {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<void> delete(String key) async => values.remove(key);
  @override
  Future<List<String>> keys() async => values.keys.toList();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];
  Object? reply;

  setUp(() {
    calls.clear();
    reply = null;
    messenger.setMockMethodCallHandler(NativeGamePlay.channel, (call) async {
      calls.add(call);
      return reply;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(NativeGamePlay.channel, null),
    );
  });

  NativeGamePlay games(
    JsonStore store, {
    String account = 'a',
    DailyPlayLimit? limit,
    Duration? html5,
    bool Function()? current,
  }) => NativeGamePlay(
    AccountJsonStore(store, account),
    current: current ?? () => true,
    readLimit: () async => limit,
    readHtml5Today: () async => html5,
    strings: AppLocalizationsFa.new,
  );

  test('nothing is measured before a game was opened from MyGame', () async {
    expect(await games(_Store()).today(), Duration.zero);
    expect(calls, isEmpty);
  });

  test('an opened game is remembered once and measured', () async {
    final store = _Store();
    final subject = games(store);
    await subject.willLaunch('ir.example.racer');
    await subject.willLaunch('ir.example.racer');
    expect(await subject.packages(), ['ir.example.racer']);
    reply = const Duration(minutes: 42).inMilliseconds;
    expect(await subject.today(), const Duration(minutes: 42));
    expect(calls.single.method, 'readToday');
    expect(calls.single.arguments, {
      'packages': ['ir.example.racer'],
    });
  });

  test('another account does not inherit the remembered games', () async {
    final store = _Store();
    await games(store).willLaunch('ir.example.racer');
    expect(await games(store, account: 'b').packages(), isEmpty);
  });

  test('usage access off or a missing handler counts as zero', () async {
    final subject = games(_Store());
    await subject.willLaunch('ir.example.racer');
    reply = null;
    expect(await subject.today(), Duration.zero);
    messenger.setMockMethodCallHandler(NativeGamePlay.channel, null);
    expect(await subject.today(), Duration.zero);
  });

  test('no limit, or a limit that is off, starts no reminder', () async {
    await games(_Store()).willLaunch('ir.example.racer');
    await games(
      _Store(),
      limit: (duration: Duration.zero, action: DailyPlayLimitAction.lock),
    ).willLaunch('ir.example.racer');
    expect(calls, isEmpty);
  });

  for (final action in DailyPlayLimitAction.values) {
    test('a ${action.name} limit starts the reminder in Persian', () async {
      await games(
        _Store(),
        limit: (duration: const Duration(hours: 2), action: action),
        html5: const Duration(minutes: 25),
      ).willLaunch('ir.example.racer');
      final call = calls.single;
      expect(call.method, 'watchLimit');
      final args = call.arguments as Map;
      final s = AppLocalizationsFa();
      expect(args['packages'], ['ir.example.racer']);
      expect(args['otherMilliseconds'], 25 * 60000);
      expect(args['limitMilliseconds'], 120 * 60000);
      expect(args['reachedTitle'], s.accountResponsibleReached);
      expect(
        args['reachedBody'],
        action == DailyPlayLimitAction.lock
            ? s.responsibleNativeReachedLocked
            : s.responsibleNativeReachedReminder,
      );
    });
  }

  test('a signed-out owner does nothing', () async {
    final store = _Store();
    await games(store, current: () => false).willLaunch('ir.example.racer');
    expect(store.values, isEmpty);
    expect(calls, isEmpty);
  });

  test('a failing store never stops the game from opening', () async {
    final store = _Store()..values['x'] = '';
    final subject = NativeGamePlay(
      store,
      current: () => true,
      readLimit: () async => throw StateError('offline'),
      readHtml5Today: () async => null,
      strings: AppLocalizationsFa.new,
    );
    await expectLater(subject.willLaunch('ir.example.racer'), completes);
  });

  test('counted time is in-app plus installed-game time', () async {
    Future<Duration> native() async => const Duration(minutes: 40);
    expect(
      await countedTodayPlay(const Duration(minutes: 20), native),
      const Duration(hours: 1),
    );
    expect(await countedTodayPlay(null, native), const Duration(minutes: 40));
    expect(await countedTodayPlay(null, () async => Duration.zero), isNull);
    expect(
      await countedTodayPlay(
        const Duration(minutes: 20),
        () async => throw StateError('native'),
      ),
      const Duration(minutes: 20),
    );
  });
}
