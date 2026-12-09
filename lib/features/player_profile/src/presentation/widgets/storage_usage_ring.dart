import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import '../../../../../shared/widgets/page_entrance_aware.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

enum StorageRingSlice {
  gamesData(SettingsProfileInstanceColors.storageGames),
  reelsAndVideos(SettingsProfileInstanceColors.storageReels),
  images(SettingsProfileInstanceColors.storageImages),
  cache(SettingsProfileInstanceColors.storageCache),
  other(SettingsProfileInstanceColors.storageOther);

  const StorageRingSlice(this.color);
  final Color color;
}

/// Prepared display values, not storage/account authority. Null at the widget
/// boundary means unavailable; a measured empty inventory contains five zeros.
final class StorageRingValues {
  StorageRingValues(Map<StorageRingSlice, double> fractions)
    : fractions = Map.unmodifiable(fractions) {
    final total = fractions.values.fold(0.0, (a, b) => a + b);
    if (fractions.length != StorageRingSlice.values.length ||
        StorageRingSlice.values.any((slice) => !fractions.containsKey(slice)) ||
        fractions.values.any((value) => !value.isFinite || value < 0) ||
        (total != 0 && (total - 1).abs() > 1e-9)) {
      throw const FormatException('Complete measured ring fractions required');
    }
  }

  final Map<StorageRingSlice, double> fractions;
}

/// D-317. Reused by the measured-byte adapter and actual animated presentation.
Map<T, double> sequentialStorageRingFractions<T>(
  Iterable<T> order,
  Map<T, double> targets,
  double progress,
) {
  if (!progress.isFinite) {
    throw const FormatException('Finite reveal progress required');
  }
  if (progress >= 1) return Map.unmodifiable(targets);
  var remaining = progress.clamp(0.0, 1.0);
  return Map.unmodifiable({
    for (final slice in order)
      slice: () {
        final visible = remaining.clamp(0.0, targets[slice]!);
        remaining = (remaining - visible).clamp(0.0, 1.0);
        return visible;
      }(),
  });
}

/// Source228186. A single mounted page keeps this widget's key stable while its
/// measured payload changes. The caller renders unavailable copy separately.
class StorageUsageRing extends StatefulWidget {
  const StorageUsageRing({super.key, required this.values, this.center});

  final StorageRingValues? values;
  final Widget? center;

  @override
  State<StorageUsageRing> createState() => _StorageUsageRingState();
}

class _StorageUsageRingState extends State<StorageUsageRing>
    with SingleTickerProviderStateMixin, PageEntranceAware {
  late final _motion = AnimationController(
    vsync: this,
    duration: AccountMenuTokens.pagePush,
  );
  static final _empty = {
    for (final slice in StorageRingSlice.values) slice: 0.0,
  };
  Map<StorageRingSlice, double> _target = _empty;
  Map<StorageRingSlice, double> _fromVisible = _empty;
  Map<StorageRingSlice, double> _fromLayout = _empty;
  bool _entered = false;
  bool _sequential = true;
  bool _reduced = false;
  bool _hasStarted = false;
  bool _pending = false;
  @override
  void onPageEntered() => _playWhenVisible();

  void _playWhenVisible() {
    if (_reduced) {
      _pending = false;
      _hasStarted = true;
      _motion.value = 1;
    } else if (_pending && pageIsVisible) {
      _pending = false;
      _hasStarted = true;
      _motion.forward(from: 0);
    }
  }

  double get _progress => AccountMenuTokens.enterCurve.transform(_motion.value);

  Map<StorageRingSlice, double> _interpolate(
    Map<StorageRingSlice, double> from,
  ) => {
    for (final slice in StorageRingSlice.values)
      slice: lerpDouble(from[slice], _target[slice], _progress)!,
  };

  Map<StorageRingSlice, double> get _visible => _sequential
      ? sequentialStorageRingFractions(
          StorageRingSlice.values,
          _target,
          _progress,
        )
      : _interpolate(_fromVisible);

  Map<StorageRingSlice, double> get _layout =>
      _sequential ? _target : _interpolate(_fromLayout);

  void _acceptValues() {
    final values = widget.values;
    if (values == null) {
      _motion.stop();
      return;
    }
    if (_entered && mapEquals(values.fractions, _target)) {
      if (_pending) {
        _playWhenVisible();
        return;
      }
      if (_motion.value < 1 && !_motion.isAnimating) {
        if (_reduced) {
          _motion.value = 1;
        } else if (pageIsVisible) {
          _motion.forward();
        } else {
          _pending = true;
        }
      }
      return;
    }
    _fromVisible = _visible;
    _fromLayout = _layout;
    _sequential = !_hasStarted;
    _entered = true;
    _target = values.fractions;
    _motion.value = 0;
    _pending = true;
    _playWhenVisible();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    if (!_entered) _acceptValues();
    if (_reduced) _motion.value = 1;
    _playWhenVisible();
  }

  @override
  void didUpdateWidget(StorageUsageRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    _acceptValues();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => accountInstanceIdentity(
    context,
    elementId: 'settings.storage.ring',
    componentId: 'account.storage-ring',
    sourceNode: '23168:228186',
    rawName: 'Donut',
    child: ExcludeSemantics(
      child: SizedBox.square(
        dimension: SettingsProfileInstanceMetrics.storageRingSize,
        child: widget.values == null
            ? null
            : AnimatedBuilder(
                animation: _motion,
                child: widget.center,
                builder: (context, child) => CustomPaint(
                  painter: StorageRingPainter(
                    visible: _visible,
                    layout: _layout,
                  ),
                  child: Center(child: child),
                ),
              ),
      ),
    ),
  );
}

/// Source ellipse geometry; visible sweeps can grow independently of their
/// allocated final slots during entrance. Physical clockwise order is invariant.
class StorageRingPainter extends CustomPainter {
  StorageRingPainter({required this.visible, required this.layout});
  final Map<StorageRingSlice, double> visible, layout;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.shortestSide / 2;
    final inner = outer * SettingsProfileInstanceMetrics.storageRingInnerRatio;
    final outerRect = Rect.fromCircle(center: center, radius: outer);
    final innerRect = Rect.fromCircle(center: center, radius: inner);
    // PHYSICAL: source Storage segments progress clockwise from12o'clock.
    var start = -math.pi / 2;
    for (final slice in StorageRingSlice.values) {
      final slot = layout[slice]! * math.pi * 2;
      final gap = math.min(
        SettingsProfileInstanceMetrics.storageRingGapRadians,
        slot / 2,
      );
      final sweep = slot == 0
          ? 0.0
          : (slot - gap) * (visible[slice]! / layout[slice]!).clamp(0.0, 1.0);
      if (sweep > 0) {
        final angle = start + gap / 2;
        final path = Path()
          ..arcTo(outerRect, angle, sweep, true)
          ..arcTo(innerRect, angle + sweep, -sweep, false)
          ..close();
        canvas.drawPath(path, Paint()..color = slice.color);
      }
      start += slot;
    }
  }

  @override
  bool shouldRepaint(StorageRingPainter oldDelegate) =>
      !mapEquals(visible, oldDelegate.visible) ||
      !mapEquals(layout, oldDelegate.layout);
}
