import '../domain/shop_catalog.dart';
import '../domain/shop_checkout.dart';

/// The fake uses the same numeric/typed payload as the HTTP adapter.
abstract final class ShopCodec {
  static int? _badgeCount(Object? value) {
    if (value == null) return null;
    if (value is int && value >= 0) return value;
    throw const FormatException('Invalid Shop navigation badge count');
  }

  static String? _media(String? value, String? base) =>
      value == null || base == null
      ? value
      : Uri.parse('${base.replaceAll(RegExp(r'/+$'), '')}/')
            .resolve(value)
            .toString();
  static Map<String, Object?> catalog(ShopCatalog value, {String? mediaBase}) =>
      {
        'navigationBadgeCount': value.navigationBadgeCount,
        'modules': [for (final m in value.modules) m.name],
        'coinPresentation': value.coinPresentation.name,
        'coins': [
          for (final c in value.coins)
            {
              'sku': c.sku,
              'coins': c.coins,
              'bonus': c.bonus,
              'token': c.token,
              'points': c.points,
              'cash': c.cash,
              'imageUrl':
                  c.imageUrl ??
                  (mediaBase == null
                      ? null
                      : Uri.parse('$mediaBase/')
                            .resolve('shop/coin_${c.coins}.png')
                            .toString()),
            },
        ],
        'packs': [
          for (final p in value.data)
            {
              'sku': p.sku,
              'kind': p.kind.name,
              'amount': p.amount,
              'days': p.days,
              'previousPoints': p.previousPoints,
              'points': p.points,
              'claimable': p.claimable,
              'cash': p.cash,
              'progress': p.progress,
            },
        ],
        'prizes': [for (final p in value.prizes) _prize(p, mediaBase)],
        'vouchers': [for (final p in value.vouchers) _prize(p, mediaBase)],
        'banners': [
          for (final b in value.banners)
            {
              'id': b.id,
              'imageUrl': _media(b.imageUrl, mediaBase),
              'accessibilityLabel': b.accessibilityLabel,
              'placement': b.placement.name,
              'destination': b.destination?.name,
            },
        ],
        'internet': [
          for (final p in value.internet)
            {
              'gigabytes': p.gigabytes,
              'technology': p.technology.name,
              'days': p.days,
              'points': p.points,
              'progress': p.progress,
            },
        ],
      };

  static ShopCatalog readCatalog(Map<String, dynamic> data) {
    final coins = [
      for (final c in data['coins'] as List)
        ShopCoinPack(
          coins: c['coins'] as int,
          bonus: c['bonus'] as int,
          token: c['token'] as int,
          points: c['points'] as int,
          cash: c['cash'] as int,
          imageUrl: c['imageUrl'] as String?,
        ),
    ];
    final packs = [
      for (final p in data['packs'] as List)
        ShopDataPack(
          kind: ShopDataKind.values.byName(p['kind'] as String),
          amount: p['amount'] as int,
          days: p['days'] as int,
          previousPoints: p['previousPoints'] as int,
          points: p['points'] as int,
          claimable: p['claimable'] as bool,
          cash: p['cash'] as int?,
          progress: (p['progress'] as num?)?.toDouble(),
        ),
    ];
    final prizes = [
      for (final p in data['prizes'] as List)
        _readPrize(Map<String, dynamic>.from(p as Map)),
    ];
    return ShopCatalog(
      modules: [
        for (final m in data['modules'] as List? ?? const [])
          ShopModule.values.byName(m as String),
      ],
      coinPresentation: ShopCoinPresentation.values.byName(
        data['coinPresentation'] as String? ?? 'stacked',
      ),
      vouchers: [
        for (final p in data['vouchers'] as List? ?? const [])
          _readPrize(Map<String, dynamic>.from(p as Map)),
      ],
      navigationBadgeCount: _badgeCount(data['navigationBadgeCount']),
      status:
          coins.isEmpty &&
              packs.isEmpty &&
              prizes.isEmpty &&
              (data['vouchers'] as List? ?? const []).isEmpty &&
              (data['banners'] as List? ?? const []).isEmpty
          ? ShopPageStatus.empty
          : ShopPageStatus.ready,
      coins: coins,
      data: packs,
      prizes: prizes,
      banners: [
        for (final b in data['banners'] as List? ?? const [])
          ShopBanner(
            id: b['id'] as String,
            accessibilityLabel: b['accessibilityLabel'] as String? ?? '',
            imageUrl: b['imageUrl'] as String,
            placement: ShopBannerPlacement.values.byName(
              b['placement'] as String,
            ),
            destination: b['destination'] == null
                ? null
                : ShopBannerDestination.values.byName(
                    b['destination'] as String,
                  ),
          ),
      ],
      internet: [
        for (final p in data['internet'] as List? ?? const [])
          ShopInternetOffer(
            gigabytes: p['gigabytes'] as int?,
            technology: ShopInternetTechnology.values.byName(
              p['technology'] as String? ?? 'wifi',
            ),
            days: p['days'] as int,
            points: p['points'] as int,
            progress: (p['progress'] as num?)?.toDouble(),
          ),
      ],
    );
  }

