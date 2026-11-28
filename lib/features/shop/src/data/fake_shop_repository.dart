import 'dart:convert';

import 'shop_api.dart';
import 'shop_repository_client.dart';

final class FakeShopRepository extends ShopRepositoryClient {
  const FakeShopRepository();
  @override
  Future<ShopApiResponse> send(
    String path, {
    Map<String, Object?>? body,
  }) async => DevShopApi.handle(
    ShopApiRequest(
      method: body == null ? 'GET' : 'POST',
      path: '/v1/shop/$path',
      accountKey: 'isolated-in-process-development',
      body: body == null ? '' : jsonEncode(body),
    ),
  );
}
