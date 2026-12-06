import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

final _pendingPushes = Expando<Set<String>>();

enum RouteOrigin { account, shop }

/// Coalesce repeated taps from the same page until the pushed route returns.
Future<T?> pushOnce<T>(
  BuildContext context,
  String location, {
  RouteOrigin? origin,
}) async {
  if (!context.mounted) return null;
  final router = GoRouter.of(context);
  // A redirect can remove both pages without completing the push's future.
  // A newly mounted caller must be able to open the same destination again.
  final owner = ModalRoute.of(context) ?? context;
  final pending = _pendingPushes[owner] ??= <String>{};
  if (!pending.add(location)) return null;
  try {
    return await router.push<T>(location, extra: origin);
  } finally {
    pending.remove(location);
  }
}
