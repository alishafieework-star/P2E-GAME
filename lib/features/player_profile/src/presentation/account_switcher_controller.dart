import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../shared/session/session.dart';
import '../domain/account_sessions.dart';

/// Composition root supplies the real session adapter. Absence is unavailable,
/// never a sample roster or a successful switch.
final accountSessionsProvider = Provider<AccountSessions?>((_) => null);

final class AccountSwitcherState {
  const AccountSwitcherState({
    required this.roster,
    this.selectingId,
    this.failure,
    this.retryId,
  });
  final AccountRoster roster;
  final String? selectingId, retryId;
  final AppFailure? failure;
}

/// Keeps the server roster visible on selection failure (D-235). Routing is
/// performed by the caller only for a returned, current server outcome.
class AccountSwitcherController extends AsyncNotifier<AccountSwitcherState?> {
  int _generation = 0;

  @override
  Future<AccountSwitcherState?> build() async {
    final generation = ++_generation;
    ref.watch(sessionScopeProvider);
    final status = ref.watch(sessionControllerProvider);
    final sessions = ref.watch(accountSessionsProvider);
    if (sessions == null || status != SessionStatus.signedIn) return null;
    final roster = await sessions.load();
    if (!ref.mounted || generation != _generation) return null;
    return AccountSwitcherState(roster: roster);
  }

  Future<AccountSelectionResult?> select(String id) async {
    final previous = state.value;
    final sessions = ref.read(accountSessionsProvider);
    if (state.isLoading ||
        previous == null ||
        sessions == null ||
        previous.selectingId != null ||
        !previous.roster.accounts.any((account) => account.id == id)) {
      return null;
    }
    final generation = _generation;
    final originScope = ref.read(sessionScopeProvider);
    state = AsyncData(
      AccountSwitcherState(roster: previous.roster, selectingId: id),
    );
    bool current() =>
        ref.mounted &&
        generation == _generation &&
        ref.read(sessionScopeProvider) == originScope &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn &&
        identical(ref.read(accountSessionsProvider), sessions);
    try {
      final result = await sessions.select(id);
      if (!current()) {
        // The lifecycle publishes its verified scope at commit. That rebuild
        // must not discard this operation's confirmed completion/navigation.
        if (ref.mounted &&
            result == AccountSelectionResult.switched &&
            ref.read(sessionControllerProvider) == SessionStatus.signedIn &&
            identical(ref.read(accountSessionsProvider), sessions)) {
          final committed = ref.read(sessionScopeProvider);
          if (committed.userId == id &&
              committed.sessionEpoch == originScope.sessionEpoch + 1) {
            return result;
          }
        }
        return null;
      }
      state = AsyncData(
        AccountSwitcherState(
          roster: result == AccountSelectionResult.switched
              ? AccountRoster(accounts: previous.roster.accounts, activeId: id)
              : previous.roster,
        ),
      );
      return result;
    } on AppFailure catch (failure) {
      if (current()) _failed(previous, id, failure);
    } on Exception {
      if (current()) _failed(previous, id, const UnknownFailure());
    } on StateError {
      if (current()) _failed(previous, id, const UnknownFailure());
    }
    return null;
  }

  void _failed(AccountSwitcherState previous, String id, AppFailure failure) {
    state = AsyncData(
      AccountSwitcherState(
        roster: previous.roster,
        failure: failure,
        retryId: id,
      ),
    );
  }
}

final accountSwitcherControllerProvider =
    AsyncNotifierProvider.autoDispose<
      AccountSwitcherController,
      AccountSwitcherState?
    >(AccountSwitcherController.new);
