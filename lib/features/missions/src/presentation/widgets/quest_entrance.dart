import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

class QuestEntrance extends StatefulWidget {
  const QuestEntrance({super.key, required this.child, this.index = 0})
    : assert(index >= 0);
  final int index;
  final Widget child;
  @override
  State<QuestEntrance> createState() => _QuestEntranceState();
}

class _QuestEntranceState extends State<QuestEntrance>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: ShopMotion.duration(ShopMetrics.missionEntranceMs),
  );
  Timer? _delay;
  var _armed = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _armed = true;
      _delay?.cancel();
      _clock.value = 1;
      return;
    }
    if (_armed) return;
    _armed = true;
    _delay = Timer(
      ShopMotion.duration(
        ShopMetrics.missionEntranceDelayMs +
            widget.index * ShopMetrics.missionEntranceStaggerMs,
      ),
      () {
        if (mounted) _clock.forward();
      },
    );
  }

  @override
  void dispose() {
    _delay?.cancel();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _clock,
    child: widget.child,
    builder: (context, child) {
      final t = ShopMotion.ease.transform(_clock.value);
      return Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, ShopMetrics.missionEntranceShift * (1 - t)),
          child: child,
        ),
      );
    },
  );
}
