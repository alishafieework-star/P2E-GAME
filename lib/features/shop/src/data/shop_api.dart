import '../domain/shop_catalog.dart';
import 'shop_codec.dart';
import 'dev_physical_shop_api.dart';

import 'dart:convert';

import 'package:mygame_p2e/core/errors/app_failure.dart';

import '../domain/shop_checkout.dart';

/// Pure development shop contract. No socket and no logging of the body.
final class ShopApiRequest {
  const ShopApiRequest({
    required this.method,
    required this.path,
    this.query = const {},
    this.body = '',
    this.mediaBase,
    this.accountKey,
    this.verifiedIdentity = false,
    this.resolveDeliveryAddress,
  });

  final String method;
  final String path;
  final Map<String, String> query;
  final String body;
  final String? mediaBase;
  final String? accountKey;

  /// Server-host projection. This is never decoded from the request body.
  final bool verifiedIdentity;

  /// Trusted host/account-bound resolver; never deserialized from request JSON.
  final Map<String, String>? Function(String id)? resolveDeliveryAddress;
}

final class ShopApiResponse {
  const ShopApiResponse(this.status, this.body);
  final int status;
  final String body;
}

/// In-process shop fake. Sample wallet is 5,325 pts (D-102).
abstract final class DevShopApi {
  static const orderId = 'MG-635306';
  static const pointsBalance = 5325;

  static const _coinPoints = <String, int>{
    'coin-100': 100,
    'coin-220': 200,
    'coin-600': 550,
    'coin-1300': 1000,
    'coin-2800': 2000,
    'coin-6000': 5500,
  };

  static const _packPoints = <String, int>{
    'data-internet-1': 2000,
    'data-internet-3': 5000,
    'data-internet-5': 8000,
    'data-sms-1500': 1500,
    'data-sms-2500': 7500,
    'internet-1': 2000,
    'internet-3': 5000,
    'internet-5': 8000,
    'internet-7': 10750,
    'internet-24': 15000,
    'internet-unlimited': 24000,
  };

  static ShopApiResponse handle(ShopApiRequest request) {
    if (request.method == 'POST' && request.path == '/v1/shop/physical') {
      final response = DevPhysicalShopApi.handle(request);
      if (response.status != 200 || request.mediaBase == null) return response;
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final base = Uri.parse(
        '${request.mediaBase!.replaceAll(RegExp(r'/+$'), '')}/',
      );
      void resolveMedia(Map item, String key) {
        final value = item[key];
        if (value is String &&
            value.isNotEmpty &&
            !Uri.parse(value).hasScheme) {
          item[key] = base.resolve(value).toString();
        }
      }

      for (final item in body['items'] as List? ?? const []) {
        resolveMedia(item as Map, 'imageUrl');
      }
      for (final item in body['media'] as List? ?? const []) {
        resolveMedia(item as Map, 'url');
        resolveMedia(item, 'posterUrl');
      }
      return ShopApiResponse(response.status, jsonEncode(body));
    }
    if (request.method == 'GET' && request.path == '/v1/shop/catalog') {
      return ShopApiResponse(
        200,
        jsonEncode(
          ShopCodec.catalog(ShopCatalog.sample, mediaBase: request.mediaBase),
        ),
      );
    }
    if (request.method == 'GET' && request.path == '/v1/shop/history') {
      return ShopApiResponse(
        200,
        jsonEncode({'rows': ShopCodec.history(shopHistorySample)}),
      );
    }
    if (request.method == 'POST' && request.path == '/v1/shop/discount') {
      try {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        return ShopApiResponse(
          200,
          jsonEncode(discount(body['sku'] as String, body['code'] as String)),
        );
      } on Object {
        return const ShopApiResponse(400, '{"error":"invalid"}');
      }
    }
    if (request.method == 'POST' && request.path == '/v1/shop/bill/request') {
      final id = 'bill-${++_billSerial}';
      _billChallenges.removeWhere(
        (_, expiry) => expiry.isBefore(DateTime.now().toUtc()),
      );
      _billChallenges[id] = DateTime.now().toUtc().add(
        const Duration(minutes: 5),
      );
      return ShopApiResponse(
        200,
        jsonEncode({'challengeId': id, 'resendAfter': 94}),
      );
    }
    if (request.method == 'POST' && request.path == '/v1/shop/bill/verify') {
      try {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final id = body['challengeId'];
        final expiry = _billChallenges[id];
        final accepted =
            expiry != null &&
            expiry.isAfter(DateTime.now().toUtc()) &&
            body['code'] == 'P46883';
        if (accepted) _billChallenges.remove(id);
        return ShopApiResponse(200, jsonEncode({'accepted': accepted}));
      } on Object {
        return const ShopApiResponse(400, '{"error":"invalid"}');
      }
    }
    if (request.method == 'POST' && request.path == '/v1/shop/checkout') {
      return _checkout(request.body);
    }
    return const ShopApiResponse(404, '{"error":"not_found"}');
  }

