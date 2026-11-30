import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_failure.dart';
import '../../features/auth/auth_session_data.dart';
import '../../features/games/games.dart';
import '../../features/missions/missions.dart';
import '../../features/player_profile/player_profile.dart';
import '../../features/shop/shop.dart';
import '../../shared/profile/profile.dart';
import '../../shared/session/session.dart';
import '../platform/session_recovery_store.dart';
import '../platform/transports.dart';
import '../platform/json_http_transport.dart';
import '../platform/session_cookie_store.dart';
import '../platform/remembered_account_sessions.dart';
import '../platform/webview_data_cleanup.dart';
import '../platform/isolated_session_transport.dart';
import 'session_teardown.dart';

/// Development contract only. Production Users/checkout/push APIs are not
/// replaced by temporary mock endpoints. Every required step is actually called.
final devSessionLifecycleProvider = Provider.family<DevSessionLifecycle, Uri>(
  (ref, base) => DevSessionLifecycle(ref, base),
);

final devAccountLogoutProvider = Provider<Future<void> Function()?>(
  (_) => null,
);

final class DevSessionLifecycle {
  DevSessionLifecycle(this.ref, this.base) {
    teardown = SessionTeardown(
      additionalGuard: () =>
          ref.mounted &&
          (_credentialRevision == null ||
              transport.sessionRevision == _credentialRevision),
      currentScope: () => ref.read(sessionScopeProvider),
      cancelRequests: (_) => transport.cancelInFlight(),
      endGame: (_) => ref.read(activeGameSessionsProvider).endAll(),
      clearWebData: (_) => ref.read(webViewDataCleanupProvider).clear(),
      unbindPush: (scope) async {
        if (_logoutReceipt != null) {
          if (!_logoutReceipt!.pushUnbound) throw const ServerFailure();
        } else {
          await client.unbindPush();
        }
        await ref.read(pushUnbindRetryProvider).set(scope.userId!, false);
      },
      rememberPushUnbindFailure: (scope) =>
          ref.read(pushUnbindRetryProvider).set(scope.userId!, true),
      deleteAccountCache: (_) async {
        await ref.read(gameDetailsRepositoryProvider).clear();
        await ref.read(gameBookmarksProvider.notifier).clear();
      },
      suspendPendingOperations: (scope) =>
          _pending(scope.userId!, suspend: true),
      advanceScope: (id) => ref.read(sessionScopeProvider.notifier).advance(id),
    );
  }
  final Ref ref;
  final Uri base;
  late final SessionTeardown teardown;
  PreparedSessionChange? _lease;
  bool _preparing = false;
  int? _credentialRevision;
  DevLogoutReceipt? _logoutReceipt;
  IoJsonTransport get transport => ref.read(jsonHttpTransportProvider);
  HttpDevSessionClient get client => HttpDevSessionClient(transport, base);
  bool get current => ref.mounted && (_lease?.canCommit ?? true);

  Future<void> _pending(String id, {required bool suspend}) async {
    final journal = ref.read(pendingOperationJournalProvider);
    final known = await journal.references(id);
    final projection =
        _logoutReceipt?.references ?? await client.pendingReferences(known);
    await journal.reconcile(
      id,
      pending: projection.pending,
      resolved: projection.resolved,
      suspend: suspend,
    );
  }

  Future<void> restore(DevSessionIdentity identity) async {
    final scope = ref.read(sessionScopeProvider);
    if (scope.userId == identity.id) return;
    final revision = transport.sessionRevision;
    final retry = ref.read(pushUnbindRetryProvider);
    if (await retry.contains(identity.id)) {
      try {
        await client.unbindPush();
        await retry.set(identity.id, false);
      } on AppFailure {
        // A durable retry remains; no fake unbind confirmation.
      }
    }
    await _pending(identity.id, suspend: false);
    if (!ref.mounted ||
        transport.sessionRevision != revision ||
        ref.read(sessionScopeProvider) != scope) {
      throw const UnauthorizedFailure();
    }
    ref.read(sessionScopeProvider.notifier).advance(identity.id);
  }

