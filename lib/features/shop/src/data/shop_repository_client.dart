import 'dart:convert';
import 'dart:isolate';

import 'package:mygame_p2e/core/errors/app_failure.dart';

import '../domain/shop_catalog.dart';
import '../domain/shop_checkout.dart';
import '../domain/shop_repository.dart';
import 'shop_api.dart';
import 'shop_codec.dart';
import '../domain/shop_physical.dart';
import 'shop_physical_codec.dart';

/// One wire codec for the socket and in-process development transports.
abstract class ShopRepositoryClient
    implements ShopRepository, ShopPhysicalRepository {
  const ShopRepositoryClient();
  Future<ShopApiResponse> send(String path, {Map<String, Object?>? body});

  @override
  Future<Result<ShopPhysicalPhoto>> uploadIdentityPhoto({
    required String reference,
    required String fileName,
    required List<int> bytes,
  }) async {
    final encoded = bytes.length < 65536
        ? base64Encode(bytes)
        : await Isolate.run(() => base64Encode(bytes));
    return _read(
      'physical',
      (data) => ShopPhysicalPhoto(
        reference: data['photoReference'] as String,
        name: data['fileName'] as String,
      ),
      body: {
        'action': ShopPhysicalAction.uploadIdentityPhoto.name,
        'reference': reference,
        'fields': {'fileName': fileName, 'bytes': encoded},
      },
    );
  }

  @override
  Future<Result<ShopPhysicalSnapshot>> physical({
    required ShopPhysicalAction action,
    String? reference,
    String? sku,
    Map<String, String> fields = const {},
  }) => _read(
    'physical',
    ShopPhysicalCodec.read,
    body: {
      'action': action.name,
      'reference': ?reference,
      'sku': ?sku,
      'fields': fields,
    },
  );

  Future<Result<T>> _read<T>(
    String path,
    T Function(Map<String, dynamic>) decode, {
    Map<String, Object?>? body,
  }) async {
    final ShopApiResponse response;
    try {
      response = await send(path, body: body);
    } on Object {
      return const Failure(NetworkFailure());
    }
    if (response.status >= 500) return const Failure(ServerFailure());
    if (response.status == 401) return const Failure(UnauthorizedFailure());
    if (response.status == 403) return const Failure(ForbiddenFailure());
    if (response.status >= 400) {
      return Failure(ValidationFailure({'request': 'invalid'}));
    }
    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Success(decode(data));
    } on Object {
      return const Failure(UnknownFailure());
    }
  }

  @override
  Future<Result<ShopCatalog>> loadCatalog() =>
      _read('catalog', ShopCodec.readCatalog);
  @override
  Future<Result<List<ShopHistoryEntry>>> loadHistory() =>
      _read('history', ShopCodec.readHistory);
  @override
  Future<Result<ShopDiscountQuote>> applyDiscount({
    required String sku,
    required String code,
  }) => _read(
    'discount',
    ShopCodec.readDiscount,
    body: {'sku': sku, 'code': code},
  );
  @override
  Future<Result<ShopBillChallenge>> requestBillCode() =>
      _read('bill/request', ShopCodec.readChallenge, body: {});
  @override
  Future<Result<bool>> verifyBillCode({
    required String challengeId,
    required String code,
  }) => _read(
    'bill/verify',
    (data) => data['accepted'] as bool,
    body: {'challengeId': challengeId, 'code': code},
  );
  @override
  Future<Result<ShopCheckoutResult>> checkout({
    required String sku,
    required String tender,
    String? discountCode,
  }) async {
    try {
      return DevShopApi.parseCheckout(
        await send(
          'checkout',
          body: {'sku': sku, 'tender': tender, 'discountCode': ?discountCode},
        ),
      );
    } on Object {
      return const Failure(NetworkFailure());
    }
  }
}
