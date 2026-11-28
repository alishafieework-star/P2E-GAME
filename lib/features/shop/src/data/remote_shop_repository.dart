import 'shop_api.dart';
import 'shop_repository_client.dart';

/// No production service is configured; never fall back to fake success.
final class RemoteShopRepository extends ShopRepositoryClient {
  const RemoteShopRepository();
  @override
  Future<ShopApiResponse> send(
    String path, {
    Map<String, Object?>? body,
  }) async => const ShopApiResponse(503, '{}');
}
