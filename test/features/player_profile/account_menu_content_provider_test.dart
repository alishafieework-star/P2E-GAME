import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_menu_data.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_menu_providers.dart';
import 'package:mygame_p2e/shared/session/session.dart';

class _PendingGateway implements AccountMenuGateway {
  final response = Completer<AccountMenuData>();
  int calls = 0;
  @override
  Future<AccountMenuData> load() {
    calls++;
    return response.future;
  }

  @override
  Future<AccountMenuData> save(AccountMenuData values) =>
      Future.error(StateError('Unused by read tests'));
}

void main() {
  ProviderContainer host(_PendingGateway gateway, {bool signedIn = true}) {
    final container = ProviderContainer(
      overrides: [accountMenuGatewayProvider.overrideWithValue(gateway)],
    );
    addTearDown(container.dispose);
    if (signedIn) {
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
    }
    final listener = container.listen(accountMenuContentProvider, (_, _) {});
    addTearDown(listener.close);
    return container;
  }

  test('signed-out projection never starts an authenticated read', () async {
    final gateway = _PendingGateway();
    final container = host(gateway, signedIn: false);
    await container.read(accountMenuDataProvider.future);
    expect(gateway.calls, 0);
    expect(container.read(accountMenuContentProvider).value, isNull);
  });

  test('typed and legacy consumers share exactly one server read', () async {
    final gateway = _PendingGateway();
    final container = host(gateway);
    gateway.response.complete({'username': 'Account A', 'level': 0});
    await container.read(accountMenuDataProvider.future);
    final typed = container.read(accountMenuContentProvider).requireValue!;
    expect(typed.username, 'Account A');
    expect(typed.level, 0);
    expect(typed.walletMinor, isNull);
    expect(gateway.calls, 1);
  });

  test(
    'logout prevents a late previous-account response from reappearing',
    () async {
      final gateway = _PendingGateway();
      final container = host(gateway);
      await container.pump();
      expect(gateway.calls, 1);
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedOut);
      await container.read(accountMenuDataProvider.future);
      gateway.response.complete({'username': 'Previous account'});
      await container.pump();
      expect(container.read(accountMenuContentProvider).requireValue, isNull);
    },
  );

  test('replacement request wins when the old account responds last', () async {
    final first = _PendingGateway();
    final container = host(first);
    await container.pump();
    final next = _PendingGateway();
    container.updateOverrides([
      accountMenuGatewayProvider.overrideWithValue(next),
    ]);
    next.response.complete({'username': 'New account'});
    await container.read(accountMenuDataProvider.future);
    first.response.complete({'username': 'Previous account'});
    await container.pump();
    expect(
      container.read(accountMenuContentProvider).requireValue!.username,
      'New account',
    );
    expect(first.calls, 1);
    expect(next.calls, 1);
  });

  test(
    'malformed fields remain errors instead of zero or private diagnostics',
    () async {
      final gateway = _PendingGateway();
      final container = host(gateway);
      gateway.response.complete({'level': 'private-rejected-value'});
      await container.read(accountMenuDataProvider.future);
      final result = container.read(accountMenuContentProvider);
      expect(result.hasError, isTrue);
      expect(result.error, isA<FormatException>());
      expect(
        result.error.toString(),
        isNot(contains('private-rejected-value')),
      );
    },
  );

  test(
    'replacement loading/error never carries the previous account value',
    () async {
      final first = _PendingGateway();
      final container = host(first);
      first.response.complete({'username': 'Previous account'});
      await container.read(accountMenuDataProvider.future);
      expect(
        container.read(accountMenuContentProvider).requireValue!.username,
        'Previous account',
      );
      final next = _PendingGateway();
      container.updateOverrides([
        accountMenuGatewayProvider.overrideWithValue(next),
      ]);
      await container.pump();
      expect(container.read(accountMenuContentProvider).isLoading, isTrue);
      expect(container.read(accountMenuContentProvider).value, isNull);
      final request = container.read(accountMenuDataProvider.future);
      next.response.completeError(StateError('Unavailable'));
      await expectLater(request, throwsStateError);
      expect(container.read(accountMenuContentProvider).hasError, isTrue);
      expect(container.read(accountMenuContentProvider).value, isNull);
    },
  );
}
