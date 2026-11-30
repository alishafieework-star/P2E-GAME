import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';

class _ProfileRepository implements ProfileRepository {
  final responses = <Completer<Result<Profile>>>[];
  @override
  Future<Result<Profile>> current() {
    final response = Completer<Result<Profile>>();
    responses.add(response);
    return response.future;
  }
}

class _BalanceRepository implements BalanceRepository {
  final responses = <Completer<Result<Balance>>>[];
  @override
  Future<Result<Balance>> current() {
    final response = Completer<Result<Balance>>();
    responses.add(response);
    return response.future;
  }
}

class _Menu implements AccountMenuGateway {
  final responses = <Completer<AccountMenuData>>[];
  @override
  Future<AccountMenuData> load() {
    final response = Completer<AccountMenuData>();
    responses.add(response);
    return response.future;
  }

  @override
  Future<AccountMenuData> save(AccountMenuData values) =>
      throw StateError('Unused');
}

void main() {
  test('epoch rebuilds profile, balance and account read while late old responses cannot win', () async {
    final profiles = _ProfileRepository(),
        balances = _BalanceRepository(),
        menu = _Menu();
    final container = ProviderContainer(
      overrides: [
        profileRepositoryProvider.overrideWithValue(profiles),
        balanceRepositoryProvider.overrideWithValue(balances),
        accountMenuGatewayProvider.overrideWithValue(menu),
      ],
    );
    addTearDown(container.dispose);
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    container.read(sessionScopeProvider.notifier).advance('account-a');
    final profileSubscription = container.listen(profileProvider, (_, _) {});
    final balanceSubscription = container.listen(balanceProvider, (_, _) {});
    final menuSubscription = container.listen(
      accountMenuContentProvider,
      (_, _) {},
    );
    addTearDown(profileSubscription.close);
    addTearDown(balanceSubscription.close);
    addTearDown(menuSubscription.close);
    await container.pump();
    expect(
      (
        profiles.responses.length,
        balances.responses.length,
        menu.responses.length,
      ),
      (1, 1, 1),
    );
    container.read(sessionScopeProvider.notifier).advance('account-b');
    await container.pump();
    expect(
      (
        profiles.responses.length,
        balances.responses.length,
        menu.responses.length,
      ),
      (2, 2, 2),
    );
    profiles.responses.last.complete(
      const Success(Profile(displayName: 'Account B')),
    );
    balances.responses.last.complete(
      const Success(Balance(points: 22, coins: 33)),
    );
    menu.responses.last.complete({'username': 'account_b'});
    await container.read(profileProvider.future);
    await container.read(balanceProvider.future);
    await container.read(accountMenuDataProvider.future);
    profiles.responses.first.complete(
      const Success(Profile(displayName: 'Private A')),
    );
    balances.responses.first.complete(
      const Success(Balance(points: 999, coins: 999)),
    );
    menu.responses.first.complete({'username': 'private_a'});
    await container.pump();
    expect(
      container.read(profileProvider).requireValue.displayName,
      'Account B',
    );
    expect(container.read(balanceProvider).requireValue.points, 22);
    expect(
      container.read(accountMenuContentProvider).requireValue?.username,
      'account_b',
    );
  });
  test('account-bound profile selection clears with epoch, even when signedIn status is unchanged', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    container.read(sessionScopeProvider.notifier).advance('account-a');
    container
        .read(profileSelectionProvider.notifier)
        .apply(const Profile(displayName: 'Private A avatar'));
    expect(
      container.read(profileSelectionProvider)?.displayName,
      'Private A avatar',
    );
    container.read(sessionScopeProvider.notifier).advance('account-b');
    expect(container.read(profileSelectionProvider), isNull);
    expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
  });
}
