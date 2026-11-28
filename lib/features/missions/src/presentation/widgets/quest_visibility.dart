import 'package:flutter/widgets.dart';

/// Pauses decorative motion and live countdown subscriptions outside the
/// viewport. Scroll listeners only schedule measurement; no idle polling runs.
class QuestVisibility extends StatefulWidget {
  const QuestVisibility({super.key, required this.child});
  final Widget child;
  @override
  State<QuestVisibility> createState() => _QuestVisibilityState();
}

class _QuestVisibilityState extends State<QuestVisibility>
    with WidgetsBindingObserver {
  final _bounds = GlobalKey();
  final _positions = <ScrollPosition>{};
  var _visible = false;
  var _foreground = true;
  var _scheduled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final position in _positions) {
      position.removeListener(_schedule);
    }
    _positions.clear();
    // A shelf has both horizontal paging and an outer vertical scroll view.
    context.visitAncestorElements((element) {
      if (element is StatefulElement && element.state is ScrollableState) {
        _positions.add((element.state as ScrollableState).position);
      }
      return true;
    });
    for (final position in _positions) {
      position.addListener(_schedule);
    }
    _schedule();
  }

  @override
  void didUpdateWidget(QuestVisibility oldWidget) {
    super.didUpdateWidget(oldWidget);
    _schedule();
  }

  void _schedule() {
    if (_scheduled || !mounted) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted) return;
      final box = _bounds.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.hasSize) return;
      final viewport = Offset.zero & MediaQuery.sizeOf(context);
      final bounds = box.localToGlobal(Offset.zero) & box.size;
      final visible = bounds.overlaps(viewport);
      if (visible != _visible) setState(() => _visible = visible);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final foreground = state == AppLifecycleState.resumed;
    if (_foreground != foreground) setState(() => _foreground = foreground);
    if (foreground) _schedule();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final position in _positions) {
      position.removeListener(_schedule);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    key: _bounds,
    child: TickerMode(enabled: _visible && _foreground, child: widget.child),
  );
}
