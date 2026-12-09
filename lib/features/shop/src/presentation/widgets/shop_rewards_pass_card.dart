import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// Display-ready numeric runs; no parsing or localization inside the artwork.
class ShopRewardTextParts {
  const ShopRewardTextParts({required this.amount, required this.unit});
  final String amount, unit;
}

/// The seven-milestone MCI Rewards Pass and its original source anatomy.
class ShopRewardsPassCard extends StatelessWidget {
  const ShopRewardsPassCard({
    super.key,
    required this.elementId,
    this.runtimeLocator,
    required this.title,
    required this.body,
    required this.seasonLabel,
    required this.daysLeft,
    required this.pointsLabel,
    required this.nextRewardLabel,
    required this.nextRewardAmount,
    required this.completedSteps,
    this.totalSteps = 7,
    required this.ctaLabel,
    this.pointsIcon = const AssetAppIcon(AppIconId.crown, decorative: true),
    this.clockIcon,
    this.daysText,
    this.pointsText,
    this.nextRewardText,
    this.onCta,
  }) : assert(totalSteps == 7, 'The source Rewards Pass has seven milestones.'),
       assert(completedSteps >= 0 && completedSteps <= totalSteps);
  final String elementId;
  final UiRuntimeLocator? runtimeLocator;
  final String title, body, seasonLabel, daysLeft, pointsLabel;
  final String nextRewardLabel, nextRewardAmount, ctaLabel;
  final int completedSteps, totalSteps;
  final AppIcon pointsIcon;
  final AppIcon? clockIcon;
  final ShopRewardTextParts? daysText, pointsText, nextRewardText;
  final VoidCallback? onCta;

