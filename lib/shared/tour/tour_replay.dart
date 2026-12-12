import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../session/session.dart';

/// Pages with a wired tour. Game Details tours are shared across game instances.
enum ReplayTourPage {
  home,
  missionHub,
  games,
  downloads,
  about,
  reviews,
  studio,
  campaign,
  gameMissions,
  helpHome,
  helpFaq,
  helpTickets,
}

final class TourReplayCycle {
  const TourReplayCycle(this.generation, this.pending);

  final int generation;
  final Set<ReplayTourPage> pending;

  bool get enabled => pending.isNotEmpty;

  int? forPage(ReplayTourPage page) =>
      pending.contains(page) ? generation : null;
}

abstract interface class TourReplayStore {
  Future<TourReplayCycle> read(String accountId);
  Future<void> write(String accountId, TourReplayCycle cycle);
}

final class SharedPrefsTourReplayStore implements TourReplayStore {
  const SharedPrefsTourReplayStore();

  String _key(String accountId) =>
      'pref.tourReplay.${sha256.convert(utf8.encode(accountId))}';

  @override
  Future<TourReplayCycle> read(String accountId) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getStringList(_key(accountId));
    if (saved == null || saved.isEmpty) return const TourReplayCycle(0, {});
    final generation = int.tryParse(saved.first);
    if (generation == null || generation <= 0) {
      return const TourReplayCycle(0, {});
    }
    return TourReplayCycle(generation, {
      for (final page in ReplayTourPage.values)
        if (saved.skip(1).contains(page.name)) page,
    });
  }

  @override
  Future<void> write(String accountId, TourReplayCycle cycle) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setStringList(_key(accountId), [
      cycle.generation.toString(),
      for (final page in cycle.pending) page.name,
    ]);
    if (!saved) {
      await preferences.reload();
      throw StateError('Tour replay preference was not saved');
    }
  }
}

final class _EphemeralTourReplayStore implements TourReplayStore {
  final _cycles = <String, TourReplayCycle>{};

  @override
  Future<TourReplayCycle> read(String accountId) async =>
      _cycles[accountId] ?? const TourReplayCycle(0, {});

  @override
  Future<void> write(String accountId, TourReplayCycle cycle) async {
    _cycles[accountId] = cycle;
  }
}

final tourReplayStoreProvider = Provider<TourReplayStore>(
  (_) => _EphemeralTourReplayStore(),
);

final tourReplayProvider =
    AsyncNotifierProvider.family<TourReplayController, TourReplayCycle, String>(
      TourReplayController.new,
    );

/// Composition binds the existing authenticated identity read for normal login.
final tourReplaySessionIdentityProvider = FutureProvider<String?>(
  (_) async => null,
);

final tourReplayAccountProvider = Provider<String?>((ref) {
  if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
    return null;
  }
  return ref.watch(sessionScopeProvider).userId ??
      ref.watch(tourReplaySessionIdentityProvider).asData?.value;
});

/// D-257: persist one allowance per implemented page and replay generation.
class TourReplayController extends AsyncNotifier<TourReplayCycle> {
  TourReplayController(this.accountId);

  final String accountId;
  Future<void> _writes = Future.value();

  @override
  Future<TourReplayCycle> build() =>
      ref.watch(tourReplayStoreProvider).read(accountId);

  Future<void> setEnabled(bool enabled) => _update((current) {
    if (current.enabled == enabled) return current;
    return enabled
        ? TourReplayCycle(
            current.generation + 1,
            Set.unmodifiable(ReplayTourPage.values),
          )
        : TourReplayCycle(current.generation, const {});
  });

  Future<void> consume(ReplayTourPage page, int generation) =>
      _update((current) {
        if (current.forPage(page) != generation) return current;
        return TourReplayCycle(
          generation,
          Set.unmodifiable(current.pending.difference({page})),
        );
      });

  Future<void> _update(TourReplayCycle Function(TourReplayCycle) change) {
    final operation = _writes.then((_) async {
      if (!ref.mounted) return;
      final current = await future;
      if (!ref.mounted) return;
      final next = change(current);
      if (identical(current, next)) return;
      final store = ref.read(tourReplayStoreProvider);
      await store.write(accountId, next);
      if (ref.mounted && identical(ref.read(tourReplayStoreProvider), store)) {
        state = AsyncData(next);
      }
    });
    _writes = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }
}
