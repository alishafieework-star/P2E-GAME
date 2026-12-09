import 'package:flutter/widgets.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Retains all Navigator trees; only transitions touching Shop/Mission animate.
class ShopMissionBranchMotion extends StatefulWidget {
  const ShopMissionBranchMotion({
    super.key,
    required this.index,
    required this.children,
  });
  final int index;
  final List<Widget> children;
  @override
  State<ShopMissionBranchMotion> createState() =>
      _ShopMissionBranchMotionState();
}

class _ShopMissionBranchMotionState extends State<ShopMissionBranchMotion>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: ShopMotion.duration(ShopMetrics.transitionMs),
    value: 1,
  );
  int? _previous;
  @override
  void didUpdateWidget(ShopMissionBranchMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    _previous = oldWidget.index;
    final related = [
      oldWidget.index,
      widget.index,
    ].any((i) => i == 1 || i == 4);
    if (related && !MediaQuery.disableAnimationsOf(context)) {
      _clock.forward(from: 0);
    } else {
      _clock.value = 1;
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _clock,
    builder: (context, _) {
      final t = ShopMotion.ease.transform(_clock.value);
      return Stack(
        fit: StackFit.expand,
        children: [
          for (var i = 0; i < widget.children.length; i++)
            Offstage(
              offstage:
                  i != widget.index && (i != _previous || _clock.isCompleted),
              child: TickerMode(
                enabled: i == widget.index,
                child: IgnorePointer(
                  ignoring: i != widget.index || !_clock.isCompleted,
                  child: Opacity(
                    opacity: i == widget.index ? t : 1 - t,
                    child: widget.children[i],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
