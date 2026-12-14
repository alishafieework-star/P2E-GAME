import '../../../../../core/errors/app_failure.dart';
import '../../../../../shared/backend/api_client.dart';
import '../../../../../shared/backend/json_values.dart';
import '../../domain/models.dart';
import '../sources.dart';

/// The welcome bonus of a new player. Missions creates it from the
/// registration event, so it can appear a moment after the account does
/// (audit 2, W1-W3). With no row the bonus line stays hidden.
final class ApiWelcomeOfferSource implements WelcomeOfferSource {
  const ApiWelcomeOfferSource(
    this.client, {
    this.attempts = 3,
    this.pause = const Duration(seconds: 1),
  });

  static const path = '/api/missions/player/mission-reward/History?category=2';

  /// `RewardSourceType.Welcome` and `RewardClaimState.PaymentFailed`.
  static const _welcome = 10, _paymentFailed = 5;

  final ApiClient client;
  final int attempts;
  final Duration pause;

  @override
  Future<WelcomeOfferDto> load(AuthCancellation? cancellation) async {
    for (var attempt = 1; ; attempt++) {
      if (cancellation?.isCancelled ?? false) {
        throw const AuthDataException(AuthDataFault.cancelled);
      }
      try {
        final data = jsonMap((await client.get(path)).data);
        for (final row in jsonList(data?['items'])) {
          if (jsonInt(row['sourceType']) != _welcome) continue;
          final points = jsonInt(row['points']);
          if (points != null &&
              points > 0 &&
              jsonInt(row['state']) != _paymentFailed) {
            return WelcomeOfferDto(points);
          }
          throw const AuthDataException(AuthDataFault.notConfigured);
        }
      } on AppFailure {
        if (attempt >= attempts) {
          throw const AuthDataException(AuthDataFault.server);
        }
      }
      if (attempt >= attempts) {
        throw const AuthDataException(AuthDataFault.notConfigured);
      }
      await Future<void>.delayed(pause);
    }
  }
}
