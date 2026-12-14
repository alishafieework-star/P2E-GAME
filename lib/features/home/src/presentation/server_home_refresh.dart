import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/time/clock.dart';
import 'package:mygame_p2e/core/time/server_time.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';

import 'server_home_providers.dart';

/// When the server-driven Home reads again (audit 2, C4/C5; audit 5, R6):
/// back in the foreground after a while or on a new Tehran day, and on its own
/// while something failed to load.
class ServerHomeRefresh extends ConsumerStatefulWidget {
  const ServerHomeRefresh({
    required this.child,
    super.key,
    this.stale = const Duration(minutes: 5),
    this.retryEvery = const Duration(seconds: 15),
  });

  final Widget child;
  final Duration stale, retryEvery;

  @override
  ConsumerState<ServerHomeRefresh> createState() => _ServerHomeRefreshState();
}

class _ServerHomeRefreshState extends ConsumerState<ServerHomeRefresh> {
  late final AppLifecycleListener _lifecycle;
  Timer? _retry;
  late DateTime _read;

  DateTime get _now => ref.read(clockProvider).now();

  @override
  void initState() {
    super.initState();
    _read = _now;
    _lifecycle = AppLifecycleListener(onResume: _resumed, onHide: _pause);
    _start();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _retry?.cancel();
    super.dispose();
  }

  void _start() {
    _retry?.cancel();
    _retry = Timer.periodic(widget.retryEvery, (_) => _retryFailed());
  }

  void _pause() => _retry?.cancel();

  void _resumed() {
    _start();
    final now = _now;
    if (now.difference(_read) < widget.stale &&
        tehranDay(now) == tehranDay(_read)) {
      return;
    }
    _read = now;
    refreshHome(ref);
    ref.invalidate(balanceProvider);
    ref.invalidate(profileProvider);
  }

  void _retryFailed() {
    if (!mounted || !TickerMode.valuesOf(context).enabled) return;
    final layout = ref.read(homeLayoutProvider);
    if (layout.hasError && !layout.isLoading) {
      ref.invalidate(homeLayoutProvider);
      return;
    }
    for (final section in layout.value?.sections ?? const []) {
      final state = ref.read(homeSectionProvider(section));
      if (state.hasError && !state.isLoading) {
        ref.invalidate(homeSectionProvider(section));
      }
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
