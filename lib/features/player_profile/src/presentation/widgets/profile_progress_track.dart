import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../../shared/widgets/page_entrance_aware.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';

/// D-244: source linear progress; this is not the deferred Profile ring motion.
class ProfileProgressTrack extends StatefulWidget {
  const ProfileProgressTrack({
    super.key,
    required this.elementId,
    required this.value,
    required this.label,
    required this.valueLabel,
  }) : assert(value >= 0 && value <= 1);
  final String elementId, label, valueLabel;
  final double value;

  @override
  State<ProfileProgressTrack> createState() => _ProfileProgressTrackState();
}

class _ProfileProgressTrackState extends State<ProfileProgressTrack>
    with SingleTickerProviderStateMixin, PageEntranceAware {
  late final _controller = AnimationController(
    vsync: this,
    duration: AccountMenuTokens.pagePush,
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: AccountMenuTokens.enterCurve,
  );
  Tween<double> _tween = Tween(begin: 0, end: 0);
  bool _initialized = false;
  bool _reduced = false;
  bool _pending = false;

  @override
  void onPageEntered() => _play();

  void _play() {
    if (_reduced) {
      _pending = false;
      _controller.value = 1;
    } else if (_pending && pageIsVisible) {
      _pending = false;
      _controller.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    final first = !_initialized;
    final becameReduced = reduced && !_reduced;
    _initialized = true;
    _reduced = reduced;
    if (first) {
      _target(from: 0);
    } else if (becameReduced) {
      _target();
    }
  }

  @override
  void didUpdateWidget(covariant ProfileProgressTrack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _target();
  }

  void _target({double? from}) {
    final start = from ?? _tween.transform(_curve.value);
    _controller.stop();
    _tween = Tween(begin: _reduced ? widget.value : start, end: widget.value);
    if (_reduced || start == widget.value) {
      _controller.value = 1;
    } else {
      _controller.value = 0;
      _pending = true;
      _play();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    value: widget.valueLabel,
    child: ExcludeSemantics(
      // D-413: Master Line Progress `20433:223383` is the Progress Bar
      // `19882:62` Brand track. The D-244 entrance motion stays here;
      // AppProgressBar only paints the current value.
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => AppProgressBar(
          elementId: widget.elementId,
          value: _tween.transform(_curve.value),
          tone: AppProgressTone.brand,
          animated: false,
        ),
      ),
    ),
  );
}
