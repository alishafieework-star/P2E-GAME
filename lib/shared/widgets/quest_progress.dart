import 'dart:math' as math;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/widgets/reward_badge.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:mygame_p2e/shared/tokens/quest_track_tokens.dart';
import 'package:mygame_p2e/shared/tokens/generated/shop_components_tokens.g.dart';

/// One quest step reward, display-ready (`+250` once earned, `1,000` before).
@immutable
class QuestStepReward {
  const QuestStepReward({required this.amount, required this.unit});
  final String amount, unit;
}

enum QuestProgressPresentation { home, mission }

/// L2 quest track (D-427): Master Quest Node `19882:108` and Quest Segment
/// `19882:118`, as in Mission Item Type=Quest `19882:149`; shown on the
/// Home and Mission quest cards. Stepped progress from the quest card
/// `18457:13272`.
/// Markers: start (crown), one per step (verified when done, waiting badge
/// otherwise) and the final step (trophy). Each theme keeps its own marker
/// colors (E-105). Rewards sit above step markers; the last one aligns to the
/// end so it stays inside the track.
class QuestProgress extends StatefulWidget {
  const QuestProgress({
    super.key,
    required this.elementId,
    required this.rewards,
    required this.completed,
    required this.started,
    required this.semanticLabel,
    this.presentation = QuestProgressPresentation.home,
  }) : assert(rewards.length > 0),
       assert(completed >= 0 && completed <= rewards.length),
       assert(completed == 0 || started);

  final String elementId;
  final List<QuestStepReward> rewards;
  final int completed;
  final bool started;
  final String semanticLabel;
  final QuestProgressPresentation presentation;

  @override
  State<QuestProgress> createState() => _QuestProgressState();
}

