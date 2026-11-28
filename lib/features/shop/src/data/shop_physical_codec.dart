import '../domain/shop_physical.dart';
import '../domain/shop_catalog.dart';

abstract final class ShopPhysicalCodec {
  static ShopPhysicalSnapshot read(Map<String, dynamic> data) =>
      ShopPhysicalSnapshot(
        reference: data['reference'] as String,
        step: ShopPhysicalStep.values.byName(data['step'] as String),
        values: Map<String, String>.from(data['values'] as Map),
        media: [
          for (final raw in data['media'] as List? ?? const [])
            ShopPrizeMedia(
              kind: ShopPrizeMediaKind.values.byName(raw['kind'] as String),
              url: raw['url'] as String,
              posterUrl: raw['posterUrl'] as String?,
            ),
        ],
        items: [
          for (final raw in data['items'] as List? ?? const [])
            ShopPhysicalItem(
              id: raw['id'] as String,
              kind: raw['kind'] as String,
              title: raw['title'] as String,
              subtitle: raw['subtitle'] as String,
              status: raw['status'] as String,
              used: raw['used'] == true,
              imageUrl: raw['imageUrl'] as String?,
            ),
        ],
        messages: [
          for (final raw in data['messages'] as List? ?? const [])
            ShopPhysicalMessage(
              raw['author'] as String,
              raw['time'] as String,
              raw['text'] as String,
              initials: raw['initials'] as String? ?? '',
            ),
        ],
      );
}
