import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

final _pendingPushes = Expando<Set<String>>();

enum RouteOrigin { account }

/// Coalesce repeated taps until the pushed route returns. No page state is kept.
Future<T?> pushOnce<T>(
  BuildContext context,
  String location, {
  RouteOrigin? origin,
}) async {
  if (!context.mounted) return null;
  final router = GoRouter.of(context);
  final pending = _pendingPushes[router] ??= <String>{};
  if (!pending.add(location)) return null;
  try {
    return await router.push<T>(location, extra: origin);
  } finally {
    pending.remove(location);
  }
}
