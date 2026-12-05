import 'package:mygame_p2e/core/errors/app_failure.dart';

import 'shop_catalog.dart';

/// Supported client states, not remotely executable UI.
enum ShopPhysicalStep {
  identity,
  reviewing,
  verified,
  rejected,
  address,
  review,
  received,
  inventory,
  delivery,
  voucher,
  discount,
  support,
  ticketSent,
  ticket,
  howTo,
}

enum ShopPhysicalAction {
  start,
  read,
  retryIdentity,
  submitIdentity,
  refreshIdentity,
  address,
  saveAddress,
  confirm,
  inventory,
  item,
  support,
  sendTicket,
  ticket,
  reply,
  resolve,
  howTo,
  uploadIdentityPhoto,
}

/// A saved backend-owned address reference, not a client-authored delivery draft.
final class ShopDeliveryAddressReference {
  const ShopDeliveryAddressReference(this.id);
  final String id;
}

final class ShopDeliveryAddress {
  const ShopDeliveryAddress({
    required this.id,
    required this.kind,
    required this.address,
    required this.plaque,
    required this.unit,
    required this.postalCode,
    required this.isDefault,
  });
  final String id, kind, address, plaque, unit, postalCode;
  final bool isDefault;
}

final class ShopDeliveryBook {
  const ShopDeliveryBook({required this.addresses, required this.hasUnread});
  final List<ShopDeliveryAddress> addresses;
  final bool hasUnread;
}

final class ShopPhysicalPhoto {
  const ShopPhysicalPhoto({required this.reference, required this.name});
  final String reference, name;
}

final class ShopPhysicalItem {
  const ShopPhysicalItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.status,
    this.used = false,
    this.imageUrl,
  });
  final String id, kind, title, subtitle, status;
  final bool used;
  final String? imageUrl;
}

final class ShopPhysicalMessage {
  const ShopPhysicalMessage(
    this.author,
    this.time,
    this.text, {
    this.initials = '',
  });
  final String author, time, text;
  final String initials;
}

/// Read model for the physical redemption and owned inventory journey.
final class ShopPhysicalSnapshot {
  const ShopPhysicalSnapshot({
    required this.reference,
    required this.step,
    this.values = const {},
    this.items = const [],
    this.messages = const [],
    this.media = const [],
  });
  final String reference;
  final ShopPhysicalStep step;
  final Map<String, String> values;
  final List<ShopPhysicalItem> items;
  final List<ShopPhysicalMessage> messages;
  final List<ShopPrizeMedia> media;
  String value(String key) => values[key] ?? '';
}

abstract interface class ShopPhysicalRepository {
  Future<Result<ShopPhysicalPhoto>> uploadIdentityPhoto({
    required String reference,
    required String fileName,
    required List<int> bytes,
  });
  Future<Result<ShopPhysicalSnapshot>> physical({
    required ShopPhysicalAction action,
    String? reference,
    String? sku,
    Map<String, String> fields = const {},
  });
}
