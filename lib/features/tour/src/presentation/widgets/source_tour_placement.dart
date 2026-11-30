import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

/// Adapts source-relative placement to a measured target and actual text size.
class SourceTourPlacement extends SingleChildLayoutDelegate {
  const SourceTourPlacement({
    required this.hole,
    required this.source,
    required this.direction,
  });

  final Rect hole;
  final SourceTourStepGeometry source;
  final TextDirection direction;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    const margin = HtmlJourneyTokens.trMargin;
    return BoxConstraints.tightFor(
      width: math.min(
        source.tip.width,
        math.max(0, constraints.maxWidth - 2 * margin),
      ),
    ).copyWith(maxHeight: math.max(0, constraints.maxHeight - 2 * margin));
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    const margin = HtmlJourneyTokens.trMargin;
    final below = source.tip.top >= source.focus.bottom;
    final gap = below
        ? source.tip.top - source.focus.bottom
        : source.focus.top - source.tip.bottom;
    final preferred = below
        ? hole.bottom + gap
        : hole.top - gap - childSize.height;
    final alternate = below
        ? hole.top - gap - childSize.height
        : hole.bottom + gap;
    final maxY = math.max(margin, size.height - childSize.height - margin);
    final y = preferred >= margin && preferred <= maxY
        ? preferred
        : alternate >= margin && alternate <= maxY
        ? alternate
        : preferred.clamp(margin, maxY).toDouble();
    final sourceOffset = source.focus.center.dx - source.tip.left;
    final offset = direction == TextDirection.ltr
        ? sourceOffset
        : childSize.width - sourceOffset;
    final maxX = math.max(margin, size.width - childSize.width - margin);
    return Offset((hole.center.dx - offset).clamp(margin, maxX).toDouble(), y);
  }

  @override
  bool shouldRelayout(SourceTourPlacement oldDelegate) =>
      oldDelegate.hole != hole ||
      oldDelegate.source != source ||
      oldDelegate.direction != direction;
}