class _QuestProgressState extends State<QuestProgress>
    with TickerProviderStateMixin {
  late final AnimationController _sequence = AnimationController(vsync: this);
  late final AnimationController _stripe = AnimationController(
    vsync: this,
    duration: ShopMotion.duration(ShopMetrics.missionStripeMs),
  );
  Timer? _delay;
  Timer? _stripeDelay;
  var _armed = false;
  var _from = 0;
  List<QuestStepReward> get rewards => widget.rewards;
  int get completed => widget.completed;
  bool get started => widget.started;
  String get elementId => widget.elementId;
  String get semanticLabel => widget.semanticLabel;

  double get _totalMs =>
      math.max(0, completed - _from - 1) * ShopMetrics.missionStepDelayMs +
      ShopMetrics.missionMarkerDelayMs +
      ShopMetrics.missionRingMs;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_armed) {
      _armed = true;
      _play();
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _delay?.cancel();
      _stripeDelay?.cancel();
      _sequence.value = 1;
      _stripe.stop();
    }
  }

  @override
  void didUpdateWidget(QuestProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.completed != completed ||
        oldWidget.started != started ||
        oldWidget.presentation != widget.presentation) {
      _from = completed > oldWidget.completed ? oldWidget.completed : 0;
      _play();
    }
  }

  void _play() {
    _delay?.cancel();
    _stripeDelay?.cancel();
    _sequence.stop();
    _stripe.stop();
    _sequence.duration = ShopMotion.duration(_totalMs);
    if (completed == 0 || MediaQuery.disableAnimationsOf(context)) {
      _sequence.value = 1;
      return;
    }
    _sequence.value = 0;
    _delay = Timer(ShopMotion.duration(ShopMetrics.missionStartDelayMs), () {
      if (mounted) _sequence.forward();
    });
    if (widget.presentation == QuestProgressPresentation.home) {
      _stripeDelay = Timer(
        ShopMotion.duration(
          ShopMetrics.missionStartDelayMs +
              ShopMetrics.missionFirstDelayMs +
              ShopMetrics.missionFillMs,
        ),
        () {
          if (mounted) _stripe.repeat();
        },
      );
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _stripeDelay?.cancel();
    _sequence.dispose();
    _stripe.dispose();
    super.dispose();
  }

  double _fill(int i) {
    if (i < _from || MediaQuery.disableAnimationsOf(context)) return 1;
    final elapsed =
        _sequence.value * _totalMs -
        ShopMetrics.missionFirstDelayMs -
        (i - _from) * ShopMetrics.missionStepDelayMs;
    return ShopMotion.fill.transform(
      (elapsed / ShopMetrics.missionFillMs).clamp(0.0, 1.0),
    );
  }

  double _markerTime(int i) =>
      i < _from || MediaQuery.disableAnimationsOf(context)
      ? ShopMetrics.missionRingMs
      : _sequence.value * _totalMs -
            ShopMetrics.missionMarkerDelayMs -
            (i - _from) * ShopMetrics.missionStepDelayMs;

  @override
  Widget build(BuildContext context) {
    final steps = rewards.length;
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const marker = HomeTokens.progressMarker;
          final free = math.max(
            0.0,
            constraints.maxWidth - (steps + 1) * marker,
          );
          // Source segments are fixed except the last, which fills. Narrow
          // hosts or many steps share the width instead of overflowing.
          final fixed =
              free - (steps - 1) * HomeTokens.progressSegment >=
              HomeTokens.progressSegment;
          final segments = [
            for (var i = 0; i < steps; i++)
              widget.presentation == QuestProgressPresentation.mission || !fixed
                  ? free / steps
                  : i < steps - 1
                  ? HomeTokens.progressSegment
                  : free - (steps - 1) * HomeTokens.progressSegment,
          ];
          // Distance from the start edge to the end of each step marker.
          final markerEnds = [
            for (var i = 0, end = marker; i < steps; i++)
              end += segments[i] + marker,
          ];
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Each reward is centered on its marker; the last one ends with
              // its marker. The tallest reward sets the row height.
              if (MediaQuery.textScalerOf(context).scale(1) > 1)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < steps; i++)
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.bottomEnd,
                          child: RewardBadge(
                            elementId: '$elementId.reward:$i',
                            appearance: RewardBadgeAppearance.step,
                            emphasis: i < completed
                                ? RewardBadgeEmphasis.active
                                : RewardBadgeEmphasis.upcoming,
                            amount: rewards[i].amount,
                            unit: rewards[i].unit,
                          ),
                        ),
                      ),
                  ],
                )
              else
                Stack(
                  alignment: AlignmentDirectional.bottomStart,
                  children: [
                    const SizedBox(width: double.infinity),
                    for (var i = 0; i < steps; i++)
                      SizedBox(
                        width: constraints.maxWidth,
                        child: Align(
                          heightFactor: 1,
                          alignment: i == steps - 1
                              ? AlignmentDirectional.bottomEnd
                              : AlignmentDirectional.bottomCenter,
                          child: Transform.translate(
                            // PHYSICAL: convert a logical center shift to physical x.
                            offset: Offset(
                              i == steps - 1
                                  ? 0
                                  : (markerEnds[i] -
                                            marker / 2 -
                                            constraints.maxWidth / 2) *
                                        (Directionality.of(context) ==
                                                TextDirection.rtl
                                            ? -1
                                            : 1),
                              0,
                            ),
                            child: RewardBadge(
                              elementId: '$elementId.reward:$i',
                              appearance: RewardBadgeAppearance.step,
                              emphasis: i < completed
                                  ? RewardBadgeEmphasis.active
                                  : RewardBadgeEmphasis.upcoming,
                              amount: rewards[i].amount,
                              unit: rewards[i].unit,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: HomeTokens.progressRewardGap),
              Row(
                children: [
                  _Marker(
                    icon: AppIconId.crown,
                    done: started,
                    idleIcon: HomePaints.progressStartIdleIcon,
                  ),
                  for (var i = 0; i < steps; i++) ...[
                    SizedBox(
                      width: segments[i],
                      height: HomeTokens.progressTrackHeight,
                      child: i < completed
                          ? AnimatedBuilder(
                              animation: _sequence,
                              builder: (context, _) => RepaintBoundary(
                                child: CustomPaint(
                                  painter: _SegmentPaint(
                                    _stripe,
                                    fill: _fill(i),
                                    index: i - _from,
                                    ink: HomePaints.progressSegmentDone.resolve(
                                      context,
                                    ),
                                    pending: QuestTrackTokens.segmentPending
                                        .resolve(context),
                                    stripe: ShopRoles.paper.resolve(context),
                                    striped:
                                        widget.presentation ==
                                        QuestProgressPresentation.home,
                                    reduced: MediaQuery.disableAnimationsOf(
                                      context,
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : ColoredBox(
                              color: QuestTrackTokens.segmentPending.resolve(
                                context,
                              ),
                            ),
                    ),
                    AnimatedBuilder(
                      animation: _sequence,
                      builder: (context, _) => _Marker(
                        icon: i == steps - 1
                            ? AppIconId.trophy
                            : i < completed
                            ? AppIconId.verified
                            : AppIconId.workspacePremium_2,
                        done: i < completed,
                        idleIcon: HomePaints.progressWaitingIcon,
                        elapsed: _markerTime(i),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Marker extends StatelessWidget {
  const _Marker({
    required this.icon,
    required this.done,
    required this.idleIcon,
    this.elapsed,
  });
  final AppIconId icon;
  final bool done;
  final ThemedPaint idleIcon;
  final double? elapsed;

  @override
  Widget build(BuildContext context) {
    final p = ((elapsed ?? ShopMetrics.missionPopMs) / ShopMetrics.missionPopMs)
        .clamp(0.0, 1.0);
    final curved = ShopMotion.spring.transform(p);
    final ring =
        ((elapsed ?? ShopMetrics.missionRingMs) / ShopMetrics.missionRingMs)
            .clamp(0.0, 1.0);
    return CustomPaint(
      painter: done && elapsed != null
          ? _RingPaint(ring, HomePaints.progressSegmentDone.resolve(context))
          : null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color:
              (done
                      ? HomePaints.progressMarkerDone
                      : HomePaints.progressMarkerIdle)
                  .resolve(context),
          borderRadius: const BorderRadiusDirectional.all(
            Radius.circular(HomeTokens.progressMarkerRadius),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(QuestTrackTokens.nodeInset),
          child: Opacity(
            opacity: done ? p : 1,
            child: Transform.scale(
              scale: done
                  ? ShopMetrics.missionPopFrom +
                        (1 - ShopMetrics.missionPopFrom) * curved
                  : 1,
              child: AssetAppIcon(
                icon,
                style: AppIconStyle.fill,
                size: QuestTrackTokens.nodeIcon,
                color: (done ? HomePaints.progressDoneIcon : idleIcon).resolve(
                  context,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentPaint extends CustomPainter {
  _SegmentPaint(
    this.clock, {
    required this.fill,
    required this.index,
    required this.ink,
    required this.pending,
    required this.stripe,
    required this.striped,
    required this.reduced,
  }) : super(repaint: clock);
  final Animation<double> clock;
  final double fill;
  final int index;
  final Color ink, pending, stripe;
  final bool reduced;
  final bool striped;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = pending);
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width * fill, size.height));
    canvas.drawRect(Offset.zero & size, Paint()..color = ink);
    if (!striped) {
      // D-227: no repeating or static diagonal artwork on Mission's source rail.
      canvas.restore();
      return;
    }
    final period = ShopMetrics.missionStripePeriod;
    final shift = reduced
        ? 0.0
        : ((clock.value -
                      index *
                          ShopMetrics.missionStepDelayMs /
                          ShopMetrics.missionStripeMs) %
                  1) *
              period;
    final paint = Paint()
      ..color = stripe.withValues(alpha: ShopMetrics.missionStripeAlpha);
    for (var x = -period * 2 + shift; x < size.width + period; x += period) {
      final path = Path()
        ..moveTo(x, 0)
        ..lineTo(x + period / 2, 0)
        ..lineTo(x + period / 2 - size.height, size.height)
        ..lineTo(x - size.height, size.height)
        ..close();
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SegmentPaint oldDelegate) =>
      oldDelegate.fill != fill ||
      oldDelegate.striped != striped ||
      oldDelegate.ink != ink ||
      oldDelegate.pending != pending ||
      oldDelegate.reduced != reduced ||
      oldDelegate.clock != clock;
}

class _RingPaint extends CustomPainter {
  const _RingPaint(this.t, this.ink);
  final double t;
  final Color ink;
  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).inflate(t * ShopMetrics.missionRingRadius),
        Radius.circular(HomeTokens.progressMarkerRadius),
      ),
      Paint()
        ..color = ink.withValues(alpha: ShopMetrics.missionRingAlpha * (1 - t)),
    );
  }

  @override
  bool shouldRepaint(_RingPaint oldDelegate) =>
      oldDelegate.t != t || oldDelegate.ink != ink;
}
