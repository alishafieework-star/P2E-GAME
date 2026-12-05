import '../../features/player_profile/player_profile.dart';
import '../lifecycle/dev_session_lifecycle.dart';

/// Temporary mock binding only. Root owns financial references, durable receipt
/// adoption and teardown; feature code cannot clear credentials optimistically.
final class DevAccountDeletionGateway implements AccountDeletionGateway {
  DevAccountDeletionGateway(this.delegate, this.lifecycle);
  final AccountDeletionGateway delegate;
  final DevSessionLifecycle lifecycle;

  @override
  Future<AccountDeletionOptions> options(AccountDeletionRequest request) {
    if (!lifecycle.current) throw const AccountDeletionFailure('unavailable');
    return delegate.options(request);
  }

  @override
  Future<AccountDeletionChallenge> requestCode(
    AccountDeletionReason reason,
    AccountDeletionChannel channel,
    String requestId,
    AccountDeletionRequest request,
  ) {
    if (!lifecycle.current) throw const AccountDeletionFailure('unavailable');
    return delegate.requestCode(reason, channel, requestId, request);
  }

  @override
  Future<AccountDeletionReceipt> confirm(
    String challenge,
    String code,
    String operationId,
    AccountDeletionRequest request, {
    List<String> knownReferences = const [],
  }) => lifecycle.confirmDeletion(
    operationId,
    (references) => delegate.confirm(
      challenge,
      code,
      operationId,
      request,
      knownReferences: references,
    ),
  );
}
