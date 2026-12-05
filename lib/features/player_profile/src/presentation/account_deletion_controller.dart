import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/session/session.dart';
import '../domain/account_deletion.dart';

final accountDeletionGatewayProvider = Provider<AccountDeletionGateway?>(
  (_) => null,
);
final accountDeletionCleanupRetryProvider = Provider<Future<void> Function()?>(
  (_) => null,
);

enum DeletionCompletionStatus {
  idle,
  confirming,
  uncertain,
  cleanupPending,
  cleanupFailed,
  complete,
}

final class DeletionCompletionState {
  const DeletionCompletionState(
    this.status, {
    this.origin,
    this.operationId,
    this.receipt,
  });
  final DeletionCompletionStatus status;
  final SessionScope? origin;
  final String? operationId;
  final AccountDeletionReceipt? receipt;
  bool get confirmed => receipt != null;
  bool get uncertain => status == DeletionCompletionStatus.uncertain;
}

/// Root-owned handoff. No cached flag authenticates a user or authorizes delete.
class DeletionCompletion extends Notifier<DeletionCompletionState> {
  @override
  DeletionCompletionState build() {
    ref.listen(sessionScopeProvider, (_, next) {
      if (state.origin != null && next.userId != null && next != state.origin) {
        clear();
      }
    });
    return const DeletionCompletionState(DeletionCompletionStatus.idle);
  }

  void begin(SessionScope scope, String operation) =>
      state = DeletionCompletionState(
        DeletionCompletionStatus.confirming,
        origin: scope,
        operationId: operation,
      );
  void uncertain() => state = DeletionCompletionState(
    DeletionCompletionStatus.uncertain,
    origin: state.origin,
    operationId: state.operationId,
  );
  void confirmed(AccountDeletionReceipt receipt) =>
      state = DeletionCompletionState(
        DeletionCompletionStatus.cleanupPending,
        origin: state.origin,
        operationId: receipt.operationId,
        receipt: receipt,
      );
  void cleanupFailed() => state = DeletionCompletionState(
    DeletionCompletionStatus.cleanupFailed,
    origin: state.origin,
    operationId: state.operationId,
    receipt: state.receipt,
  );
  void complete(AccountDeletionReceipt receipt) =>
      state = DeletionCompletionState(
        DeletionCompletionStatus.complete,
        origin: state.origin,
        operationId: receipt.operationId,
        receipt: receipt,
      );
  void clear() =>
      state = const DeletionCompletionState(DeletionCompletionStatus.idle);
}

final accountDeletionCompletionProvider =
    NotifierProvider<DeletionCompletion, DeletionCompletionState>(
      DeletionCompletion.new,
    );

final class AccountDeletionState {
  const AccountDeletionState({
    this.options,
    this.reason,
    this.channel,
    this.challenge,
    this.receipt,
    this.busy = false,
    this.error,
    this.confirmationUncertain = false,
    this.deliveryUncertain = false,
  });
  final AccountDeletionOptions? options;
  final AccountDeletionReason? reason;
  final AccountDeletionChannel? channel;
  final AccountDeletionChallenge? challenge;
  final AccountDeletionReceipt? receipt;
  final bool busy, confirmationUncertain, deliveryUncertain;
  final String? error;
  bool get canLeave => !busy && !confirmationUncertain;
}

class AccountDeletionController extends Notifier<AccountDeletionState> {
  AccountDeletionRequest? _request;
  int _generation = 0;
  ({AccountDeletionReason reason, AccountDeletionChannel channel, String id})?
  _sending;
  ({String challenge, String code, String operation})? _submission;

  @override
  AccountDeletionState build() {
    ref.watch(sessionScopeProvider);
    ref.watch(sessionControllerProvider);
    ref.watch(accountDeletionGatewayProvider);
    _generation++;
    _sending = null;
    _submission = null;
    ref.onDispose(() => _request?.cancel());
    return const AccountDeletionState();
  }

  String _nonce() =>
      base64UrlEncode(List.generate(24, (_) => Random.secure().nextInt(256)))
          .replaceAll('=', '');
  bool _current(int generation, SessionScope scope) =>
      ref.mounted &&
      generation == _generation &&
      ref.read(sessionScopeProvider) == scope &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn;
  AccountDeletionGateway? get _gateway =>
      ref.read(sessionControllerProvider) == SessionStatus.signedIn
      ? ref.read(accountDeletionGatewayProvider)
      : null;
  AccountDeletionRequest _next() {
    _request?.cancel();
    return _request = AccountDeletionRequest();
  }