  @override
  Widget build(BuildContext context) => ShopFrame(
    elementId: elementId,
    runtimeLocator: runtimeLocator,
    componentId: 'shop.rewards-pass',
    rawSetName: 'Rewards Pass Card',
    rawVariantName: 'pass',
    variantId: '106:29868',
    variants: {'steps': '$completedSteps/$totalSteps'},
    declared: {'title': title},
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: ShopMetrics.blockWidth),
      child: DecoratedBox(
        decoration: shopSurface(context, radius: ShopMetrics.radiusXl),
        child: Padding(
          padding: EdgeInsetsDirectional.all(ShopMetrics.padXl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: ShopMetrics.passInfoHeight,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _PassSourceRow(
                      minHeight: ShopMetrics.passInfoTitleHeight,
                      child: Text(
                        title,
                        style: shopText(context, ShopText.productTitle),
                      ),
                    ),
                    Text(
                      body,
                      style: shopText(context, ShopText.body, muted: true),
                    ),
                  ],
                ),
              ),
              SizedBox(height: ShopMetrics.gapXl),
              ClipRRect(
                borderRadius: BorderRadiusDirectional.all(
                  Radius.circular(ShopMetrics.passTrackRadius),
                ),
                child: DecoratedBox(
                  decoration: shopSurface(
                    context,
                    radius: ShopMetrics.passTrackRadius,
                    high: true,
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: ShopMetrics.padXl,
                      vertical: ShopMetrics.padSheet,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(child: _PassSeason(seasonLabel)),
                            SizedBox(width: ShopMetrics.gapMd),
                            Flexible(
                              child: _PassDays(
                                label: daysLeft,
                                parts: daysText,
                                icon: clockIcon,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: ShopMetrics.padSheet),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _PassSourceRow(
                                minHeight: ShopMetrics.passValueHeight,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox.square(
                                      dimension: ShopMetrics.passPointsPlate,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: ShopPaints.badgePink.resolve(
                                            context,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: SizedBox.square(
                                            dimension:
                                                ShopMetrics.passPointsGlyph,
                                            child: pointsIcon,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: ShopMetrics.gapSm),
                                    Flexible(
                                      child: _PassAmount(
                                        label: pointsLabel,
                                        parts: pointsText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(width: ShopMetrics.gapXl),
                            Flexible(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  _PassSourceRow(
                                    minHeight:
                                        ShopMetrics.passNextCaptionHeight,
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Text(
                                      nextRewardLabel,
                                      style: ShopText.packCaption.copyWith(
                                        color: ShopRoles.onSurfaceMuted.resolve(
                                          context,
                                        ),
                                      ),
                                    ),
                                  ),
                                  _PassSourceRow(
                                    minHeight: ShopMetrics.passNextValueHeight,
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: _PassAmount(
                                      label: nextRewardAmount,
                                      parts: nextRewardText,
                                      next: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: ShopMetrics.padSheet),
                        _RewardsTrack(completed: completedSteps),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: ShopMetrics.gapXl),
              AppButton(
                elementId: 'shop.rewards.cta',
                label: ctaLabel,
                family: AppButtonFamily.fill,
                size: AppButtonSize.medium,
                tone: AppButtonTone.gradient,
                onPressed: onCta,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _PassSourceRow extends StatelessWidget {
  const _PassSourceRow({
    required this.minHeight,
    required this.child,
    this.alignment = AlignmentDirectional.centerStart,
  });
  final double minHeight;
  final Widget child;
  final AlignmentGeometry alignment;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: minHeight),
    child: Align(alignment: alignment, heightFactor: 1, child: child),
  );
}

class _PassSeason extends StatelessWidget {
  const _PassSeason(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ShopRoles.purplePlate.resolve(context),
      borderRadius: BorderRadiusDirectional.all(
        Radius.circular(ShopMetrics.passSeasonRadius),
      ),
    ),
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: ShopMetrics.passSeasonHeight),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: ShopMetrics.padSm),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            label,
            style: ShopText.passSeason.copyWith(
              color: ShopRoles.primaryPurple.resolve(context),
            ),
          ),
        ),
      ),
    ),
  );
}

class _PassDays extends StatelessWidget {
  const _PassDays({required this.label, this.parts, this.icon});
  final String label;
  final ShopRewardTextParts? parts;
  final AppIcon? icon;
  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            SizedBox.square(
              dimension: ShopMetrics.passDaysIconSize,
              child: icon,
            ),
            SizedBox(width: ShopMetrics.gapXs),
          ],
          Flexible(
            child: parts == null
                ? Text(
                    label,
                    style: shopText(context, ShopText.bodyStrong, muted: true),
                  )
                : Wrap(
                    spacing: ShopMetrics.coinUnitGap,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.end,
                    children: [
                      Text(
                        parts!.amount,
                        style: shopText(
                          context,
                          ShopText.numberMedium,
                          muted: true,
                        ),
                      ),
                      Text(
                        parts!.unit,
                        style: shopText(
                          context,
                          ShopText.bodyStrong,
                          muted: true,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    ),
  );
}

class _PassAmount extends StatelessWidget {
  const _PassAmount({required this.label, this.parts, this.next = false});
  final String label;
  final ShopRewardTextParts? parts;
  final bool next;
  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: ExcludeSemantics(
      child: parts == null
          ? Text(label, style: shopText(context, ShopText.body))
          : Wrap(
              spacing: next ? ShopMetrics.coinUnitGap : ShopMetrics.gapXs,
              alignment: next ? WrapAlignment.end : WrapAlignment.start,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  parts!.amount,
                  style: (next ? ShopText.numberMedium : ShopText.packNumber)
                      .copyWith(
                        color: (next ? ShopRoles.onSurface : ShopRoles.emphasis)
                            .resolve(context),
                      ),
                ),
                Text(
                  parts!.unit,
                  style: ShopText.bodyRegular.copyWith(
                    color: ShopRoles.variant.resolve(context),
                  ),
                ),
              ],
            ),
    ),
  );
}

/// Measured rewards line (`106:29900`). The fill grows, then the stripe scrolls.
class _RewardsTrack extends StatefulWidget {
  const _RewardsTrack({required this.completed});

  final int completed;

  @override
  State<_RewardsTrack> createState() => _RewardsTrackState();
}

class _RewardsTrackState extends State<_RewardsTrack>
    with TickerProviderStateMixin {
  final _bounds = GlobalKey();
  final _positions = <ScrollPosition>{};
  var _revealStarted = false;
  var _scheduled = false;
  late final AnimationController _fill;
  late final AnimationController _stripe;

  @override
  void initState() {
    super.initState();
    _fill = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: ShopMetrics.passFillMs.round()),
    );
    _stripe = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: ShopMetrics.passStripeMs.round()),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _revealStarted = true;
      _fill.value = 1;
      _stripe
        ..stop()
        ..value = 0;
      _detachScroll();
      return;
    }
    _bindScroll();
    _scheduleReveal();
  }

  void _bindScroll() {
    for (final position in _positions) {
      position.removeListener(_scheduleReveal);
    }
    _positions.clear();
    context.visitAncestorElements((element) {
      if (element is StatefulElement && element.state is ScrollableState) {
        _positions.add((element.state as ScrollableState).position);
      }
      return true;
    });
    for (final position in _positions) {
      position.addListener(_scheduleReveal);
    }
  }

  void _detachScroll() {
    for (final position in _positions) {
      position.removeListener(_scheduleReveal);
    }
    _positions.clear();
  }

  void _scheduleReveal() {
    if (_revealStarted || _scheduled || !mounted) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted || _revealStarted) return;
      if (!_trackInView()) return;
      _startFill();
    });
  }

  bool _trackInView() {
    final box = _bounds.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return false;
    final bounds = box.localToGlobal(Offset.zero) & box.size;
    final scrollable = Scrollable.maybeOf(context);
    final viewport = scrollable?.context.findRenderObject();
    if (viewport is RenderBox && viewport.hasSize && viewport.attached) {
      final view = viewport.localToGlobal(Offset.zero) & viewport.size;
      return bounds.overlaps(view);
    }
    return bounds.overlaps(Offset.zero & MediaQuery.sizeOf(context));
  }

  void _startFill() {
    if (_revealStarted) return;
    _revealStarted = true;
    _detachScroll();
    if (_fill.value == 0 && !_fill.isAnimating) {
      _fill.forward().whenComplete(_scrollStripe);
    } else if (_fill.isCompleted && !_stripe.isAnimating) {
      _scrollStripe();
    }
  }

  void _scrollStripe() {
    if (!mounted || MediaQuery.disableAnimationsOf(context)) return;
    _stripe.repeat();
  }

  @override
  void dispose() {
    _detachScroll();
    _fill.dispose();
    _stripe.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: _bounds,
      height: ShopMetrics.passTrackHeight,
      width: double.infinity,
      child: OverflowBox(
        minHeight: ShopMetrics.passDot + ShopMetrics.passDotShadowBlur * 2,
        maxHeight: ShopMetrics.passDot + ShopMetrics.passDotShadowBlur * 2,
        child: CustomPaint(
          painter: _RewardsTrackPainter(
            completed: widget.completed.clamp(0, _RewardsTrackPainter.dots),
            fill: _fill,
            stripe: _stripe,
            stripeEnabled: !MediaQuery.disableAnimationsOf(context),
            direction: Directionality.of(context),
            track: ShopPaints.passTrack.resolve(context),
            done: ShopRoles.paper.resolve(context),
            idle: ShopPaints.passDotIdle.resolve(context),
            purple: ShopPaints.plusHeroMiddle.resolve(context),
            cyan: ShopPaints.plusHeroStart.resolve(context),
            green: ShopPaints.passFillEnd.resolve(context),
            stripeColor: ShopRoles.paper
                .resolve(context)
                .withValues(alpha: ShopMetrics.passStripeAlpha),
          ),
        ),
      ),
    );
  }
}

