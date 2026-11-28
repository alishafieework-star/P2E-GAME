import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/features/shop/shop.dart';
import 'package:mygame_p2e/features/shop/shop_data.dart';
import 'package:mygame_p2e/features/shop/src/data/shop_codec.dart';

void main() {
  test(
    'catalog roundtrip preserves original artwork, banners and category offers',
    () {
      const source = ShopCatalog(
        status: ShopPageStatus.ready,
        navigationBadgeCount: 5,
        coins: [
          ShopCoinPack(
            coins: 100,
            bonus: 0,
            token: 10,
            points: 100,
            cash: 10000,
          ),
        ],
        prizes: [
          ShopPrize(
            id: ShopPrizeId.iphone,
            points: 1,
            cash: 2,
            imageUrl: 'http://127.0.0.1:8788/shop/iphone.png',
          ),
        ],
        internet: ShopCatalog.internetOffers,
        banners: [
          ShopBanner(
            id: 'discount',
            imageUrl: 'http://127.0.0.1:8788/shop/promo.png',
            placement: ShopBannerPlacement.discount,
            destination: ShopBannerDestination.coins,
          ),
        ],
      );
      final encoded = ShopCodec.catalog(
        source,
        mediaBase: 'http://10.0.2.2:8788',
      );
      final decoded = ShopCodec.readCatalog(
        jsonDecode(jsonEncode(encoded)) as Map<String, dynamic>,
      );
      expect(
        decoded.coins.single.imageUrl,
        'http://10.0.2.2:8788/shop/coin_100.png',
      );
      expect(decoded.prizes.single.imageUrl, source.prizes.single.imageUrl);
      expect(decoded.banners.single.destination, ShopBannerDestination.coins);
      expect(decoded.internet, hasLength(6));
      expect(decoded.internet[2].progress, .84);
      expect(
        decoded.internet.map((offer) => offer.technology),
        source.internet.map((offer) => offer.technology),
      );
      expect(decoded.navigationBadgeCount, 5);
    },
  );
  ShopApiResponse post(String path, Map<String, Object> body) =>
      DevShopApi.handle(
        ShopApiRequest(
          method: 'POST',
          path: '/v1/shop/$path',
          body: jsonEncode(body),
        ),
      );
  test('discount quote and receipt use one authoritative numeric snapshot', () {
    final quote = jsonDecode(
      post('discount', {'sku': 'coin-220', 'code': 'SAVE10'}).body,
    ) as Map;
    expect(quote['accepted'], true);
    expect(quote['points'], 180);
    expect(quote['cash'], 18000);
    final result = DevShopApi.parseCheckout(
      post('checkout', {
        'sku': 'coin-220',
        'tender': 'wallet',
        'discountCode': 'SAVE10',
      }),
    ) as Success<ShopCheckoutResult>;
    expect(result.value.total, 18000);
    expect(result.value.tax, 450);
    expect(result.value.subtotal, 17550);
    expect(result.value.date, isNotNull);
    final affordable = DevShopApi.parseCheckout(
      post('checkout', {
        'sku': 'coin-6000',
        'tender': 'points',
        'discountCode': 'SAVE10',
      }),
    ) as Success<ShopCheckoutResult>;
    expect(affordable.value.total, 4950);
    expect(affordable.value.succeeded, true);
    expect(
      (jsonDecode(post('discount', {'sku': 'coin-220', 'code': 'EXPIRED'}).body)
          as Map)['accepted'],
      false,
    );
  });
  test(
    'bill challenges reject, accept once and issue a new resend identity',
    () {
      final challenge = jsonDecode(post('bill/request', {}).body) as Map;
      final id = challenge['challengeId'] as String;
      expect(
        (jsonDecode(
          post('bill/verify', {'challengeId': id, 'code': 'P00000'}).body,
        ) as Map)['accepted'],
        false,
      );
      expect(
        (jsonDecode(
          post('bill/verify', {'challengeId': id, 'code': 'P46883'}).body,
        ) as Map)['accepted'],
        true,
      );
      expect(
        (jsonDecode(
          post('bill/verify', {'challengeId': id, 'code': 'P46883'}).body,
        ) as Map)['accepted'],
        false,
      );
      expect(
        (jsonDecode(post('bill/request', {}).body) as Map)['challengeId'],
        isNot(id),
      );
    },
  );
  test(
    'malformed receipt is a transport failure, never a declined receipt',
    () {
      expect(
        DevShopApi.parseCheckout(
          const ShopApiResponse(200, '{"orderId":17,"total":"bad"}'),
        ),
        isA<Failure<ShopCheckoutResult>>(),
      );
    },
  );
  test('shop fake catalog, history and checkout need no socket', () {
    final catalog = DevShopApi.handle(
      const ShopApiRequest(method: 'GET', path: '/v1/shop/catalog'),
    );
    expect(catalog.status, 200);
    expect(jsonDecode(catalog.body), isA<Map>());

    final history = DevShopApi.handle(
      const ShopApiRequest(method: 'GET', path: '/v1/shop/history'),
    );
    expect(history.status, 200);
    expect((jsonDecode(history.body) as Map)['rows'], hasLength(9));

    final pack = DevShopApi.parseCheckout(
      DevShopApi.handle(
        const ShopApiRequest(
          method: 'POST',
          path: '/v1/shop/checkout',
          body: '{"sku":"data-internet-1","tender":"points"}',
        ),
      ),
    );
    expect(pack, isA<Success<ShopCheckoutResult>>());
    expect((pack as Success<ShopCheckoutResult>).value.succeeded, isTrue);

    final expensive = DevShopApi.parseCheckout(
      DevShopApi.handle(
        const ShopApiRequest(
          method: 'POST',
          path: '/v1/shop/checkout',
          body: '{"sku":"internet-5","tender":"points"}',
        ),
      ),
    );
    expect((expensive as Success<ShopCheckoutResult>).value.succeeded, isFalse);

    final coins = DevShopApi.parseCheckout(
      DevShopApi.handle(
        const ShopApiRequest(
          method: 'POST',
          path: '/v1/shop/checkout',
          body: '{"sku":"coin-100","tender":"wallet"}',
        ),
      ),
    );
    expect((coins as Success<ShopCheckoutResult>).value.succeeded, isTrue);

    final invalid = DevShopApi.handle(
      const ShopApiRequest(
        method: 'POST',
        path: '/v1/shop/checkout',
        body: '{"sku":"nope","tender":"points"}',
      ),
    );
    expect(
      (DevShopApi.parseCheckout(
        invalid,
      ) as Success<ShopCheckoutResult>).value.succeeded,
      isFalse,
    );
  });
}
