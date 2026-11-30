import '../../core/errors/app_failure.dart';
import '../../shared/session/session_scope.dart';

/// Required architecture10.4 steps, supplied by the actual composition root.
/// No default no-op hooks: constructing this transaction cannot certify absent
/// game/WebView/push/cache/checkout integrations. Credentials are not inputs.
final class SessionTeardown {
  SessionTeardown({
    required this.currentScope,
    required this.cancelRequests,
    required this.endGame,
    required this.clearWebData,
    required this.unbindPush,
    required this.rememberPushUnbindFailure,
    required this.deleteAccountCache,
    required this.suspendPendingOperations,
    required this.advanceScope,
    this.additionalGuard,
  });
  final SessionScope Function() currentScope;
  final Future<void> Function(SessionScope scope) cancelRequests,
      endGame,
      clearWebData,
      unbindPush,
      rememberPushUnbindFailure,
      deleteAccountCache,
      suspendPendingOperations;
  final void Function(String? nextUserId) advanceScope;
  final bool Function()? additionalGuard;
  PreparedSessionChange? _prepared;
  bool _preparing = false;

  Future<PreparedSessionChange> prepare(SessionScope expected) async {
    if (_preparing || _prepared != null) {
      throw const BusinessFailure('account_change_in_progress');
    }
    _requireCurrent(expected);
    _preparing = true;
    try {
      for (final step in [cancelRequests, endGame, clearWebData]) {
        await step(expected);
        _requireCurrent(expected);
      }
      try {
        await unbindPush(expected);
      } on AppFailure {
        await rememberPushUnbindFailure(expected);
      } on Exception {
        await rememberPushUnbindFailure(expected);
      }
      _requireCurrent(expected);
      await deleteAccountCache(expected);
      _requireCurrent(expected);
      await suspendPendingOperations(expected);
      _requireCurrent(expected);
      return _prepared = PreparedSessionChange._(this, expected);
    } finally {
      _preparing = false;
    }
  }

  void _requireCurrent(SessionScope expected) {
    if (currentScope() != expected || !(additionalGuard?.call() ?? true)) {
      throw const UnauthorizedFailure();
    }
  }
}

/// A single-owner transition lease. The caller first adopts the server-verified
/// credentials (or clears them for Auth), then publishes the new scope last.
/// Publishing the scope before adoption could fetch old-user data under a new
/// user's cache namespace. Abort releases the lease without publishing a user.
final class PreparedSessionChange {
  PreparedSessionChange._(this._owner, this.origin);
  final SessionTeardown _owner;
  final SessionScope origin;
  bool get canCommit =>
      identical(_owner._prepared, this) &&
      _owner.currentScope() == origin &&
      (_owner.additionalGuard?.call() ?? true);
  void commit(String? nextUserId) {
    if (!canCommit) throw const UnauthorizedFailure();
    if (nextUserId != null && nextUserId.isEmpty) {
      throw ArgumentError('A supplied verified user id must not be empty');
    }
    _owner.advanceScope(nextUserId);
    _owner._prepared = null;
  }

  void abort() {
    if (identical(_owner._prepared, this)) _owner._prepared = null;
  }
}
