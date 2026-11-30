import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/lifecycle/session_teardown.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/session/session_scope.dart';

void main() {
  test('ordered preparation preserves pending financial records and publishes scope only at commit', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(sessionScopeProvider.notifier).advance('account-a');
    final origin = container.read(sessionScopeProvider);
    final events = <String>[];
    final cache = {'account-a': 'private-cache', 'account-b': 'other-cache'};
    final pending = {'account-a': 'server-payment-reference'};
    final suspended = <String>{};
    final teardown = SessionTeardown(
      currentScope: () => container.read(sessionScopeProvider),
      cancelRequests: (scope) async => events.add('cancel'),
      endGame: (scope) async => events.add('end'),
      clearWebData: (scope) async => events.add('web'),
      unbindPush: (scope) async => events.add('push'),
      rememberPushUnbindFailure: (scope) async => events.add('retry-push'),
      deleteAccountCache: (scope) async {
        events.add('cache');
        cache.remove(scope.userId);
      },
      suspendPendingOperations: (scope) async {
        events.add('suspend');
        suspended.add(scope.userId!);
      },
      advanceScope: (next) {
        events.add('scope');
        container.read(sessionScopeProvider.notifier).advance(next);
      },
    );
    final prepared = await teardown.prepare(origin);
    expect(events, ['cancel', 'end', 'web', 'push', 'cache', 'suspend']);
    expect(container.read(sessionScopeProvider), origin);
    expect(cache, {'account-b': 'other-cache'});
    expect(pending, {'account-a': 'server-payment-reference'});
    expect(suspended, {'account-a'});
    expect(prepared.canCommit, isTrue);
    prepared.commit('account-b');
    expect(events.last, 'scope');
    expect(
      container.read(sessionScopeProvider),
      SessionScope(userId: 'account-b', sessionEpoch: origin.sessionEpoch + 1),
    );
    expect(prepared.canCommit, isFalse);
    expect(
      () => prepared.commit('account-a'),
      throwsA(isA<UnauthorizedFailure>()),
    );
  });

  for (final failureStep in ['game', 'web', 'cache', 'suspend']) {
    test(
      '$failureStep failure leaves the scope unpublished and releases preparation',
      () async {
        var scope = const SessionScope(userId: 'account-a', sessionEpoch: 1);
        var fail = true;
        final events = <String>[];
        Future<void> step(String name) async {
          events.add(name);
          if (fail && name == failureStep) {
            throw StateError('Controlled hook failure');
          }
        }

        final teardown = SessionTeardown(
          currentScope: () => scope,
          cancelRequests: (_) => step('cancel'),
          endGame: (_) => step('game'),
          clearWebData: (_) => step('web'),
          unbindPush: (_) => step('push'),
          rememberPushUnbindFailure: (_) => step('retry-push'),
          deleteAccountCache: (_) => step('cache'),
          suspendPendingOperations: (_) => step('suspend'),
          advanceScope: (next) => scope = SessionScope(
            userId: next,
            sessionEpoch: scope.sessionEpoch + 1,
          ),
        );
        await expectLater(teardown.prepare(scope), throwsStateError);
        expect(scope.sessionEpoch, 1);
        expect(events, contains(failureStep));
        fail = false;
        final retry = await teardown.prepare(scope);
        retry.commit(null);
        expect(scope.userId, isNull);
        expect(scope.sessionEpoch, 2);
      },
    );
  }
  test('push network failure records retry then continues; a stale preparation cannot commit', () async {
    var scope = const SessionScope(userId: 'account-a', sessionEpoch: 1);
    final events = <String>[];
    final gate = Completer<void>();
    final teardown = SessionTeardown(
      currentScope: () => scope,
      cancelRequests: (_) async {},
      endGame: (_) async {},
      clearWebData: (_) async {},
      unbindPush: (_) async => throw const OfflineFailure(),
      rememberPushUnbindFailure: (_) async => events.add('retry-push'),
      deleteAccountCache: (_) async => gate.future,
      suspendPendingOperations: (_) async => events.add('suspend'),
      advanceScope: (next) => scope = SessionScope(
        userId: next,
        sessionEpoch: scope.sessionEpoch + 1,
      ),
    );
    final preparing = teardown.prepare(scope);
    await Future<void>.delayed(Duration.zero);
    expect(events, ['retry-push']);
    scope = const SessionScope(userId: 'account-b', sessionEpoch: 2);
    gate.complete();
    await expectLater(preparing, throwsA(isA<UnauthorizedFailure>()));
    expect(events, ['retry-push']);
  });
  test('prepared lease excludes parallel account changes and abort publishes no new user', () async {
    var scope = const SessionScope(userId: 'account-a', sessionEpoch: 1);
    Future<void> step(SessionScope _) async {}
    final teardown = SessionTeardown(
      currentScope: () => scope,
      cancelRequests: step,
      endGame: step,
      clearWebData: step,
      unbindPush: step,
      rememberPushUnbindFailure: step,
      deleteAccountCache: step,
      suspendPendingOperations: step,
      advanceScope: (next) => scope = SessionScope(
        userId: next,
        sessionEpoch: scope.sessionEpoch + 1,
      ),
    );
    final first = await teardown.prepare(scope);
    await expectLater(teardown.prepare(scope), throwsA(isA<BusinessFailure>()));
    first.abort();
    expect(scope.sessionEpoch, 1);
    final next = await teardown.prepare(scope);
    scope = const SessionScope(userId: 'account-b', sessionEpoch: 2);
    expect(next.canCommit, isFalse);
    expect(() => next.commit('account-a'), throwsA(isA<UnauthorizedFailure>()));
    next.abort();
  });
}