  static Map<String, Object?> _prize(ShopPrize p, String? base) => {
    'id': p.id.name,
    'sku': p.key,
    'title': p.title,
    'details': p.details,
    'points': p.points,
    'cash': p.cash,
    'imageUrl': _media(p.imageUrl, base),
    'detailImageUrl': _media(p.detailImageUrl, base),
    'delivery': p.delivery,
    'requirements': p.requirements,
    'identityStatus': p.identityStatus,
    'instructions': p.instructions,
    'canBuyWithPoints': p.canBuyWithPoints,
    'media': [
      for (final m in p.media)
        {
          'kind': m.kind.name,
          'url': _media(m.url, base),
          'posterUrl': _media(m.posterUrl, base),
        },
    ],
  };

  static ShopPrize _readPrize(Map<String, dynamic> p) => ShopPrize(
    id: ShopPrizeId.values.byName(p['id'] as String),
    sku: p['sku'] as String? ?? '',
    title: p['title'] as String? ?? '',
    details: p['details'] as String? ?? '',
    points: p['points'] as int,
    cash: p['cash'] as int,
    imageUrl: p['imageUrl'] as String?,
    detailImageUrl: p['detailImageUrl'] as String?,
    delivery: p['delivery'] as String? ?? '',
    requirements: p['requirements'] as String? ?? '',
    identityStatus: p['identityStatus'] as String? ?? '',
    instructions: [
      for (final s in p['instructions'] as List? ?? const []) s as String,
    ],
    canBuyWithPoints: p['canBuyWithPoints'] as bool? ?? false,
    media: [
      for (final m in p['media'] as List? ?? const [])
        ShopPrizeMedia(
          kind: ShopPrizeMediaKind.values.byName(m['kind'] as String),
          url: m['url'] as String,
          posterUrl: m['posterUrl'] as String?,
        ),
    ],
  );

  static List<Map<String, Object?>> history(List<ShopHistoryEntry> rows) => [
    for (final (i, r) in rows.indexed)
      {
        'id': r.id.isEmpty ? 'transaction-$i' : r.id,
        'section': r.section.name,
        'kind': r.kind.name,
        'amount': r.amount,
        'when': r.when.name,
        'tender': r.tender.name,
        'method': r.tender == ShopHistoryTender.points ? 'points' : r.method,
        'createdAt': r.createdAt.toIso8601String(),
        'orderId': r.orderId,
        'price': r.price,
        'succeeded': r.succeeded,
      },
  ];

  static List<ShopHistoryEntry> readHistory(Map<String, dynamic> data) => [
    for (final r in data['rows'] as List)
      ShopHistoryEntry(
        id: r['id'] as String,
        section: ShopHistorySection.values.byName(r['section'] as String),
        kind: ShopHistoryKind.values.byName(r['kind'] as String),
        amount: r['amount'] as int,
        when: ShopHistoryWhen.values.byName(r['when'] as String),
        tender: ShopHistoryTender.values.byName(r['tender'] as String),
        method: r['method'] as String,
        timestamp: DateTime.parse(r['createdAt'] as String),
        orderId: r['orderId'] as String,
        price: r['price'] as int,
        succeeded: r['succeeded'] as bool,
      ),
  ];

  static ShopDiscountQuote readDiscount(Map<String, dynamic> data) =>
      ShopDiscountQuote(
        accepted: data['accepted'] as bool,
        points: data['points'] as int,
        cash: data['cash'] as int,
      );
  static ShopBillChallenge readChallenge(Map<String, dynamic> data) =>
      ShopBillChallenge(
        id: data['challengeId'] as String,
        resendAfter: data['resendAfter'] as int,
      );
}
