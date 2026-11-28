/// What the Shop page is showing. The sample is the wireframe cast.
enum ShopPageStatus { ready, loading, empty, offline, error }

enum ShopDataKind { internet, sms }

enum ShopCoinPresentation { stacked, inline }

enum ShopModule { discount, coins, packages, prizePromo, prizes, vouchers }

enum ShopInternetTechnology {
  wifi,
  h,
  hPlus,
  fourG,
  fourGPlus,
  fiveG,
  unlimited,
}

/// One coin pack from Shop Page (Expand), node `106:25172`.
class ShopCoinPack {
  const ShopCoinPack({
    required this.coins,
    required this.bonus,
    required this.token,
    required this.points,
    required this.cash,
    this.imageUrl,
  });

  final int coins;
  final int bonus;
  final int token;
  final int points;
  final int cash;
  final String? imageUrl;

  String get sku => 'coin-$coins';
}

/// One Internet Packages offer (`106:29922`). A null [gigabytes] is Unlimited.
class ShopInternetOffer {
  const ShopInternetOffer({
    this.gigabytes,
    required this.days,
    required this.points,
    this.progress,
    this.technology = ShopInternetTechnology.wifi,
  });

  final int? gigabytes;
  final int days;
  final int points;
  final double? progress;
  final ShopInternetTechnology technology;

  bool get inProgress => progress != null;

  String get sku =>
      gigabytes == null ? 'internet-unlimited' : 'internet-$gigabytes';
}

/// One MCI pack. [progress] is set only while the pack is in progress.
class ShopDataPack {
  const ShopDataPack({
    required this.kind,
    required this.amount,
    required this.days,
    required this.previousPoints,
    required this.points,
    required this.claimable,
    this.progress,
    this.cash,
  });

  final ShopDataKind kind;
  final int? cash;
  final int amount;
  final int days;
  final int previousPoints;
  final int points;
  final bool claimable;
  final double? progress;

  bool get inProgress => progress != null;

  String get sku => kind == ShopDataKind.internet
      ? 'data-internet-$amount'
      : 'data-sms-$amount';
}

enum ShopPrizeId { iphone, ps5 }

enum ShopPrizeMediaKind { image, video }

class ShopPrizeMedia {
  const ShopPrizeMedia({required this.kind, required this.url, this.posterUrl});
  final ShopPrizeMediaKind kind;
  final String url;
  final String? posterUrl;
}

/// Which history block a sample row belongs to.
enum ShopHistorySection { recent, all }

enum ShopHistoryKind { coins, internet, calls }

enum ShopHistoryTender { points, cash }

/// One row from Shop Page - History (`106:25342`).
class ShopHistoryEntry {
  const ShopHistoryEntry({
    required this.section,
    required this.kind,
    required this.amount,
    required this.when,
    required this.tender,
    required this.price,
    required this.succeeded,
    this.id = '',
    this.method = 'bank',
    this.timestamp,
    this.orderId = 'MG-635306',
  });

  final ShopHistorySection section;
  final ShopHistoryKind kind;
  final int amount;
  final ShopHistoryWhen when;
  final ShopHistoryTender tender;
  final int price;
  final bool succeeded;
  final String id, method, orderId;
  final DateTime? timestamp;

  DateTime get createdAt =>
      timestamp ??
      switch (when) {
        ShopHistoryWhen.dec16 => DateTime.utc(2026, 12, 16, 8, 49),
        ShopHistoryWhen.dec14Late => DateTime.utc(2026, 12, 14, 22, 5),
        ShopHistoryWhen.dec14 => DateTime.utc(2026, 12, 14, 15, 20),
        ShopHistoryWhen.nov10 => DateTime.utc(2026, 11, 10, 12, 32),
        ShopHistoryWhen.nov4 => DateTime.utc(2026, 11, 4, 14, 26),
        ShopHistoryWhen.oct28 => DateTime.utc(2026, 10, 28, 18, 26),
        ShopHistoryWhen.oct24 => DateTime.utc(2026, 10, 24, 22, 48),
        ShopHistoryWhen.oct24Late => DateTime.utc(2026, 10, 24, 22, 36),
        ShopHistoryWhen.oct5 => DateTime.utc(2026, 10, 5, 4, 11),
      };
}

/// Timestamp identity for a sample history row. The screen owns the words.
enum ShopHistoryWhen {
  dec16,
  dec14Late,
  dec14,
  nov10,
  nov4,
  oct28,
  oct24,
  oct24Late,
  oct5,
}