  Future<void> prepare({
    DevSessionIdentity? next,
    RememberedAccountSessionStore? remembered,
  }) async {
    if (_preparing || _lease != null) {
      throw const BusinessFailure('account_change_in_progress');
    }
    _preparing = true;
    try {
      final revision = transport.sessionRevision;
      final identity = await client.current();
      await restore(identity);
      if (next != null) {
        final record = (await remembered!.read())
            .where((saved) => saved.identity.id == next.id)
            .first;
        final cookies = MemorySessionCookieStore();
        await cookies.writeAll(record.cookies);
        final candidate = ref.read(isolatedSessionTransportProvider)(cookies);
        try {
          final candidateClient = HttpDevSessionClient(candidate, base);
          final retry = ref.read(pushUnbindRetryProvider);
          if (await retry.contains(next.id)) {
            try {
              await candidateClient.unbindPush();
              await retry.set(next.id, false);
            } on AppFailure {
              // Retry stays durable for the next activation of this account.
            }
          }
          final journal = ref.read(pendingOperationJournalProvider);
          final projection = await HttpDevSessionClient(
            candidate,
            base,
          ).pendingReferences(await journal.references(next.id));
          await journal.reconcile(
            next.id,
            pending: projection.pending,
            resolved: projection.resolved,
            suspend: true,
          );
        } finally {
          candidate.close();
        }
      }
      if (!ref.mounted || transport.sessionRevision != revision) {
        throw const UnauthorizedFailure();
      }
      _credentialRevision = revision;
      _lease = await teardown.prepare(ref.read(sessionScopeProvider));
    } finally {
      _preparing = false;
    }
  }

  void abort() {
    final lease = _lease;
    if (lease != null &&
        ref.mounted &&
        transport.sessionRevision == _credentialRevision &&
        ref.read(sessionScopeProvider) == lease.origin) {
      ref
          .read(pendingOperationJournalProvider)
          .activateVerified(lease.origin.userId);
    }
    _lease?.abort();
    _lease = null;
    _credentialRevision = null;
  }

  Future<void> logout() async {
    if (_preparing || _lease != null) {
      throw const BusinessFailure('account_change_in_progress');
    }
    _preparing = true;
    var prepared = false;
    try {
      final identity = await client.current();
      await restore(identity);
      final revision = transport.sessionRevision;
      final scope = ref.read(sessionScopeProvider);
      // D-237: no teardown before the actual logout request is confirmed.
      // The server unbinds push while its credentials are valid and returns
      // authoritative recovery references before revoking the session.
      final known = await ref
          .read(pendingOperationJournalProvider)
          .references(identity.id);
      _logoutReceipt = await client.logoutForTeardown(known);
      _credentialRevision = revision;
      _lease = await teardown.prepare(scope);
      prepared = true;
      try {
        await transport.clearSession();
      } finally {
        // Server logout is confirmed; local-store failure cannot keep private
        // presentation signed in against revoked credentials.
        commit(null);
      }
    } finally {
      _preparing = false;
      _logoutReceipt = null;
      if (prepared) abort();
    }
  }

  void commit(DevSessionIdentity? identity) {
    final lease = _lease;
    if (lease == null) throw StateError('Session transition was not prepared');
    if (_credentialRevision == null ||
        transport.sessionRevision != _credentialRevision! + 1) {
      throw const UnauthorizedFailure();
    }
    _credentialRevision = transport.sessionRevision;
    if (!lease.canCommit) throw const UnauthorizedFailure();
    ref.read(pendingOperationJournalProvider).activateVerified(identity?.id);
    // No awaited work after adopting credentials. Publish scope last, then
    // synchronously invalidate legacy readers which do not yet watch it.
    lease.commit(identity?.id);
    _lease = null;
    _credentialRevision = null;
    ref.read(gamesAccountEpochProvider.notifier).advance();
    ref.read(profileSelectionProvider.notifier).clear();
    ref.invalidate(accountMenuDataProvider);
    ref.invalidate(questsRepositoryProvider);
    ref.invalidate(shopRepositoryProvider);
    if (identity == null) {
      ref
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedOut);
    }
  }
}
