import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

final class HttpGameReviews {
  const HttpGameReviews(this.transport, this.base);

  final JsonHttpTransport transport;
  final Uri base;

  Future<void> submit({
    required String gameId,
    required int rating,
    required String text,
  }) async {
    final response = await transport.send(
      uri: base
          .resolve('v1/games/reviews')
          .replace(queryParameters: {'gameId': gameId}),
      method: JsonMethod.post,
      body: {'rating': rating, 'text': text},
      timeout: const Duration(seconds: 8),
    );
    if (response.status != 204) {
      throw BusinessFailure('games_review_submit_failed');
    }
  }
}