/// Fill progress of the rewards line under [root]. Tests only.
@visibleForTesting
({double value, bool animating})? debugShopRewardsTrackFill(Element root) {
  ({double value, bool animating})? fill;
  void visit(Element element) {
    if (element is StatefulElement && element.state is _RewardsTrackState) {
      final state = element.state as _RewardsTrackState;
      fill = (value: state._fill.value, animating: state._fill.isAnimating);
    }
    element.visitChildElements(visit);
  }

  visit(root);
  return fill;
}

class _RewardsTrackPainter extends CustomPainter {
  _RewardsTrackPainter({
    required this.completed,
    required this.fill,
    required this.stripe,
    required this.stripeEnabled,
    required this.direction,
    required this.track,
    required this.done,
    required this.idle,
    required this.purple,
    required this.cyan,
    required this.green,
    required this.stripeColor,
  }) : super(repaint: Listenable.merge([fill, stripe]));

  final int completed;
  final Animation<double> fill;
  final Animation<double> stripe;
  final bool stripeEnabled;
  final TextDirection direction;
  final Color track;
  final Color done;
  final Color idle;
  final Color purple;
  final Color cyan;
  final Color green;
  final Color stripeColor;

  static const dots = 7;

  static const _gaps = <double>[
    ShopMetrics.passGapFirst,
    ShopMetrics.passGapSecond,
    ShopMetrics.passGapThird,
    ShopMetrics.passGapFourth,
    ShopMetrics.passGapFifth,
    ShopMetrics.passGapLast,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / ShopMetrics.passBarWidth;
    final barHeight = ShopMetrics.track * scale;
    final bar = Rect.fromLTWH(
      0,
      (size.height - barHeight) / 2,
      size.width,
      barHeight,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        bar,
        Radius.circular(ShopMetrics.passBarRadius * scale),
      ),
      Paint()..color = track,
    );
    final fillEnd = _centerOf(completed - 1) * scale;
    final grown = fillEnd * fill.value;
    if (grown > 0) {
      final rtl = direction == TextDirection.rtl;
      final reveal = rtl
          ? Rect.fromLTWH(size.width - grown, bar.top, grown, bar.height)
          : Rect.fromLTWH(0, bar.top, grown, bar.height);
      final from = rtl ? Offset(size.width, bar.center.dy) : bar.centerLeft;
      final to = rtl
          ? Offset(size.width - fillEnd, bar.center.dy)
          : Offset(fillEnd, bar.center.dy);
      canvas.save();
      canvas.clipRRect(
        RRect.fromRectAndRadius(
          bar,
          Radius.circular(ShopMetrics.passBarRadius * scale),
        ),
      );
      canvas.clipRect(reveal);
      canvas.drawRect(
        bar,
        Paint()
          ..shader = ui.Gradient.linear(
            from,
            to,
            [purple, cyan, green, track],
            [0, ShopMetrics.passStopCyan, ShopMetrics.passStopGreen, 1],
          ),
      );
      if (stripeEnabled && fill.status == AnimationStatus.completed) {
        _stripes(canvas, reveal, stripe.value, rtl);
      }
      canvas.restore();
    }
    final dotRadius = ShopMetrics.passDot / 2 * scale;
    for (var index = 0; index < dots; index++) {
      final center = _centerOf(index) * scale;
      final dx = direction == TextDirection.rtl ? size.width - center : center;
      final point = Offset(dx, size.height / 2);
      if (index < completed) {
        canvas.drawCircle(
          point,
          dotRadius,
          BoxShadow(
            color: done.withValues(alpha: ShopMetrics.passDotShadowAlpha),
            blurRadius: ShopMetrics.passDotShadowBlur * scale,
          ).toPaint(),
        );
      }
      canvas.drawCircle(
        point,
        dotRadius,
        Paint()..color = index < completed ? done : idle,
      );
      final stroke = ShopMetrics.strokeSelected * scale;
      canvas.drawCircle(
        point,
        dotRadius - stroke / 2,
        Paint()
          ..color = index < completed ? cyan : track
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
    }
  }