  Future<bool> begin() async {
    if (state.busy || state.confirmationUncertain) return false;
    final gateway = _gateway;
    if (gateway == null) return false;
    final scope = ref.read(sessionScopeProvider), generation = ++_generation;
    _sending = null;
    _submission = null;
    state = const AccountDeletionState(busy: true);
    try {
      final options = await gateway.options(_next());
      if (!_current(generation, scope)) return false;
      state = AccountDeletionState(
        options: options,
        reason: options.defaultReason,
        channel: options.defaultChannel,
      );
      return true;
    } on Object {
      if (_current(generation, scope)) {
        state = const AccountDeletionState(error: 'request_failed');
      }
      return false;
    }
  }

  void selectReason(AccountDeletionReason reason) {
    if (state.busy ||
        state.confirmationUncertain ||
        !(state.options?.reasons.contains(reason) ?? false)) {
      return;
    }
    _sending = null;
    state = AccountDeletionState(
      options: state.options,
      reason: reason,
      channel: state.channel,
    );
  }

  void selectChannel(AccountDeletionChannel channel) {
    if (state.busy ||
        state.confirmationUncertain ||
        !(state.options?.contacts.any((c) => c.channel == channel) ?? false)) {
      return;
    }
    _sending = null;
    state = AccountDeletionState(
      options: state.options,
      reason: state.reason,
      channel: channel,
    );
  }

  Future<bool> sendCode([AccountDeletionChannel? selected]) async {
    if (state.busy || state.confirmationUncertain) return false;
    final gateway = _gateway,
        reason = state.reason,
        channel = selected ?? state.channel;
    if (gateway == null ||
        reason == null ||
        channel == null ||
        !(state.options?.contacts.any((c) => c.channel == channel) ?? false)) {
      return false;
    }
    final before = state,
        scope = ref.read(sessionScopeProvider),
        generation = ++_generation;
    final pending = _sending;
    final attempt =
        pending != null &&
            pending.reason == reason &&
            pending.channel == channel
        ? pending
        : (reason: reason, channel: channel, id: _nonce());
    _sending = attempt;
    _submission = null;
    state = AccountDeletionState(
      options: before.options,
      reason: reason,
      channel: channel,
      challenge: before.challenge,
      busy: true,
    );
    try {
      final challenge = await gateway.requestCode(
        reason,
        channel,
        attempt.id,
        _next(),
      );
      if (!_current(generation, scope)) return false;
      _sending = null;
      state = AccountDeletionState(
        options: before.options,
        reason: reason,
        channel: channel,
        challenge: challenge,
      );
      return true;
    } on Object catch (error) {
      if (!_current(generation, scope)) return false;
      if (error is AccountDeletionFailure) _sending = null;
      state = AccountDeletionState(
        options: before.options,
        reason: reason,
        channel: channel,
        challenge: before.challenge,
        error: error is AccountDeletionFailure ? error.code : 'request_failed',
        deliveryUncertain: error is! AccountDeletionFailure,
      );
      return false;
    }
  }

  Future<bool> confirm(String code) async {
    if (state.busy || _sending != null) return false;
    final gateway = _gateway, challenge = state.challenge;
    if (gateway == null ||
        challenge == null ||
        (_submission == null && !challenge.completeCode(code))) {
      return false;
    }
    final before = state,
        scope = ref.read(sessionScopeProvider),
        generation = ++_generation;
    final submitted =
        _submission ??
        (challenge: challenge.id, code: code, operation: _nonce());
    _submission = submitted;
    state = AccountDeletionState(
      options: before.options,
      reason: before.reason,
      channel: before.channel,
      challenge: challenge,
      busy: true,
      confirmationUncertain: before.confirmationUncertain,
    );
    try {
      final receipt = await gateway.confirm(
        submitted.challenge,
        submitted.code,
        submitted.operation,
        _next(),
      );
      if (!_current(generation, scope)) return false;
      _submission = null;
      state = AccountDeletionState(
        options: before.options,
        reason: before.reason,
        channel: before.channel,
        challenge: challenge,
        receipt: receipt,
      );
      return true;
    } on Object catch (error) {
      if (!_current(generation, scope)) return false;
      final known = error is AccountDeletionFailure;
      if (known) _submission = null;
      state = AccountDeletionState(
        options: before.options,
        reason: before.reason,
        channel: before.channel,
        challenge: challenge,
        error: known ? error.code : 'confirmation_unknown',
        confirmationUncertain: !known,
      );
      return false;
    }
  }

  void cancel() {
    if (!ref.mounted || !state.canLeave) return;
    _request?.cancel();
    _generation++;
    _sending = null;
    _submission = null;
    state = const AccountDeletionState();
  }

  void cancelFor(SessionScope scope, {AccountDeletionOptions? options}) {
    if (ref.mounted &&
        ref.read(sessionScopeProvider) == scope &&
        (options == null || identical(options, state.options))) {
      cancel();
    }
  }
}

final accountDeletionControllerProvider =
    NotifierProvider<AccountDeletionController, AccountDeletionState>(
      AccountDeletionController.new,
    );
