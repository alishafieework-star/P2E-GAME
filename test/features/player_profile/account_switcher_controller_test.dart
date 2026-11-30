import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_sessions.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_switcher_controller.dart';
import 'package:mygame_p2e/shared/session/session.dart';

final _roster = AccountRoster(
  accounts: const [
    RememberedAccount(id: 'one', username: 'First', contact: 'first@test'),
    RememberedAccount(id: 'two', username: 'Second', contact: 'second@test'),
  ],
  activeId: 'one',
);

final class _Sessions implements AccountSessions {
  int loads = 0, selections = 0;
  Future<AccountSelectionResult> Function(String id)? selection;
  @override
  Future<AccountRoster> load() async {
    loads++;
    return _roster;
  }

  @override
  Future<AccountSelectionResult> select(String id) async {
    selections++;
    return selection?.call(id) ?? AccountSelectionResult.switched;
  }
}

void main() {
  ProviderContainer host(_Sessions? sessions) {
    final container = ProviderContainer(
      overrides: [accountSessionsProvider.overrideWithValue(sessions)],
    );
    addTearDown(container.dispose);
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    final listener = container.listen(
      accountSwitcherControllerProvider,
      (_, _) {},
    );
    addTearDown(listener.close);
    return container;
  }

  test(
    'unconfigured adapter has no fabricated roster or selection success',
    () async {
      final container = host(null);
      expect(
        await container.read(accountSwitcherControllerProvider.future),
        isNull,
      );
      expect(
        await container
            .read(accountSwitcherControllerProvider.notifier)
            .select('one'),
        isNull,
      );
    },
  );

  test('network error preserves selected identity and roster with Retry then commits only confirmed success', () async {
    final sessions = _Sessions();
    sessions.selection = (_) async => throw const OfflineFailure();
    final container = host(sessions);
    await container.read(accountSwitcherControllerProvider.future);
    final controller = container.read(
      accountSwitcherControllerProvider.notifier,
    );
    expect(await controller.select('two'), isNull);
    final failed = container
        .read(accountSwitcherControllerProvider)
        .requireValue!;
    expect(failed.roster.activeId, 'one');
    expect(failed.roster.accounts, _roster.accounts);
    expect(failed.failure, isA<OfflineFailure>());
    expect(failed.retryId, 'two');
    sessions.selection = null;
    expect(
      await controller.select(failed.retryId!),
      AccountSelectionResult.switched,
    );
    final ready = container
        .read(accountSwitcherControllerProvider)
        .requireValue!;
    expect(ready.roster.activeId, 'two');
    expect(ready.failure, isNull);
    expect(sessions.selections, 2);
  });

  test('pending verification blocks duplicates and preserves selection until outcome', () async {
    final sessions = _Sessions();
    final result = Completer<AccountSelectionResult>();
    sessions.selection = (_) => result.future;
    final container = host(sessions);
    await container.read(accountSwitcherControllerProvider.future);
    final controller = container.read(
      accountSwitcherControllerProvider.notifier,
    );
    final pending = controller.select('two');
    expect(
      container
          .read(accountSwitcherControllerProvider)
          .requireValue!
          .roster
          .activeId,
      'one',
    );
    expect(await controller.select('one'), isNull);
    expect(sessions.selections, 1);
    result.complete(AccountSelectionResult.authenticationRequired);
    expect(await pending, AccountSelectionResult.authenticationRequired);
    expect(
      container
          .read(accountSwitcherControllerProvider)
          .requireValue!
          .roster
          .activeId,
      'one',
    );
  });

  test('account epoch change discards late selection and emits no navigation outcome', () async {
    final sessions = _Sessions();
    final result = Completer<AccountSelectionResult>();
    sessions.selection = (_) => result.future;
    final container = host(sessions);
    await container.read(accountSwitcherControllerProvider.future);
    final pending = container
        .read(accountSwitcherControllerProvider.notifier)
        .select('two');
    container
        .read(sessionScopeProvider.notifier)
        .advance('next-server-account');
    result.complete(AccountSelectionResult.switched);
    expect(await pending, isNull);
    await container.read(accountSwitcherControllerProvider.future);
    expect(
      container
          .read(accountSwitcherControllerProvider)
          .requireValue!
          .roster
          .activeId,
      'one',
    );
    expect(sessions.loads, 2);
  });

  test(
    'logout hides roster and suppresses a late successful selection',
    () async {
      final sessions = _Sessions();
      final result = Completer<AccountSelectionResult>();
      sessions.selection = (_) => result.future;
      final container = host(sessions);
      await container.read(accountSwitcherControllerProvider.future);
      final pending = container
          .read(accountSwitcherControllerProvider.notifier)
          .select('two');
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedOut);
      result.complete(AccountSelectionResult.switched);
      expect(await pending, isNull);
      expect(
        await container.read(accountSwitcherControllerProvider.future),
        isNull,
      );
      expect(
        container.read(accountSwitcherControllerProvider).requireValue,
        isNull,
      );
    },
  );
}
