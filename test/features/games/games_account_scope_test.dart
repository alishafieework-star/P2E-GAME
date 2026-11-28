import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/shared/session/session.dart';

void main() {
  test(
    'deduplicates mutations and ignores completion after account switch',
    () async {
      final oldRequest = Completer<Set<String>>();
      var writes = 0;
      final container = ProviderContainer(
        overrides: [
          gamesAccountRequestProvider.overrideWithValue((group, {id, enabled}) {
            if (id == null) return Future.value(const <String>{});
            writes++;
            return oldRequest.future;
          }),
        ],
      );
      addTearDown(container.dispose);
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      final mutate = container.read(gamesAccountMutationProvider);
      final first = mutate('following', 'supercell', true);
      final repeated = mutate('following', 'supercell', true);
      expect(repeated, same(first));
      await Future<void>.value();
      expect(writes, 1);

      container.read(gamesAccountEpochProvider.notifier).advance();
      oldRequest.completeError(StateError('Old account request failed'));
      await first;
      await mutate('following', 'supercell', true);
      expect(writes, 1);
      expect(
        await container.read(gamesAccountIdsProvider('following').future),
        isEmpty,
      );
    },
  );
}
