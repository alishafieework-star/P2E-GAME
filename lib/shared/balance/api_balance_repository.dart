import '../../core/errors/app_failure.dart';
import '../backend/api_client.dart';
import '../backend/json_values.dart';
import 'balance.dart';

/// `GET wallet/player/wallet/My/Summary`: currency 2 Coins, 3 Points; only
/// `available` is the spendable amount (audit 2, P2).
final class ApiBalanceRepository implements BalanceRepository {
  const ApiBalanceRepository(this.client);

  static const path = '/api/wallet/player/wallet/My/Summary';
  static const _coins = 2, _points = 3;

  final ApiClient client;

  @override
  Future<Result<Balance>> current() async {
    try {
      final data = jsonMap((await client.get(path)).data);
      if (data == null) return const Failure(ServerFailure());
      int? amount(int currency) {
        for (final row in jsonList(data['balances'])) {
          if (jsonInt(row['currency']) == currency) {
            return jsonInt(row['available']);
          }
        }
        return null;
      }

      final points = amount(_points), coins = amount(_coins);
      if (points == null || coins == null) {
        return const Failure(ServerFailure());
      }
      return Success(Balance(points: points, coins: coins));
    } on AppFailure catch (failure) {
      return Failure(failure);
    }
  }
}
