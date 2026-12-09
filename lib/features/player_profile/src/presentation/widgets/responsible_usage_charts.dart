import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';
import 'package:mygame_p2e/shared/widgets/settings_source_artwork.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;

typedef ResponsibleChartDay = ({
  DateTime date,
  Duration? foreground,
  String label,
  String spokenLabel,
  String spokenValue,
});

typedef ResponsibleChartData = ({
  List<ResponsibleChartDay> days,
  DateTime todayDate,
  Duration? limit,
  Duration? average,
  String averageTitle,
  String averageValue,
  ({String label, bool decreased})? trend,
  String averageGuide,
  String? limitGuide,
  String weekTitle,
  String todayTitle,
  String todayValue,
  String? todayNote,
});

/// The weekly bars and Today share the same eased progress and retarget as a
/// group. Limits and timing are display inputs and cannot change native usage.
class ResponsibleUsageCharts extends StatefulWidget {
  const ResponsibleUsageCharts({
    super.key,
    required this.data,
    this.notice,
    this.action,
  });

  final ResponsibleChartData data;
  final String? notice;
  final Widget? action;

  @override
  State<ResponsibleUsageCharts> createState() => _ResponsibleUsageChartsState();
}

class _ResponsibleUsageChartsState extends State<ResponsibleUsageCharts>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: AccountMenuTokens.pagePush,
  );
  List<double> _target = const [];
  List<double> _start = const [];
  List<DateTime> _dates = const [];
  DateTime? _paintedToday;
  Animation<double>? _routeEntrance;
  bool _pending = false;
  bool _reduced = false;

  Duration? get _today => widget.data.days
      .where((day) => day.date == widget.data.todayDate)
      .firstOrNull
      ?.foreground;
  Duration? get _limit => widget.data.limit;

  double _maximum() => widget.data.days
      .map((day) => _value(day.foreground))
      .fold(_value(_limit), math.max);

  double _value(Duration? value) => value?.inMilliseconds.toDouble() ?? 0;

  double _portion(Duration? numerator, double denominator) =>
      denominator > 0 ? (_value(numerator) / denominator).clamp(0.0, 1.0) : 0;

  double _visible(int index) {
    final progress = AccountMenuTokens.enterCurve.transform(_clock.value);
    return _start[index] + (_target[index] - _start[index]) * progress;
  }

  void _retarget() {
    if (widget.data.days.isEmpty) return;
    final max = _maximum();
    final dates = widget.data.days.map((day) => day.date).toList();
    final today = widget.data.todayDate;
    final fractions = [
      for (final day in widget.data.days) _portion(day.foreground, max),
      _portion(_today, _value(_limit)),
    ];
    if (!listEquals(_target, fractions) ||
        !listEquals(_dates, dates) ||
        _paintedToday != today) {
      final previous = {
        for (var index = 0; index < _dates.length; index++)
          _dates[index]: _visible(index),
      };
      _start = [
        for (final date in dates) previous[date] ?? 0.0,
        _paintedToday == today ? _visible(_target.length - 1) : 0.0,
      ];
      _dates = dates;
      _target = fractions;
      _paintedToday = today;
      _pending = !listEquals(_start, _target);
    }
    _playWhenVisible();
  }

  void _playWhenVisible() {
    if (_reduced) {
      _pending = false;
      _clock.value = 1;
    } else if (_pending && (_routeEntrance?.isCompleted ?? true)) {
      _pending = false;
      _clock.forward(from: 0);
    }
  }

  void _onRouteStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _playWhenVisible();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final entrance = ModalRoute.of(context)?.animation;
    if (entrance != _routeEntrance) {
      _routeEntrance?.removeStatusListener(_onRouteStatus);
      _routeEntrance = entrance;
      entrance?.addStatusListener(_onRouteStatus);
    }
    _reduced =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    _retarget();
  }

  @override
  void didUpdateWidget(ResponsibleUsageCharts oldWidget) {
    super.didUpdateWidget(oldWidget);
    _retarget();
  }

  @override
  void dispose() {
    _routeEntrance?.removeStatusListener(_onRouteStatus);
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final caption = _T.responsibleCaption(persian: persian);
    final primary = SettingsAccountInstanceColors.primary;
    final emphasis = roles.onSurfaceEmphasis;
    final tint = SettingsAccountInstanceColors.primaryContainer;
    final today = _today;
    final limit = _limit;
    final max = _maximum();
    final average = data.average;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _M.bioGap,
      children: [
        _UsageCard(
          elementId: 'account.responsible-play.week',
          node: '23168:228728',
          sourceName: 'Play Time Chart',
          spacing: AccountMenuTokens.detailPanelPadding,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _M.responsibleDayGap,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: _M.responsibleMetaGap,
                    children: [
                      Text(
                        data.averageTitle,
                        style: caption.copyWith(color: roles.onSurfaceMuted),
                      ),
                      Text(
                        data.averageValue,
                        style: _T
                            .responsibleAverage(persian: persian)
                            .copyWith(color: emphasis),
                      ),
                      if (data.trend case final trend?)
                        Row(
                          spacing: _M.responsibleTrendGap,
                          children: [
                            if (trend.decreased)
                              const AccountSourceArtwork(
                                SettingsAccountArtwork.responsibleTrendDown,
                              ),
                            Flexible(
                              child: Text(
                                trend.label,
                                style: _T
                                    .responsibleTrend(persian: persian)
                                    .copyWith(
                                      color: trend.decreased
                                          ? SettingsProfileInstanceColors
                                                .responsibleTrendSuccess
                                          : roles.onSurfaceBase,
                                    ),
                              ),
                            ),
                          ],
                        )
                      else if (widget.notice case final notice?)
                        Text(
                          notice,
                          style: caption.copyWith(color: roles.onSurfaceBase),
                        ),
                    ],
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: tint,
                    borderRadius: BorderRadiusDirectional.circular(
                      _M.responsibleChipRadius,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: _M.invitePageInline,
                      vertical: _M.responsibleDayGap,
                    ),
                    child: Text(
                      data.weekTitle,
                      style: _T
                          .responsibleChip(persian: persian)
                          .copyWith(color: primary),
                    ),
                  ),
                ),
              ],
            ),
            if (widget.data.days.isNotEmpty)
              Column(
                spacing: _M.responsibleDayGap,
                children: [
                  SizedBox(
                    height: _M.responsiblePlotHeight,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AnimatedBuilder(
                          animation: _clock,
                          builder: (context, _) => Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              for (final (index, day)
                                  in widget.data.days.indexed)
                                Flexible(
                                  child: Semantics(
                                    label: day.spokenLabel,
                                    value: day.spokenValue,
                                    child: Align(
                                      alignment:
                                          AlignmentDirectional.bottomCenter,
                                      widthFactor: 1,
                                      child: SizedBox(
                                        key: ValueKey(
                                          'responsible.week.bar.$index',
                                        ),
                                        width: _M.responsibleBarWidth,
                                        height:
                                            _visible(index) *
                                            (_M.responsiblePlotHeight -
                                                _M.responsibleGuideInset),
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            color: day.date == data.todayDate
                                                ? primary
                                                : tint,
                                            borderRadius:
                                                BorderRadiusDirectional.circular(
                                                  _M.responsibleBarRadius,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (average != null)
                          _Guide(
                            ratio: _portion(average, max),
                            label: data.averageGuide,
                            ink: roles.onSurfaceMuted,
                          ),
                        if (data.limitGuide case final guide?)
                          _Guide(
                            ratio: _portion(limit, max),
                            label: guide,
                            ink: primary,
                          ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final day in widget.data.days)
                        Flexible(
                          child: SizedBox(
                            width: _M.responsibleBarWidth,
                            child: ExcludeSemantics(
                              child: Text(
                                day.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: (day.date == data.todayDate
                                    ? _T
                                          .responsibleSelectedDay(
                                            persian: persian,
                                          )
                                          .copyWith(color: emphasis)
                                    : caption.copyWith(
                                        color: roles.onSurfaceMuted,
                                      )),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ?widget.action,
          ],
        ),
        _UsageCard(
          elementId: 'account.responsible-play.today',
          node: '23168:228758',
          sourceName: 'Today',
          spacing: _M.responsibleTodayGap,
          children: [
            Row(
              spacing: _M.responsibleDayGap,
              children: [
                Expanded(
                  child: Text(
                    data.todayTitle,
                    style: _T
                        .responsibleTodayTitle(persian: persian)
                        .copyWith(color: emphasis),
                  ),
                ),
                Expanded(
                  child: Text(
                    data.todayValue,
                    textAlign: TextAlign.end,
                    style: _T
                        .responsibleTodayValue(persian: persian)
                        .copyWith(color: primary),
                  ),
                ),
              ],
            ),
            ClipRRect(
              borderRadius: BorderRadiusDirectional.circular(
                _M.responsibleTrackRadius,
              ),
              child: ColoredBox(
                color: roles.surfaceContainerHighest,
                child: SizedBox(
                  height: _M.responsibleTrackHeight,
                  width: double.infinity,
                  child: AnimatedBuilder(
                    animation: _clock,
                    builder: (context, _) => FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: today == null
                          ? 0
                          : _visible(_target.length - 1),
                      child: DecoratedBox(
                        key: const ValueKey('responsible.today.fill'),
                        decoration: BoxDecoration(
                          color: primary,
                          borderRadius: BorderRadiusDirectional.circular(
                            _M.responsibleTrackRadius,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (data.todayNote case final note?)
              Text(note, style: caption.copyWith(color: roles.onSurfaceMuted)),
          ],
        ),
      ],
    );
  }
}

class _UsageCard extends StatelessWidget {
  const _UsageCard({
    required this.elementId,
    required this.node,
    required this.sourceName,
    required this.spacing,
    required this.children,
  });

  final String elementId, node, sourceName;
  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    return accountInstanceIdentity(
      context,
      elementId: elementId,
      componentId: 'account.responsible-play-chart',
      sourceNode: node,
      rawName: sourceName,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: roles.surfaceContainerBase,
          borderRadius: BorderRadiusDirectional.circular(
            AccountMenuTokens.detailPanelRadius,
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AccountMenuTokens.detailPanelPadding,
            vertical: AccountMenuTokens.detailPanelPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: spacing,
            children: children,
          ),
        ),
      ),
    );
  }
}

class _Guide extends StatelessWidget {
  const _Guide({required this.ratio, required this.ink, required this.label});

  final double ratio;
  final Color ink;
  final String label;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional(0, 1 - 2 * ratio),
    child: Row(
      spacing: _M.responsibleDayGap,
      children: [
        Expanded(child: CustomPaint(painter: _DashedGuide(ink))),
        Text(
          label,
          style: _T
              .responsibleGuide(
                persian: Directionality.of(context) == TextDirection.rtl,
              )
              .copyWith(color: ink),
        ),
      ],
    ),
  );
}

class _DashedGuide extends CustomPainter {
  const _DashedGuide(this.ink);

  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ink
      ..strokeWidth = AccountMenuTokens.divider;
    for (double x = 0; x < size.width; x += _M.bioGap) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(math.min(x + _M.responsibleTrackRadius, size.width), 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedGuide oldDelegate) => oldDelegate.ink != ink;
}
