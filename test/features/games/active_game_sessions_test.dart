import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/games/src/stage/active_game_sessions.dart';

void main() {
  test('registered game shutdown is awaited and concurrent teardown is single-flight', () async {
    final sessions = ActiveGameSessions();
    final entered = Completer<void>(), release = Completer<void>();
    var calls = 0;
    late void Function() unregister;
    unregister = sessions.register(() async {
      calls++;
      entered.complete();
      await release.future;
      unregister();
    });
    final first = sessions.endAll();
    final second = sessions.endAll();
    await entered.future;
    expect(calls, 1);
    expect(() => sessions.register(() async {}), throwsStateError);
    release.complete();
    await Future.wait([first, second]);
    await sessions.endAll();
    expect(calls, 1);
  });
  test(
    'disposed Stage is removed and a failed live shutdown is retryable',
    () async {
      final sessions = ActiveGameSessions();
      var disposedCalls = 0, liveCalls = 0;
      sessions.register(() async {
        disposedCalls++;
      })();
      var fail = true;
      sessions.register(() async {
        liveCalls++;
        if (fail) {
          throw StateError('Controlled shutdown failure');
        }
      });
      await expectLater(sessions.endAll(), throwsStateError);
      fail = false;
      await sessions.endAll();
      expect(disposedCalls, 0);
      expect(liveCalls, 2);
    },
  );
}
