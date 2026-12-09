import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';

/// Master Tour Focus Ring (FIG-034, `20047:302`), shared by every tour (D-403).
///
/// [hole] is the grey frame: the target plus 6 on each side, with the target
/// radius plus 6 as [radius]. The scrim is cut there. The grey 1.5 line sits
/// inside that frame. The blue 1px line sits inside a frame 4 larger again,
/// with radius plus 4. A full-width target ([flat]) runs past the screen edges
/// with radius 0, so only the top and bottom lines show.
///
/// [pulse] (0..1) is the Home tour's HTML pulse (D-240), drawn as a motion
/// layer on top of the ring. Callers own every animation value.
class TourSpotlight extends StatelessWidget {
  const TourSpotlight({
    super.key,
    required this.hole,
    required this.radius,
    this.pulse = 0,
    this.flat = false,
    this.elementId = 'tour.focus',
  }) : assert(pulse >= 0 && pulse <= 1);

  final Rect? hole;
  final double radius, pulse;
  final bool flat;
  final String elementId;

  /// Master: the blue line is 4 outside the grey frame.
  static const double ringGap = 4;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return ElementIdentity(
      elementId: elementId,
      runtimeLocator: UiIdentityScope.resolve(context),
      componentId: 'tour.focus-ring',
      structureRef: 'tour.focus-ring',
      fileKey: DesignSource.masterFileKey,
      variantId: '20047:302',
      componentSetId: null,
      rawSetName: 'Tour Focus Ring',
      rawVariantName: 'Default',
      variants: {'flat': '$flat'},
      declared: {'hole': hole?.toString()},
      resolved: {'radius': radius, 'ringGap': ringGap},
      child: CustomPaint(
        painter: _RingPainter(
          hole: hole,
          radius: radius,
          pulse: pulse,
          flat: flat,
          outline: roles.color('Outline/Base'),
          accent: roles.color('Action/Accent'),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.hole,
    required this.radius,
    required this.pulse,
    required this.flat,
    required this.outline,
    required this.accent,
  });

  final Rect? hole;
  final double radius, pulse;
  final bool flat;
  final Color outline, accent;

  @override
  void paint(Canvas canvas, Size size) {
    final screen = Offset.zero & size;
    final raw = hole;
    // Full width: reach past both edges so the side lines are off screen.
    final reach =
        TourSpotlight.ringGap + GamesComponentMetrics.tourFocusGreyStroke;
    final grey = raw == null || raw.isEmpty
        ? null
        : flat
        ? Rect.fromLTRB(-reach, raw.top, size.width + reach, raw.bottom)
        : raw;
    final greyRadius = flat ? 0.0 : radius;
    final cut = grey == null
        ? (Path()..addRect(screen))
        : Path.combine(
            PathOperation.difference,
            Path()..addRect(screen),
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
    if (grey == null) return;
    const greyStroke = GamesComponentMetrics.tourFocusGreyStroke;
    const blueStroke = GamesComponentMetrics.tourFocusBlueStroke;
    final outer = grey.inflate(TourSpotlight.ringGap);
    final outerRadius = flat ? 0.0 : greyRadius + TourSpotlight.ringGap;
    // Figma strokes are inside their frames.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        outer.deflate(blueStroke / 2),
        Radius.circular(flat ? 0 : outerRadius - blueStroke / 2),
      ),
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = blueStroke,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        grey.deflate(greyStroke / 2),
        Radius.circular(flat ? 0 : greyRadius - greyStroke / 2),
      ),
      Paint()
        ..color = outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = greyStroke,
    );
    if (pulse == 0 || flat) return;
    // Home HTML pulse (D-240): unchanged values, around the blue line.
    final peak = HtmlJourneyTokens.edgeFadeStop;
    final opacity = pulse < peak ? pulse / peak : (1 - pulse) / (1 - peak);
    final grow = HtmlJourneyTokens.tourPulsePad * 2;
    final scaleX = 1 + grow / outer.width * pulse;
    final scaleY = 1 + grow / outer.height * pulse;
    canvas.save();
    canvas.translate(outer.center.dx, outer.center.dy);
    canvas.scale(scaleX, scaleY);
    canvas.translate(-outer.center.dx, -outer.center.dy);
    canvas.drawRRect(
      RRect.fromRectAndRadius(outer, Radius.circular(outerRadius)),
      Paint()
        ..color = HtmlJourneyTokens.splashGradientMid.withValues(
          alpha: HtmlJourneyTokens.tourPulseAlpha * opacity.clamp(0.0, 1.0),
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = HtmlJourneyTokens.cbBorder,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.hole != hole ||
      old.radius != radius ||
      old.pulse != pulse ||
      old.flat != flat ||
      old.outline != outline ||
      old.accent != accent;
}
