import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Architecture10.4 read scope. This is invalidation/isolation metadata, never
/// proof of authentication, authorization or a financial outcome.
final class SessionScope {
  const SessionScope({required this.userId, required this.sessionEpoch});
  final String? userId;
  final int sessionEpoch;
  @override
  bool operator ==(Object other) =>
      other is SessionScope &&
      other.userId == userId &&
      other.sessionEpoch == sessionEpoch;
  @override
  int get hashCode => Object.hash(userId, sessionEpoch);
}

class SessionScopeController extends Notifier<SessionScope> {
  @override
  SessionScope build() => const SessionScope(userId: null, sessionEpoch: 0);

  /// Only the composition root publishes a server-verified user or confirmed
  /// sign-out after credential transition and teardown have completed.
  void advance(String? verifiedUserId) {
    if (verifiedUserId != null && verifiedUserId.isEmpty) {
      throw ArgumentError('A supplied verified user id must not be empty');
    }
    state = SessionScope(
      userId: verifiedUserId,
      sessionEpoch: state.sessionEpoch + 1,
    );
  }
}

final sessionScopeProvider =
    NotifierProvider<SessionScopeController, SessionScope>(
      SessionScopeController.new,
    );
