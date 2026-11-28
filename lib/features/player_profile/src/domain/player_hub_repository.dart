import '../../../../core/errors/app_failure.dart';
import 'player_hub_model.dart';

abstract interface class PlayerHubRepository {
  Future<Result<PlayerHubPage>> read();
  Future<Result<PlayerHubPage>> review({
    required String gameId,
    required String requestId,
    int? stars,
  });
}

class UnwiredPlayerHubRepository implements PlayerHubRepository {
  const UnwiredPlayerHubRepository();
  @override
  Future<Result<PlayerHubPage>> read() async =>
      const Failure(BusinessFailure('not_configured'));
  @override
  Future<Result<PlayerHubPage>> review({
    required String gameId,
    required String requestId,
    int? stars,
  }) async => const Failure(BusinessFailure('not_configured'));
}
