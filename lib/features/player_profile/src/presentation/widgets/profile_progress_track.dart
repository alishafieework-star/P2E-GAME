import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'account_instance_identity.dart';
import '../../../../../shared/widgets/page_entrance_aware.dart';

enum ProfileProgressKind { aggregate, achievement }

/// D-244: source linear progress; this is not the deferred Profile ring motion.
class ProfileProgressTrack extends StatefulWidget {
  const ProfileProgressTrack({
    super.key,
    required this.elementId,
    required this.kind,
    required this.value,
    required this.label,
    required this.valueLabel,
  }) : assert(value >= 0 && value <= 1);
  final String elementId, label, valueLabel;
  final ProfileProgressKind kind;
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
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return accountInstanceIdentity(
      context,
      elementId: widget.elementId,
      componentId: 'account.profile-progress',
      sourceNode: widget.kind == ProfileProgressKind.aggregate
          ? '23168:224915'
          : '23168:224947',
      rawName: 'Line Progress',
      variants: {'kind': widget.kind.name},
      child: Semantics(
        label: widget.label,
        value: widget.valueLabel,
        child: ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadiusDirectional.circular(
              SettingsProfileInstanceMetrics.achievementProgressRadius,
            ),
            child: SizedBox(
              height: SettingsProfileInstanceMetrics.achievementProgressHeight,
              width: double.infinity,
              child: ColoredBox(
                color: roles.surfaceContainerHighest,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      key: ValueKey('${widget.elementId}.fill'),
                      widthFactor: _tween.transform(_curve.value),
                      heightFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadiusDirectional.circular(
                            SettingsProfileInstanceMetrics
                                .achievementProgressRadius,
                          ),
                          gradient: widget.kind == ProfileProgressKind.aggregate
                              ? SettingsProfileInstanceGradients
                                    .achievementAggregate
                              : SettingsProfileInstanceGradients.achievementRow,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