  static ShopApiResponse _checkout(String raw) {
    Map<dynamic, dynamic> payload;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return const ShopApiResponse(400, '{"error":"invalid"}');
      }
      payload = decoded;
    } on FormatException {
      return const ShopApiResponse(400, '{"error":"invalid"}');
    }
    final sku = payload['sku'];
    final tender = payload['tender'];
    if (sku is! String || tender is! String) {
      return const ShopApiResponse(400, '{"error":"invalid"}');
    }
    final coin = _coinPoints[sku];
    final pack = _packPoints[sku];
    if (coin == null && pack == null) {
      return ShopApiResponse(
        200,
        jsonEncode({'succeeded': false, 'orderId': orderId}),
      );
    }
    final cash = tender == 'wallet' || tender == 'bank' || tender == 'bill';
    final points = tender == 'points';
    if (!cash && !points) {
      return ShopApiResponse(
        200,
        jsonEncode({'succeeded': false, 'orderId': orderId}),
      );
    }
    if (pack != null && !points) {
      return ShopApiResponse(
        200,
        jsonEncode({'succeeded': false, 'orderId': orderId}),
      );
    }
    if (coin != null && cash) {
      return receipt(true, sku, tender, payload['discountCode'] as String?);
    }
    final quote = discount(sku, payload['discountCode'] as String? ?? '');
    final cost = quote['accepted'] == true
        ? quote['points'] as int
        : coin ?? pack!;
    final succeeded = cost <= pointsBalance;
    return receipt(succeeded, sku, tender, payload['discountCode'] as String?);
  }

  static var _billSerial = 0;
  static final _billChallenges = <String, DateTime>{};

  /// Development fixture only; prices and tax stay numeric on the wire.
  static Map<String, Object> discount(String sku, String code) {
    final pack = ShopCatalog.sample.coins
        .where((p) => p.sku == sku)
        .firstOrNull;
    final accepted = code.trim().toUpperCase() == 'SAVE10' && pack != null;
    return {
      'accepted': accepted,
      'points': accepted ? pack.points * 9 ~/ 10 : pack?.points ?? 0,
      'cash': accepted ? pack.cash * 9 ~/ 10 : pack?.cash ?? 0,
    };
  }

  static ShopApiResponse receipt(
    bool succeeded,
    String sku,
    String tender,
    String? code,
  ) {
    final pack = ShopCatalog.sample.coins
        .where((p) => p.sku == sku)
        .firstOrNull;
    final quote = discount(sku, code ?? '');
    final discounted = quote['accepted'] == true;
    final points = tender == 'points';
    final total = points
        ? (discounted
              ? quote['points'] as int
              : _coinPoints[sku] ?? _packPoints[sku] ?? 0)
        : (discounted ? quote['cash'] as int : pack?.cash ?? 0);
    final tax = points
        ? 0
        : pack?.cash == 20000
        ? (discounted ? 450 : 500)
        : total * 10 ~/ 110;
    return ShopApiResponse(
      200,
      jsonEncode({
        'succeeded': succeeded,
        'orderId': orderId,
        'subtotal': total - tax,
        'tax': tax,
        'total': total,
        'createdAt': '2026-11-13T14:26:00Z',
      }),
    );
  }

  static Result<ShopCheckoutResult> parseCheckout(ShopApiResponse response) {
    if (response.status >= 500) {
      return const Failure(ServerFailure());
    }
    if (response.status >= 400) {
      return Failure(ValidationFailure({'sku': 'invalid'}));
    }
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        return const Failure(UnknownFailure());
      }
      final succeeded = decoded['succeeded'] == true;
      final orderId = decoded['orderId'];
      return Success(
        ShopCheckoutResult(
          succeeded: succeeded,
          orderId: orderId is String
              ? orderId
              : throw const FormatException('Missing orderId'),
          subtotal: decoded['subtotal'] as int?,
          tax: decoded['tax'] as int?,
          total: decoded['total'] as int?,
          date: decoded['createdAt'] is String
              ? DateTime.parse(decoded['createdAt'] as String)
              : null,
        ),
      );
    } on Object {
      return const Failure(UnknownFailure());
    }
  }
}
