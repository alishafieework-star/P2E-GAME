import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;

/// Prepares finite top-level tour sections without moving their scroll offset.
/// Features consume this shared layout signal, never the tour feature itself.
class TourLayoutScope extends InheritedWidget {
  const TourLayoutScope({
    super.key,
    required this.active,
    required super.child,
  });

  final bool active;

  static ScrollCacheExtent? cacheExtentOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TourLayoutScope>()?.active ==
          true
      // Layout the finite supplied sections, not independently paged lists or
      // their nested horizontal shelves. No discovery scroll is necessary.
      // Viewport adds leading + trailing cache, so keep their sum finite.
      ? const ScrollCacheExtent.pixels(double.maxFinite / 4)
      : null;

  @override
  bool updateShouldNotify(TourLayoutScope oldWidget) =>
      active != oldWidget.active;
}
