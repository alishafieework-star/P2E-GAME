import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/widgets/list_row.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

import '../notification_tokens.dart';
import 'notification_sheet_parts.dart';
import 'notification_time_wheel.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;
typedef _K = NotificationTokens;

typedef QuietHoursEdit = ({
  int from,
  int to,
  Set<int> days,
  bool urgent,
  bool enabled,
});

/// Quiet hours sheet (Figma `20689:198731`): From/To tiles, seven weekday
/// chips and "Let urgent alerts through". Save turns quiet hours on; the
/// provisional "Turn off" action turns them off (R-147).
class NotificationQuietHoursSheet extends StatefulWidget {
  const NotificationQuietHoursSheet({
    super.key,
    required this.title,
    required this.description,
    required this.fromLabel,
    required this.toLabel,
    required this.hourLabel,
    required this.minuteLabel,
    required this.dayLetters,
    required this.dayNames,
    required this.urgentLabel,
    required this.urgentHint,
    required this.save,
    required this.cancel,
    required this.turnOff,
    required this.formatTime,
    required this.formatNumber,
    required this.initialFrom,
    required this.initialTo,
    required this.initialDays,
    required this.initialUrgent,
    required this.initiallyEnabled,
  });

  final String title, description, fromLabel, toLabel, hourLabel, minuteLabel;
  final String urgentLabel, urgentHint, save, cancel, turnOff;

  /// Seven entries, Sunday first (index 0 = Sunday, as `QuietHours.days`).
  final List<String> dayLetters, dayNames;
  final String Function(int minutes) formatTime;
  final String Function(int value) formatNumber;
  final int initialFrom, initialTo;
  final Set<int> initialDays;
  final bool initialUrgent, initiallyEnabled;

  @override
  State<NotificationQuietHoursSheet> createState() =>
      _NotificationQuietHoursSheetState();
}

enum _Editing { none, from, to }

class _NotificationQuietHoursSheetState
    extends State<NotificationQuietHoursSheet> {
  late int _from = widget.initialFrom;
  late int _to = widget.initialTo;
  late Set<int> _days = {...widget.initialDays};
  late bool _urgent = widget.initialUrgent;
  _Editing _editing = _Editing.none;

  void _finish(bool enabled) => Navigator.of(context).pop<QuietHoursEdit>((
    from: _from,
    to: _to,
    days: _days,
    urgent: _urgent,
    enabled: enabled,
  ));

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    Widget tile(String label, int minutes, _Editing which) {
      final active = _editing == which;
      return Expanded(
        child: Semantics(
          button: true,
          selected: active,
          label: label,
          value: widget.formatTime(minutes),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () =>
                setState(() => _editing = active ? _Editing.none : which),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: roles.surfaceContainerBase,
                borderRadius: BorderRadiusDirectional.circular(
                  _K.timeTileRadius,
                ),
                border: Border.all(
                  color: active
                      ? roles.palettePrimary
                      : roles.color('Outline/Variant'),
                ),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.all(_K.timeTilePadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: _T
                          .inviteNote(persian: persian)
                          .copyWith(color: roles.onSurfaceMuted),
                    ),
                    Text(
                      widget.formatTime(minutes),
                      style: _T
                          .inviteSheetTitle(persian: persian)
                          .copyWith(color: roles.onSurfaceEmphasis),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _M.bioGap,
      children: [
        NotificationSheetTitle(widget.title),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _M.bioGap,
              children: [
                Text(
                  widget.description,
                  style: _T
                      .kycBodyMedium(persian: persian)
                      .copyWith(color: roles.onSurfaceVariant),
                ),
                Row(
                  spacing: _M.bioGap,
                  children: [
                    tile(widget.fromLabel, _from, _Editing.from),
                    tile(widget.toLabel, _to, _Editing.to),
                  ],
                ),
                if (_editing != _Editing.none)
                  NotificationTimeWheel(
                    key: ValueKey(_editing),
                    minutes: _editing == _Editing.from ? _from : _to,
                    hourLabel: widget.hourLabel,
                    minuteLabel: widget.minuteLabel,
                    formatNumber: widget.formatNumber,
                    onChanged: (value) => setState(() {
                      if (_editing == _Editing.from) {
                        _from = value;
                      } else {
                        _to = value;
                      }
                    }),
                  ),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  runSpacing: _K.dayChipGap,
                  children: [
                    for (var day = 0; day < 7; day++)
                      _DayChip(
                        letter: widget.dayLetters[day],
                        name: widget.dayNames[day],
                        selected: _days.contains(day),
                        onTap: () => setState(() {
                          _days = {
                            for (final d in _days)
                              if (d != day) d,
                            if (!_days.contains(day)) day,
                          };
                        }),
                      ),
                  ],
                ),
                Material(
                  color: roles.surfaceContainerBase,
                  borderRadius: BorderRadiusDirectional.circular(
                    _M.inviteGroupRadius,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ListRow(
                    elementId: 'notifications.quiet.urgent',
                    label: widget.urgentLabel,
                    detail: widget.urgentHint,
                    trailing: ListRowTrailing.toggle,
                    toggled: _urgent,
                    onToggle: (value) => setState(() => _urgent = value),
                  ),
                ),
              ],
            ),
          ),
        ),
        NotificationSheetActions(
          idPrefix: 'notifications.quiet',
          save: widget.save,
          cancel: widget.cancel,
          onSave: _days.isEmpty ? null : () => _finish(true),
          onCancel: () => Navigator.of(context).pop(),
          extra: widget.initiallyEnabled
              ? AppButton(
                  elementId: 'notifications.quiet.turn-off',
                  family: AppButtonFamily.fill,
                  type: AppButtonType.tonal,
                  label: widget.turnOff,
                  onPressed: () => _finish(false),
                )
              : null,
        ),
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.letter,
    required this.name,
    required this.selected,
    required this.onTap,
  });
  final String letter, name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox.square(
          dimension: _K.dayChip,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected
                  ? roles.palettePrimary
                  : roles.surfaceContainerBase,
              border: selected
                  ? null
                  : Border.all(color: roles.color('Outline/Variant')),
            ),
            child: Center(
              child: Text(
                letter,
                style: _T
                    .inviteNote(persian: persian)
                    .copyWith(
                      color: selected
                          ? SettingsAccountInstanceColors.onPrimary
                          : roles.onSurfaceVariant,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