  void _stripes(Canvas canvas, Rect clip, double phase, bool rtl) {
    canvas.save();
    canvas.clipRect(clip);
    final period = ShopMetrics.passStripePeriod;
    final band = period / 4;
    canvas.translate(clip.center.dx, clip.center.dy);
    canvas.translate(phase * period * (rtl ? -1 : 1), 0);
    canvas.rotate(-math.pi / 4);
    final extent = clip.longestSide * 2;
    final paint = Paint()..color = stripeColor;
    for (var y = -extent; y < extent; y += period) {
      canvas.drawRect(Rect.fromLTWH(-extent, y, extent * 2, band), paint);
      canvas.drawRect(
        Rect.fromLTWH(-extent, y + period / 2, extent * 2, band),
        paint,
      );
    }
    canvas.restore();
  }

  /// Center of milestone [index] on the 322-wide frame.
  double _centerOf(int index) {
    if (index < 0) return 0;
    var x = 0.0;
    for (var i = 0; i < index; i++) {
      x += ShopMetrics.passDot + _gaps[i];
    }
    return x + ShopMetrics.passDot / 2;
  }

  @override
  bool shouldRepaint(covariant _RewardsTrackPainter oldDelegate) {
    // Stripe enablement is an accessibility setting, independent of color.
    return oldDelegate.stripeEnabled != stripeEnabled ||
        oldDelegate.completed != completed ||
        oldDelegate.direction != direction ||
        oldDelegate.track != track ||
        oldDelegate.done != done ||
        oldDelegate.idle != idle ||
        oldDelegate.purple != purple ||
        oldDelegate.cyan != cyan ||
        oldDelegate.green != green ||
        oldDelegate.stripeColor != stripeColor;
  }
}
