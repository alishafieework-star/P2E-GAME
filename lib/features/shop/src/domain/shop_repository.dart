import 'shop_catalog.dart';

import 'package:mygame_p2e/core/errors/app_failure.dart';

import 'shop_checkout.dart';

/// Shop checkout port. Catalog display stays the wireframe sample.
abstract interface class ShopRepository {
  Future<Result<ShopCatalog>> loadCatalog();
  Future<Result<List<ShopHistoryEntry>>> loadHistory();
  Future<Result<ShopDiscountQuote>> applyDiscount({
    required String sku,
    required String code,
  });
  Future<Result<ShopBillChallenge>> requestBillCode();
  Future<Result<bool>> verifyBillCode({
    required String challengeId,
    required String code,
  });
  Future<Result<ShopCheckoutResult>> checkout({
    required String sku,
    required String tender,
    String? discountCode,
  });
}