/// Sample balances on Buy Coins that are not the player's points balance.
abstract final class ShopPaymentSample {
  static const walletCash = 20000;
  static const billSpent = 550000;
  static const billTotal = 1000000;
  static const billLimit = billSpent / billTotal;

  /// Sample DCB code from frame `106:28830`: letter P and digits 46883.
  /// Any other complete code fails. The stored value has no dash.
  static const billCode = 'P46883';
}

/// Wireframe history cast, recent block then the full list.
const shopHistorySample = <ShopHistoryEntry>[
  ShopHistoryEntry(
    section: ShopHistorySection.recent,
    kind: ShopHistoryKind.internet,
    amount: 5,
    when: ShopHistoryWhen.dec16,
    tender: ShopHistoryTender.points,
    price: 2000,
    succeeded: true,
  ),
  ShopHistoryEntry(
    section: ShopHistorySection.recent,
    kind: ShopHistoryKind.coins,
    amount: 2800,
    when: ShopHistoryWhen.dec14Late,
    tender: ShopHistoryTender.cash,
    price: 250000,
    succeeded: true,
  ),
  ShopHistoryEntry(
    section: ShopHistorySection.recent,
    kind: ShopHistoryKind.coins,
    amount: 1300,
    when: ShopHistoryWhen.dec14,
    tender: ShopHistoryTender.cash,
    price: 100000,
    succeeded: false,
  ),
  ShopHistoryEntry(
    section: ShopHistorySection.all,
    kind: ShopHistoryKind.coins,
    amount: 220,
    when: ShopHistoryWhen.nov10,
    tender: ShopHistoryTender.points,
    price: 200,
    succeeded: true,
  ),
  ShopHistoryEntry(
    section: ShopHistorySection.all,
    kind: ShopHistoryKind.calls,
    amount: 150,
    when: ShopHistoryWhen.nov4,
    tender: ShopHistoryTender.points,
    price: 1500,
    succeeded: false,
  ),
  ShopHistoryEntry(
    section: ShopHistorySection.all,
    kind: ShopHistoryKind.coins,
    amount: 100,
    when: ShopHistoryWhen.oct28,
    tender: ShopHistoryTender.cash,
    price: 10000,
    succeeded: true,
  ),
  ShopHistoryEntry(
    section: ShopHistorySection.all,
    kind: ShopHistoryKind.internet,
    amount: 1,
    when: ShopHistoryWhen.oct24,
    tender: ShopHistoryTender.points,
    price: 2000,
    succeeded: true,
  ),
  ShopHistoryEntry(
    section: ShopHistorySection.all,
    kind: ShopHistoryKind.internet,
    amount: 1,
    when: ShopHistoryWhen.oct24Late,
    tender: ShopHistoryTender.points,
    price: 2000,
    succeeded: false,
  ),
  ShopHistoryEntry(
    section: ShopHistorySection.all,
    kind: ShopHistoryKind.coins,
    amount: 1300,
    when: ShopHistoryWhen.oct5,
    tender: ShopHistoryTender.cash,
    price: 100000,
    succeeded: true,
  ),
];

/// One physical prize. The product photo is not in the icon registry.
class ShopPrize {
  const ShopPrize({
    required this.id,
    required this.points,
    required this.cash,
    this.imageUrl,
    this.sku = '',
    this.title = '',
    this.details = '',
    this.detailImageUrl,
    this.delivery = '',
    this.requirements = '',
    this.identityStatus = '',
    this.instructions = const [],
    this.canBuyWithPoints = false,
    this.media = const [],
  });

  final ShopPrizeId id;
  final int points;
  final int cash;
  final String? imageUrl;
  final String sku, title, details, delivery, requirements, identityStatus;
  final String? detailImageUrl;
  final List<String> instructions;
  final bool canBuyWithPoints;
  final List<ShopPrizeMedia> media;
  String get key => sku.isEmpty ? id.name : sku;
}

enum ShopBannerPlacement { discount, prizes }

enum ShopBannerDestination { coins, packages, prizes }

/// Original artwork supplied by the catalog, never a temporary Figma URL.
class ShopBanner {
  const ShopBanner({
    required this.id,
    required this.imageUrl,
    required this.placement,
    this.destination,
    this.accessibilityLabel = '',
  });
  final String id, imageUrl;
  final String accessibilityLabel;
  final ShopBannerPlacement placement;
  final ShopBannerDestination? destination;
}

/// Display-ready shop cast. Amounts stay numeric so the screen can format them.
class ShopCatalog {
  const ShopCatalog({
    required this.status,
    this.coins = const [],
    this.data = const [],
    this.prizes = const [],
    this.banners = const [],
    this.internet = const [],
    this.navigationBadgeCount,
    this.modules = const [],
    this.coinPresentation = ShopCoinPresentation.stacked,
    this.vouchers = const [],
  }) : assert(navigationBadgeCount == null || navigationBadgeCount >= 0);

