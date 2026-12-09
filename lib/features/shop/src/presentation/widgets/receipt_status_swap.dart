import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// HTML .st.sw: fade/translate for 180ms, replace content after 120ms,
/// then reverse to the resting state. The reward beside it does not move.
class ReceiptStatusSwap extends StatefulWidget {
  const ReceiptStatusSwap({
    super.key,
    required this.stateKey,
    required this.child,
  });
  final Object stateKey;
  final Widget child;
  @override
  State<ReceiptStatusSwap> createState() => _ReceiptStatusSwapState();
}

class _ReceiptStatusSwapState extends State<ReceiptStatusSwap> {
  late Widget _shown = widget.child;
  var _visible = true;
  Timer? _delay;
  @override
  void didUpdateWidget(ReceiptStatusSwap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.stateKey == oldWidget.stateKey) {
      // A content/locale refresh must not replay the phase animation or leave
      // old copy mounted indefinitely.
      if (_visible) _shown = widget.child;
      return;
    }
    _delay?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) {
      _shown = widget.child;
      _visible = true;
      return;
    }
    _visible = false;
    _delay = Timer(ShopMotion.duration(ShopMetrics.receiptSwapDelayMs), () {
      if (!mounted) return;
      setState(() {
        _shown = widget.child;
        _visible = true;
      });
    });
  }

  @override
  void dispose() {
    _delay?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : ShopMotion.duration(ShopMetrics.receiptSwapMs),
    curve: ShopMotion.statusSwap,
    tween: Tween(end: _visible ? 1 : 0),
    child: _shown,
    builder: (context, value, child) => Opacity(
      opacity: value,
      child: Transform.translate(
        offset: Offset(0, ShopMetrics.gapXs * (1 - value)),
        child: child,
      ),
    ),
  );
}
