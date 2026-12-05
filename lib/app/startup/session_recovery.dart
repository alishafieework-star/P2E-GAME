import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Composition supplies local recovery only; completion never authenticates a
/// player. Default hosts and remote auth retain their existing startup contract.
final startupSessionRecoveryProvider = FutureProvider<void>(
  (_) async {},
  // D-311: retain the receipt and surface the error immediately. Only the
  // explicit Retry control restarts local recovery, including parser/IO errors.
  retry: (_, _) => null,
);