  final ShopPageStatus status;
  final List<ShopCoinPack> coins;
  final List<ShopDataPack> data;
  final List<ShopPrize> prizes;
  final List<ShopBanner> banners;
  final List<ShopInternetOffer> internet;
  final int? navigationBadgeCount;
  final List<ShopModule> modules;
  final ShopCoinPresentation coinPresentation;
  final List<ShopPrize> vouchers;

  /// Leading comparison value on MCI Packages; no strike-through (D-178).
  static const packagesStruckPoints = 5325;

  /// Reward printed on an Internet Packages receipt (`106:30321`).
  static const internetRewardToken = 25;

  /// Internet category `106:29922`. Durations differ from the Home shelf.
  static const internetOffers = <ShopInternetOffer>[
    ShopInternetOffer(
      gigabytes: 1,
      days: 7,
      points: 2000,
      technology: ShopInternetTechnology.h,
    ),
    ShopInternetOffer(
      gigabytes: 3,
      days: 15,
      points: 5000,
      technology: ShopInternetTechnology.hPlus,
    ),
    ShopInternetOffer(
      gigabytes: 5,
      days: 30,
      points: 8000,
      progress: 0.84,
      technology: ShopInternetTechnology.fourG,
    ),
    ShopInternetOffer(
      gigabytes: 7,
      days: 30,
      points: 10750,
      progress: 0.73,
      technology: ShopInternetTechnology.fourGPlus,
    ),
    ShopInternetOffer(
      gigabytes: 24,
      days: 60,
      points: 15000,
      progress: 0.48,
      technology: ShopInternetTechnology.fiveG,
    ),
    ShopInternetOffer(
      days: 90,
      points: 24000,
      progress: 0.24,
      technology: ShopInternetTechnology.unlimited,
    ),
  ];

