import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_failure.dart';
import '../../core/time/clock.dart';
import '../../core/storage/account_json_store.dart';
import '../../features/auth/auth_session_data.dart';
import '../../features/games/games.dart';
import '../../features/missions/missions.dart';
import '../../features/help_center/help_center_data.dart';
import '../../features/notifications/notifications_data.dart';
import '../../features/player_profile/player_profile.dart';
import '../../features/shop/shop.dart';
import '../../shared/profile/profile.dart';
import '../../shared/session/session.dart';
import '../../shared/platform/identity_camera.dart';
import '../platform/session_recovery_store.dart';
import '../platform/transports.dart';
import '../platform/json_http_transport.dart';
import '../platform/session_cookie_store.dart';
import '../platform/remembered_account_sessions.dart';
import '../platform/webview_data_cleanup.dart';
import '../platform/isolated_session_transport.dart';
import '../platform/confirmed_logout_store.dart';
import '../platform/game_details_store.dart';
import '../platform/account_game_play_history.dart';
import '../platform/game_play_history_store.dart';
import '../platform/account_profile_media_cache.dart';
import '../platform/account_download_cache.dart';
import '../platform/account_reel_cache.dart';
import 'session_teardown.dart';

/// Development contract only. Production Users/checkout/push APIs are not
/// replaced by temporary mock endpoints. Every required step is actually called.
final devSessionLifecycleProvider = Provider.family<DevSessionLifecycle, Uri>(
  (ref, base) => DevSessionLifecycle(ref, base),
);

final devAccountLogoutProvider = Provider<Future<void> Function()?>(
  (_) => null,
);
final deletedRememberedAccountCleanupProvider =
    Provider<Future<void> Function(String)?>((_) => null);

