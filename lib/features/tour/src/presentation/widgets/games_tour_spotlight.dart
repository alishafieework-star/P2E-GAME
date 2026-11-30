import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

/// Source Tour focus ring. Home keeps its independent HTML painter.
enum GamesTourFocusShape { section, compactCard, control }

extension on GamesTourFocusShape {
  double get outerRadius => switch (this) {
    GamesTourFocusShape.section => GamesComponentMetrics.tourFocusOuterRadius,
    GamesTourFocusShape.compactCard =>
      GamesComponentMetrics.tourCardOuterRadius,
    GamesTourFocusShape.control => MissionTourSources.historyFocusOuterRadius,
  };
  double get greyRadius => switch (this) {
    GamesTourFocusShape.section => GamesComponentMetrics.tourFocusGreyRadius,
    GamesTourFocusShape.compactCard => GamesComponentMetrics.tourCardGreyRadius,
    GamesTourFocusShape.control => MissionTourSources.historyFocusGreyRadius,
  };
}

class GamesTourSpotlight extends StatelessWidget {
  const GamesTourSpotlight({
    super.key,
    required this.hole,
    this.shape = GamesTourFocusShape.section,
    this.fromShape,
    this.progress = 1,
    this.elementPrefix = 'tour.games',
    this.sourceNodeId,
  }) : assert(progress >= 0 && progress <= 1);

  /// Outer blue ring bounds, already constrained to the overlay's safe edges.
  final Rect? hole;
  final GamesTourFocusShape shape;
  final GamesTourFocusShape? fromShape;
  final double progress;
  final String elementPrefix;
  final String? sourceNodeId;

  @override
  Widget build(BuildContext context) => ElementIdentity(
    elementId: '$elementPrefix.focus',
    runtimeLocator: UiIdentityScope.resolve(context),
    componentId: 'tour.focus-ring',
    structureRef: 'tour.focus-ring',
    fileKey: 'fIJ70UuEUkL93YMFsNeket',
    variantId:
        sourceNodeId ??
        (shape == GamesTourFocusShape.compactCard
            ? '23115:78162'
            : '23115:85076'),
    componentSetId: null,
    rawSetName: 'Tour Focus Ring',
    rawVariantName: 'Default',
    variants: {'shape': shape.name},
    declared: {'hole': hole?.toString()},
    resolved: {
      'padding': GamesComponentMetrics.tourFocusPadding,
      'outerRadius': shape.outerRadius,
      'greyRadius': shape.greyRadius,
    },
    child: CustomPaint(
      painter: _FocusPainter(
        hole,
        shape,
        fromShape ?? shape,
        progress,
        const ThemedRole(
          dark: 'Outline/Base',
          light: 'Outline/Base',
        ).resolve(context),
        const ThemedRole(
          dark: 'Action/Accent',
          light: 'Action/Accent',
        ).resolve(context),
      ),
      child: const SizedBox.expand(),
    ),
  );
}

class _FocusPainter extends CustomPainter {
  const _FocusPainter(
    this.hole,
    this.shape,
    this.fromShape,
    this.progress,
    this.outline,
    this.accent,
  );
  final Rect? hole;
  final GamesTourFocusShape shape;
  final GamesTourFocusShape fromShape;
  final double progress;
  final Color outline, accent;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = hole;
    final grey = outer?.deflate(GamesComponentMetrics.tourFocusGreyInset);
    final targetOuter = shape.outerRadius;
    final targetGrey = shape.greyRadius;
    final fromOuter = fromShape.outerRadius;
    final fromGrey = fromShape.greyRadius;
    final outerRadius = fromOuter + (targetOuter - fromOuter) * progress;
    final greyRadius = fromGrey + (targetGrey - fromGrey) * progress;
    final path = Path()..addRect(Offset.zero & size);
    final cut = grey == null || grey.isEmpty
        ? path
        : Path.combine(
            PathOperation.difference,
            path,
            Path()..addRRect(
              RRect.fromRectAndRadius(grey, Radius.circular(greyRadius)),
            ),
          );
    canvas.drawPath(
      cut,
      Paint()
        ..color = HtmlJourneyTokens.playNowHover.withValues(
          alpha: HtmlJourneyTokens.overlayAlpha,
        ),
    );
    if (outer == null || outer.isEmpty || grey == null || grey.isEmpty) return;
    // Draw both strokes inside their bounds; neither can be clipped at an edge.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        outer.deflate(GamesComponentMetrics.tourFocusBlueStroke / 2),
        Radius.circular(
          outerRadius - GamesComponentMetrics.tourFocusBlueStroke / 2,
        ),
      ),
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = GamesComponentMetrics.tourFocusBlueStroke,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        grey.deflate(GamesComponentMetrics.tourFocusGreyStroke / 2),
        Radius.circular(
          greyRadius - GamesComponentMetrics.tourFocusGreyStroke / 2,
        ),
      ),
      Paint()
        ..color = outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = GamesComponentMetrics.tourFocusGreyStroke,
    );
  }

  @override
  bool shouldRepaint(_FocusPainter oldDelegate) =>
      oldDelegate.hole != hole ||
      oldDelegate.shape != shape ||
      oldDelegate.fromShape != fromShape ||
      oldDelegate.progress != progress ||
      oldDelegate.outline != outline ||
      oldDelegate.accent != accent;
}