  static const sample = ShopCatalog(
    status: ShopPageStatus.ready,
    modules: [
      ShopModule.discount,
      ShopModule.coins,
      ShopModule.packages,
      ShopModule.prizePromo,
      ShopModule.prizes,
      ShopModule.vouchers,
    ],
    coinPresentation: ShopCoinPresentation.inline,
    navigationBadgeCount: 2,
    internet: internetOffers,
    banners: [
      ShopBanner(
        id: 'first-coin-discount',
        imageUrl: 'shop/promo_discount.png',
        placement: ShopBannerPlacement.discount,
        destination: ShopBannerDestination.coins,
        accessibilityLabel: '20% Discount. First Coin Purchase. With code WELCOME20. Buy with discount.',
      ),
      ShopBanner(
        id: 'physical-prizes',
        imageUrl: 'shop/promo_prizes.png',
        placement: ShopBannerPlacement.prizes,
        destination: ShopBannerDestination.prizes,
        accessibilityLabel:
            'Earn It. Own It. Real prizes for real players. View Prizes.',
      ),
      ShopBanner(
        id: 'first-coin-discount-2',
        imageUrl: 'shop/promo_discount.png',
        placement: ShopBannerPlacement.discount,
        destination: ShopBannerDestination.coins,
        accessibilityLabel: '20% Discount. First Coin Purchase. With code WELCOME20. Buy with discount.',
      ),
      ShopBanner(
        id: 'first-coin-discount-3',
        imageUrl: 'shop/promo_discount.png',
        placement: ShopBannerPlacement.discount,
        destination: ShopBannerDestination.coins,
        accessibilityLabel: '20% Discount. First Coin Purchase. With code WELCOME20. Buy with discount.',
      ),
    ],
    coins: [
      ShopCoinPack(coins: 100, bonus: 0, token: 10, points: 100, cash: 10000),
      ShopCoinPack(coins: 220, bonus: 20, token: 25, points: 200, cash: 20000),
      ShopCoinPack(
        coins: 600,
        bonus: 100,
        token: 100,
        points: 550,
        cash: 55000,
      ),
      ShopCoinPack(
        coins: 1300,
        bonus: 300,
        token: 160,
        points: 1000,
        cash: 100000,
      ),
      ShopCoinPack(
        coins: 2800,
        bonus: 800,
        token: 350,
        points: 2000,
        cash: 250000,
      ),
      ShopCoinPack(
        coins: 6000,
        bonus: 2000,
        token: 750,
        points: 5500,
        cash: 500000,
      ),
    ],
    data: [
      ShopDataPack(
        cash: 10000,
        kind: ShopDataKind.internet,
        amount: 1,
        days: 30,
        previousPoints: 6500,
        points: 2000,
        claimable: true,
      ),
      ShopDataPack(
        cash: 10000,
        kind: ShopDataKind.internet,
        amount: 3,
        days: 30,
        previousPoints: 6500,
        points: 5000,
        claimable: true,
      ),
      ShopDataPack(
        cash: 10000,
        kind: ShopDataKind.internet,
        amount: 5,
        days: 30,
        previousPoints: 6500,
        points: 8000,
        claimable: false,
        progress: 0.84,
      ),
      ShopDataPack(
        cash: 10000,
        kind: ShopDataKind.sms,
        amount: 1500,
        days: 30,
        previousPoints: 6500,
        points: 1500,
        claimable: true,
      ),
      ShopDataPack(
        cash: 10000,
        kind: ShopDataKind.sms,
        amount: 2500,
        days: 60,
        previousPoints: 6500,
        points: 7500,
        claimable: false,
        progress: 0.36,
      ),
    ],
    prizes: [
      ShopPrize(
        id: ShopPrizeId.iphone,
        sku: 'iphone-18-pro',
        title: 'iPhone 18 Pro',
        details: '256 GB',
        detailImageUrl: 'shop/prize_iphone_detail.png',
        media: [
          ShopPrizeMedia(
            kind: ShopPrizeMediaKind.image,
            url: 'shop/prize_iphone_detail.png',
          ),
          ShopPrizeMedia(
            kind: ShopPrizeMediaKind.image,
            url: 'shop/prize_iphone.png',
          ),
        ],
        delivery: 'Sent to your home address',
        requirements: 'Verified identity, home address',
        identityStatus: 'Not verified yet',
        instructions: [
          'Verify your identity once. No points are taken for this.',
          'Once verified, redeem and enter your address',
          'We send the prize. Follow it in your Inventory.',
        ],
        points: 40500,
        cash: 230000000,
        imageUrl: 'shop/prize_iphone.png',
      ),
      ShopPrize(
        id: ShopPrizeId.ps5,
        sku: 'ps5-pro',
        title: 'PS5 Pro',
        details: '1 TB',
        delivery: 'Sent to your home address',
        requirements: 'Verified identity, home address',
        identityStatus: 'Not verified yet',
        instructions: [
          'Verify your identity once. No points are taken for this.',
          'Once verified, redeem and enter your address',
          'We send the prize. Follow it in your Inventory.',
        ],
        points: 40500,
        cash: 230000000,
        imageUrl: 'shop/prize_ps5.png',
      ),
      ShopPrize(
        id: ShopPrizeId.iphone,
        sku: 'iphone-18',
        title: 'iPhone 18',
        details: '128 GB',
        points: 40500,
        cash: 230000000,
        imageUrl: 'shop/prize_iphone.png',
        detailImageUrl: 'shop/prize_iphone_detail.png',
        delivery: 'Sent to your home address',
        requirements: 'Verified identity, home address',
        identityStatus: 'Not verified yet',
        instructions: [
          'Verify your identity once. No points are taken for this.',
          'Once verified, redeem and enter your address',
          'We send the prize. Follow it in your Inventory.',
        ],
      ),
      ShopPrize(
        id: ShopPrizeId.ps5,
        sku: 'ps5-slim',
        title: 'PS5 Slim',
        details: '825 GB',
        points: 40500,
        cash: 230000000,
        imageUrl: 'shop/prize_ps5.png',
        delivery: 'Sent to your home address',
        requirements: 'Verified identity, home address',
        identityStatus: 'Not verified yet',
        instructions: [
          'Verify your identity once. No points are taken for this.',
          'Once verified, redeem and enter your address',
          'We send the prize. Follow it in your Inventory.',
        ],
      ),
    ],
    vouchers: [
      ShopPrize(
        id: ShopPrizeId.iphone,
        sku: 'voucher-sample-1',
        title: 'iPhone 18 Pro',
        details: '256 GB',
        points: 40500,
        cash: 0,
      ),
      ShopPrize(
        id: ShopPrizeId.ps5,
        sku: 'voucher-sample-2',
        title: 'PS5 Pro',
        details: '1 TB',
        points: 40500,
        cash: 0,
      ),
    ],
  );

  static const empty = ShopCatalog(status: ShopPageStatus.empty);
  static const loading = ShopCatalog(status: ShopPageStatus.loading);
  static const offline = ShopCatalog(status: ShopPageStatus.offline);
  static const failed = ShopCatalog(status: ShopPageStatus.error);
}