final class DevSessionLifecycle {
  DevSessionLifecycle(this.ref, this.base) {
    teardown = SessionTeardown(
      additionalGuard: () =>
          ref.mounted &&
          (_credentialRevision == null ||
              transport.sessionRevision == _credentialRevision),
      currentScope: () => ref.read(sessionScopeProvider),
      cancelRequests: (_) => transport.cancelInFlight(),
      endGame: (_) async {
        await ref.read(identityCameraPortProvider)?.stopAll();
        await ref.read(activeGameSessionsProvider).endAll();
      },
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
      deleteAccountCache: (scope) async {
        final history = ref.read(accountGamePlayHistoryProvider);
        final reels = ref.read(accountReelCacheProvider);
        final media = ref.read(accountProfileMediaCacheProvider);
        await ref.read(gameDetailsRepositoryProvider).clear();
        final bookmarks = ref.read(gameBookmarkStoreProvider);
        // A confirmed logout has already revoked the session. Initializing
        // the bookmarks notifier can start a read with that revoked cookie.
        // Server bookmark state is reset when the session transition commits.
        if (_logoutReceipt == null || bookmarks is! ServerGameBookmarkStore) {
          await ref.read(gameBookmarksProvider.notifier).clear();
        }
        if (_deletionReceipt != null) {
          await history?.clear();
        } else {
          await history?.flushForSessionEnd();
        }
        await media?.clear();
        if (scope.userId case final accountId?) {
          bool current() =>
              ref.mounted &&
              ref.read(sessionScopeProvider) == scope &&
              transport.sessionRevision == _credentialRevision;
          await reels?.retire(canRemove: current);
          await _retireDownloadCache(accountId, current, () async => current());
          // The saved inbox belongs to the account being left (D-184).
          await JsonNotificationInboxCache(
            AccountJsonStore(
              ref.read(gameDetailsCacheStoreProvider),
              accountId,
            ),
          ).clear();
          // So does the saved Help Center copy, drafts and unsent messages.
          await JsonHelpCache(
            AccountJsonStore(
              ref.read(gameDetailsCacheStoreProvider),
              accountId,
            ),
          ).clear();
        }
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
  ConfirmedLogoutRecord? _logoutRecord;
  SessionScope? _logoutScope;
  ({
    String operation,
    SessionScope scope,
    int revision,
    String fingerprint,
    List<String> references,
  })?
  _deletionAttempt;
  AccountDeletionReceipt? _deletionReceipt;
  bool get _deletionCurrent {
    final attempt = _deletionAttempt;
    return attempt != null &&
        ref.mounted &&
        ref.read(sessionScopeProvider) == attempt.scope &&
        transport.sessionRevision == attempt.revision;
  }

  IoJsonTransport get transport => ref.read(devIoTransportProvider);
  HttpDevSessionClient get client => HttpDevSessionClient(transport, base);
  bool get current =>
      ref.mounted &&
      _logoutReceipt == null &&
      !_deletionCurrent &&
      (_lease?.canCommit ?? true);

  Future<bool> hasPending() async {
    if (_logoutReceipt != null) {
      return _logoutReceipt!.references.pending.isNotEmpty;
    }
    final identity = await client.current();
    final projection = await client.pendingReferences(
      await ref.read(pendingOperationJournalProvider).references(identity.id),
    );
    return projection.pending.isNotEmpty;
  }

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

  Future<void> _retireDownloadCache(
    String userId,
    bool Function() current,
    Future<bool> Function() canRemove,
  ) async {
    final directory = ref.read(accountDownloadDirectoryProvider);
    if (directory == null) return;
    await AccountDownloadCache(
      () => directory(userId),
      current: current,
    ).retireInactive(canRemove);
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
    ref.read(pendingOperationJournalProvider).activateVerified(identity.id);
    ref.read(sessionScopeProvider.notifier).advance(identity.id);
  }

  /// Publish the verified account before the entry route opens Home (D-354).
  Future<bool> activateSignIn() async {
    final scope = ref.read(sessionScopeProvider);
    final status = ref.read(sessionControllerProvider);
    final revision = transport.sessionRevision;
    bool current() =>
        ref.mounted &&
        transport.sessionRevision == revision &&
        ref.read(sessionControllerProvider) == status;
    try {
      final hasCredential = await transport.hasAuthCookie(base);
      if (!current() || ref.read(sessionScopeProvider) != scope) return false;
      // The existing credential-free development previews remain unscoped.
      if (!hasCredential) return scope.userId == null;
      final identity = await client.current();
      if (!current() || ref.read(sessionScopeProvider) != scope) return false;
      await restore(identity);
      return current() && ref.read(sessionScopeProvider).userId == identity.id;
    } on AppFailure {
      return false;
    }
  }

  Future<void> prepare({
    DevSessionIdentity? next,
    RememberedAccountSessionStore? remembered,
  }) async {
    if (_preparing || _lease != null || _deletionCurrent) {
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
    if (_preparing || (_deletionCurrent && _deletionReceipt == null)) {
      throw const BusinessFailure('account_change_in_progress');
    }
    _preparing = true;
    try {
      if (_logoutReceipt == null) {
        if (await ref.read(confirmedLogoutStoreProvider).load(base) != null) {
          throw const BusinessFailure('logout_recovery_in_progress');
        }
        final identity = await client.current();
        await restore(identity);
        final revision = transport.sessionRevision;
        final scope = ref.read(sessionScopeProvider);
        final fingerprint = await transport.credentialFingerprint();
        // D-237: no teardown before the actual logout request is confirmed.
        // The server unbinds push while its credentials are valid and returns
        // authoritative recovery references before revoking the session.
        final known = await ref
            .read(pendingOperationJournalProvider)
            .references(identity.id);
        if (transport.sessionRevision != revision ||
            ref.read(sessionScopeProvider) != scope) {
          throw const UnauthorizedFailure();
        }
        _logoutReceipt = await client.logoutForTeardown(known);
        _credentialRevision = revision;
        _logoutScope = scope;
        _logoutRecord = ConfirmedLogoutRecord(
          server: base,
          userId: identity.id,
          credentialFingerprint: fingerprint,
          pushUnbound: _logoutReceipt!.pushUnbound,
          pending: _logoutReceipt!.references.pending,
          resolved: _logoutReceipt!.references.resolved,
        );
        ref.read(accountLogoutCleanupProvider.notifier).update(true);
      }
      await _completeConfirmedLogout();
    } finally {
      _preparing = false;
    }
  }

  /// D-319: root captures account/credential context before the irreversible
  /// request and adopts only the matching server ACK. An uncertain network
  /// result retains one immutable operation; only its exact retry is allowed.
  Future<AccountDeletionReceipt> confirmDeletion(
    String operation,
    Future<AccountDeletionReceipt> Function(List<String>) send,
  ) async {
    if (_preparing || _lease != null) {
      throw const AccountDeletionFailure('account_change_in_progress');
    }
    _preparing = true;
    final completion = ref.read(accountDeletionCompletionProvider.notifier);
    try {
      if (_deletionAttempt != null &&
          !_deletionCurrent &&
          _deletionReceipt == null) {
        _deletionAttempt = null;
      }
      if (_deletionAttempt == null) {
        if (_logoutReceipt != null ||
            await ref.read(confirmedLogoutStoreProvider).load(base) != null) {
          throw const AccountDeletionFailure('cleanup_pending');
        }
        final scope = ref.read(sessionScopeProvider);
        final revision = transport.sessionRevision;
        if (scope.userId == null ||
            ref.read(sessionControllerProvider) != SessionStatus.signedIn) {
          throw const AccountDeletionFailure('unauthorized');
        }
        final fingerprint = await transport.credentialFingerprint();
        final known = await ref
            .read(pendingOperationJournalProvider)
            .references(scope.userId!);
        if (!ref.mounted ||
            ref.read(sessionScopeProvider) != scope ||
            transport.sessionRevision != revision) {
          throw const AccountDeletionFailure('account_changed');
        }
        _deletionAttempt = (
          operation: operation,
          scope: scope,
          revision: revision,
          fingerprint: fingerprint,
          references: List.unmodifiable(known),
        );
      }
      final attempt = _deletionAttempt!;
      if (attempt.operation != operation || !_deletionCurrent) {
        throw const AccountDeletionFailure('operation_pending');
      }
      completion.begin(attempt.scope, operation);
      final receipt = _deletionReceipt ?? await send(attempt.references);
      if (receipt.operationId != operation ||
          receipt.userId != attempt.scope.userId) {
        throw const FormatException('Deletion ACK account mismatch');
      }
      if (!_deletionCurrent) {
        // D-311/D-319: an independently verified newer candidate owns global
        // state now. Retire only this stale immutable receipt, never its cookie,
        // WebView, game or cache projection over the newer account.
        final stale = ConfirmedLogoutRecord(
          server: base,
          userId: receipt.userId,
          credentialFingerprint: attempt.fingerprint,
          pushUnbound: receipt.pushUnbound,
          pending: receipt.pending,
          resolved: receipt.resolved,
        );
        final store = ref.read(confirmedLogoutStoreProvider);
        await store.save(stale);
        await store.remove(stale);
        _deletionAttempt = null;
        throw const AccountDeletionFailure('account_changed');
      }
      _deletionReceipt = receipt;
      _logoutReceipt = DevLogoutReceipt(
        receipt.pushUnbound,
        DevPendingProjection(receipt.pending, receipt.resolved),
      );
      _logoutScope = attempt.scope;
      _credentialRevision = attempt.revision;
      _logoutRecord = ConfirmedLogoutRecord(
        server: base,
        userId: receipt.userId,
        credentialFingerprint: attempt.fingerprint,
        pushUnbound: receipt.pushUnbound,
        pending: receipt.pending,
        resolved: receipt.resolved,
        accountDeleted: true,
      );
      completion.confirmed(receipt);
      ref.read(accountLogoutCleanupProvider.notifier).update(true);
      await _completeConfirmedLogout();
      return receipt;
    } on AccountDeletionFailure {
      if (_deletionReceipt == null &&
          (_deletionAttempt == null ||
              _deletionAttempt!.operation == operation)) {
        _deletionAttempt = null;
        if (ref.read(accountDeletionCompletionProvider).operationId ==
            operation) {
          completion.clear();
        }
      }
      rethrow;
    } catch (_) {
      if (ref.mounted &&
          _deletionAttempt != null &&
          ref.read(accountDeletionCompletionProvider).operationId ==
              operation) {
        if (_deletionReceipt == null) {
          completion.uncertain();
        } else {
          completion.cleanupFailed();
        }
      }
      rethrow;
    } finally {
      _preparing = false;
    }
  }

  Future<void> _completeConfirmedLogout() async {
    // D-241/D-319: retain the receipt across local failures. No authentication
    // request is made on Retry because the server session is already revoked.
    if (transport.sessionRevision != _credentialRevision ||
        ref.read(sessionScopeProvider) != _logoutScope) {
      throw const UnauthorizedFailure();
    }
    // D-311: write the confirmed receipt before any local teardown. Retry
    // writes the same immutable record; never send another logout request.
    await ref.read(confirmedLogoutStoreProvider).save(_logoutRecord!);
    if (_deletionReceipt != null) {
      await ref
          .read(deletedRememberedAccountCleanupProvider)
          ?.call(_deletionReceipt!.userId);
    }
    _lease ??= await teardown.prepare(_logoutScope!);
    final beforeClear = _credentialRevision!;
    try {
      await transport.clearSession();
      await ref.read(confirmedLogoutStoreProvider).remove(_logoutRecord!);
    } catch (_) {
      // clearSession invalidates memory before awaiting durable deletion.
      // Track only our own expected increment so Retry cannot erase another
      // session installed independently during recovery.
      if (transport.sessionRevision == beforeClear + 1) {
        _credentialRevision = beforeClear + 1;
      }
      rethrow;
    }
    commit(null);
    _logoutReceipt = null;
    _logoutRecord = null;
    _logoutScope = null;
    ref.read(accountLogoutCleanupProvider.notifier).update(false);
    final deleted = _deletionReceipt;
    _deletionReceipt = null;
    _deletionAttempt = null;
    if (deleted != null) {
      ref.read(accountDeletionCompletionProvider.notifier).complete(deleted);
    }
  }

  /// Cold-start local replay only. A cached receipt never publishes the old
  /// user, signs in, repeats logout, or calls a financial/authenticated API.
  Future<void> recoverConfirmedLogout() async {
    if (_preparing || _logoutReceipt != null) {
      throw const BusinessFailure('account_change_in_progress');
    }
    _preparing = true;
    try {
      final store = ref.read(confirmedLogoutStoreProvider);
      final record = await store.load(base);
      if (record == null) return;
      await transport.ready;
      final origin = ref.read(sessionScopeProvider);
      final revision = transport.sessionRevision;
      final fingerprints = {
        record.credentialFingerprint,
        IoJsonTransport.emptyCredentialFingerprint,
      };
      bool guestUnchanged() =>
          ref.mounted &&
          origin.userId == null &&
          ref.read(sessionScopeProvider) == origin &&
          ref.read(sessionControllerProvider) == SessionStatus.signedOut &&
          transport.sessionRevision == revision;
      Future<bool> canClearGlobal() async =>
          guestUnchanged() &&
          fingerprints.contains(await transport.credentialFingerprint()) &&
          guestUnchanged();
      Future<bool> retireIfSuperseded() async {
        if (!ref.mounted) throw const UnauthorizedFailure();
        if (await canClearGlobal()) return false;
        // D-311: a newer verified candidate may already have prepared cache
        // and financial state before publishing its scope. Retire only this
        // stale cleanup receipt; never replay its projection over that data.
        await store.remove(record);
        return true;
      }

      if (await retireIfSuperseded()) return;
      if (await canClearGlobal()) {
        await transport.cancelInFlight();
        if (await canClearGlobal()) {
          await ref.read(identityCameraPortProvider)?.stopAll();
        }
        if (await canClearGlobal()) {
          await ref.read(activeGameSessionsProvider).endAll();
        }
        if (await canClearGlobal()) {
          await ref.read(webViewDataCleanupProvider).clear();
        }
      }
      if (await retireIfSuperseded()) return;
      bool sameUserAlreadyActive() =>
          ref.read(sessionScopeProvider).userId == record.userId &&
          ref.read(sessionControllerProvider) == SessionStatus.signedIn;
      // Never purge freshly activated data for an independently newer login
      // to the same user. Other old namespaces are safe to retire separately.
      if (!sameUserAlreadyActive()) {
        await ref
            .read(pushUnbindRetryProvider)
            .set(record.userId, !record.pushUnbound);
        if (await retireIfSuperseded()) return;
        final cache = AccountJsonStore(
          ref.read(gameDetailsCacheStoreProvider),
          record.userId,
        );
        // D-375: legacy history must migrate before disposable-cache cleanup.
        // The receipt distinguishes a normal exit from confirmed deletion.
        final durable = ref.read(gamePlayHistoryStoreProvider);
        final history = AccountGamePlayHistory(
          durable == null ? cache : AccountJsonStore(durable, record.userId),
          legacy: durable == null ? null : cache,
          clock: ref.read(clockProvider),
          elapsed: () => Duration.zero,
          current: guestUnchanged,
        );
        if (record.accountDeleted) {
          await history.clear();
        } else {
          await history.flushForSessionEnd();
        }
        for (final key in await cache.keys()) {
          if (await retireIfSuperseded()) return;
          if (sameUserAlreadyActive()) break;
          if (!record.accountDeleted &&
              key == AccountGamePlayHistory.storageKey) {
            continue;
          }
          await cache.delete(key);
        }
        if (await retireIfSuperseded()) return;
        try {
          await _retireDownloadCache(
            record.userId,
            guestUnchanged,
            canClearGlobal,
          );
        } on StateError {
          if (await retireIfSuperseded()) return;
          rethrow;
        }
        if (await retireIfSuperseded()) return;
        if (!sameUserAlreadyActive()) {
          await ref
              .read(pendingOperationJournalProvider)
              .reconcile(
                record.userId,
                pending: record.pending,
                resolved: record.resolved,
                suspend: true,
              );
        }
      }
      final cleared = await transport.clearSessionIfFingerprint(
        fingerprints,
        canCommit: guestUnchanged,
      );
      await store.remove(record);
      if (cleared &&
          ref.mounted &&
          ref.read(sessionScopeProvider) == origin &&
          ref.read(sessionControllerProvider) == SessionStatus.signedOut &&
          transport.sessionRevision == revision + 1) {
        ref.read(pendingOperationJournalProvider).activateVerified(null);
        ref.read(sessionScopeProvider.notifier).advance(null);
      }
    } finally {
      _preparing = false;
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
