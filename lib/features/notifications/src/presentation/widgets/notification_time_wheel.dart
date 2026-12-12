import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

import '../notification_tokens.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;
typedef _K = NotificationTokens;

/// Provisional hour/minute wheel (R-147: Master has no time picker). A flat
/// snapping PageView, like the date wheel, so no platform picker is imposed.
class NotificationTimeWheel extends StatefulWidget {
  const NotificationTimeWheel({
    super.key,
    required this.minutes,
    required this.onChanged,
    required this.formatNumber,
    required this.hourLabel,
    required this.minuteLabel,
  });

  /// Minutes after midnight, 0..1439.
  final int minutes;
  final ValueChanged<int> onChanged;

  /// Two-digit, locale-digit text for a number.
  final String Function(int value) formatNumber;
  final String hourLabel, minuteLabel;

  @override
  State<NotificationTimeWheel> createState() => _NotificationTimeWheelState();
}

class _NotificationTimeWheelState extends State<NotificationTimeWheel> {
  late int _hour = widget.minutes ~/ 60;
  late int _minute = (widget.minutes % 60) ~/ _K.minuteStep;

  void _emit() => widget.onChanged(_hour * 60 + _minute * _K.minuteStep);

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final scale =
        MediaQuery.textScalerOf(context).scale(_M.kycWheelSelectedFontSize) /
        _M.kycWheelSelectedFontSize;
    final row = _K.wheelRowHeight * (scale < 1 ? 1 : scale);
    return Container(
      padding: const EdgeInsetsDirectional.all(_M.kycWheelPadding),
      decoration: BoxDecoration(
        color: roles.surfaceContainerBase,
        borderRadius: BorderRadiusDirectional.circular(_M.kycWheelRadius),
      ),
      child: SizedBox(
        height: row * _K.wheelVisibleRows,
        child: Stack(
          children: [
            Center(
              child: Container(
                height: row,
                decoration: BoxDecoration(
                  color: roles.surfaceContainerHigh,
                  borderRadius: BorderRadiusDirectional.circular(
                    _M.kycWheelSelectionRadius,
                  ),
                ),
              ),
            ),
            // PHYSICAL: clock time reads hours then minutes in both languages.
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  Expanded(
                    child: _Column(
                      label: widget.hourLabel,
                      count: 24,
                      value: _hour,
                      format: widget.formatNumber,
                      onChanged: (value) {
                        _hour = value;
                        _emit();
                      },
                    ),
                  ),
                  Expanded(
                    child: _Column(
                      label: widget.minuteLabel,
                      count: 60 ~/ _K.minuteStep,
                      value: _minute,
                      format: (index) =>
                          widget.formatNumber(index * _K.minuteStep),
                      onChanged: (value) {
                        _minute = value;
                        _emit();
                      },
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
}

class _Column extends StatefulWidget {
  const _Column({
    required this.label,
    required this.count,
    required this.value,
    required this.format,
    required this.onChanged,
  });
  final String label;
  final int count, value;
  final String Function(int) format;
  final ValueChanged<int> onChanged;

  @override
  State<_Column> createState() => _ColumnState();
}

class _ColumnState extends State<_Column> {
  late final PageController _pages = PageController(
    initialPage: widget.value,
    viewportFraction: 1 / _K.wheelVisibleRows,
  );
  late int _current = widget.value;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _move(int offset) {
    final next = (_current + offset).clamp(0, widget.count - 1);
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(next);
    } else {
      _pages.animateToPage(
        next,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      label: widget.label,
      value: widget.format(_current),
      onIncrease: _current + 1 < widget.count ? () => _move(1) : null,
      onDecrease: _current > 0 ? () => _move(-1) : null,
      child: PageView.builder(
        controller: _pages,
        scrollDirection: Axis.vertical,
        itemCount: widget.count,
        onPageChanged: (index) {
          setState(() => _current = index);
          widget.onChanged(index);
        },
        itemBuilder: (context, index) {
          final distance = (index - _current).abs();
          final style = distance == 0
              ? _T.kycWheelSelected(persian: rtl)
              : distance == 1
              ? _T.kycWheelNeighbor(persian: rtl)
              : _T.kycWheelOuter(persian: rtl);
          return Center(
            child: Opacity(
              opacity: distance > 1 ? _M.kycWheelOuterOpacity : 1,
              child: Text(widget.format(index), style: style),
            ),
          );
        },
      ),
    );
  }
}
