import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/tour/tour_replay.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'replay persists per account and turns off after the last page',
    () async {
      SharedPreferences.setMockInitialValues({});
      const store = SharedPrefsTourReplayStore();
      ProviderContainer host() => ProviderContainer.test(
        overrides: [tourReplayStoreProvider.overrideWithValue(store)],
      );

      final first = host();
      final account = tourReplayProvider('one');
      final other = tourReplayProvider('two');
      final controller = first.read(account.notifier);
      await controller.setEnabled(true);
      final cycle = await first.read(account.future);
      expect(cycle.pending, ReplayTourPage.values.toSet());
      await Future.wait([
        controller.consume(ReplayTourPage.home, cycle.generation),
        controller.consume(ReplayTourPage.missionHub, cycle.generation),
      ]);
      expect((await first.read(other.future)).enabled, isFalse);

      final restarted = host();
      final remaining = await restarted.read(account.future);
      expect(
        remaining.pending,
        {...ReplayTourPage.values}
          ..removeAll({ReplayTourPage.home, ReplayTourPage.missionHub}),
      );
      final restartedController = restarted.read(account.notifier);
      for (final page in remaining.pending) {
        await restartedController.consume(page, cycle.generation);
      }
      expect((await restarted.read(account.future)).enabled, isFalse);
      expect((await store.read('one')).enabled, isFalse);
    },
  );

  test(
    'a dismissal from a cancelled generation cannot use a new allowance',
    () async {
      final container = ProviderContainer.test();
      final account = tourReplayProvider('replay');
      final controller = container.read(account.notifier);
      await controller.setEnabled(true);
      final first = await container.read(account.future);
      await controller.setEnabled(false);
      expect((await container.read(account.future)).enabled, isFalse);
      await controller.setEnabled(true);
      await controller.consume(ReplayTourPage.home, first.generation);
      final second = await container.read(account.future);
      expect(
        second.forPage(ReplayTourPage.home),
        greaterThan(first.generation),
      );
      expect(second.pending, ReplayTourPage.values.toSet());
    },
  );
}
