import 'package:mygame_p2e/shared/backend/json_transport.dart';

import 'shop_api.dart';
import 'shop_repository_client.dart';

/// HTTP contract of the existing development stack, isolated from widgets.
final class HttpShopRepository extends ShopRepositoryClient {
  const HttpShopRepository({
    required this.transport,
    required this.base,
    this.timeout = const Duration(seconds: 8),
  });
  final JsonHttpTransport transport;
  final Uri base;
  final Duration timeout;
  @override
  Future<ShopApiResponse> send(
    String path, {
    Map<String, Object?>? body,
  }) async {
    final response = await transport.send(
      uri: base.resolve('v1/shop/$path'),
      method: body == null ? JsonMethod.get : JsonMethod.post,
      headers: const {'accept': 'application/json'},
      body: body,
      timeout: timeout,
    );
    return ShopApiResponse(response.status, response.body);
  }
}
