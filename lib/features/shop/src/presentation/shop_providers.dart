import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';

import '../domain/shop_repository.dart';
import '../domain/shop_physical.dart';

/// Composition root connects the shared address family without a feature import.
final shopDeliveryAddressPickerProvider =
    Provider<Future<ShopDeliveryAddressReference?> Function(BuildContext)?>(
      (_) => null,
    );
final shopDeliveryV2AvailableProvider = Provider<bool>((_) => false);
final shopIdentityVerificationAvailableProvider = Provider<bool>((_) => false);
final shopDeliveryAddressBookProvider =
    FutureProvider.autoDispose<ShopDeliveryBook?>((_) async => null);

/// Bound in homeBindings. Tests override with an in-process fake.
final shopRepositoryProvider = Provider<ShopRepository>(
  (ref) => throw StateError('Shop composition missing'),
);
