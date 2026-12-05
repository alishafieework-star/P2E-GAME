import 'package:flutter/widgets.dart';

import '../../features/player_profile/player_profile_data.dart'
    show AccountAddress;
import '../../features/shop/shop.dart' show ShopDeliveryAddressReference;
import '../../shared/navigation/push_once.dart';

/// D-280: Shop enters Map directly; only a confirmed saved address ID crosses back.
Future<ShopDeliveryAddressReference?> pickShopDeliveryAddress(
  BuildContext context, {
  required bool Function() current,
}) async {
  if (!current() || !context.mounted) return null;
  final saved = await pushOnce<AccountAddress>(context, '/account/address-map');
  if (!current() || saved == null || saved.id.isEmpty) return null;
  return ShopDeliveryAddressReference(saved.id);
}
