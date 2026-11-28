import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/shop_repository.dart';

/// Bound in homeBindings. Tests override with an in-process fake.
final shopRepositoryProvider = Provider<ShopRepository>(
  (ref) => throw StateError('Shop composition missing'),
);
