import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _T = SettingsProfileInstanceText;
typedef IdentityWheelChoice = ({int value, String label});

enum IdentityBirthWheelKind { day, month, year }

class IdentityBirthDateSheetSurface extends StatelessWidget {
  const IdentityBirthDateSheetSurface({
    super.key,
    required this.title,
    required this.note,
    required this.done,
    required this.cancel,
    required this.dayLabel,
    required this.monthLabel,
    required this.yearLabel,
    required this.day,
    required this.month,
    required this.year,
    required this.days,
    required this.months,
    required this.years,
    required this.onDay,
    required this.onMonth,
    required this.onYear,
    required this.onDone,
    required this.onCancel,
  });
  final String title, note, done, cancel, dayLabel, monthLabel, yearLabel;
  final int day, month, year;
  final List<IdentityWheelChoice> days, months, years;
  final ValueChanged<int> onDay, onMonth, onYear;
  final VoidCallback onDone, onCancel;
  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final scale =
        MediaQuery.textScalerOf(context).scale(_M.kycWheelSelectedFontSize) /
        _M.kycWheelSelectedFontSize;
    final row = _M.kycWheelItemHeight * (scale < 1 ? 1 : scale);
    return accountInstanceIdentity(
      context,
      elementId: 'account.identity.birth-date.sheet',
      componentId: 'account.identity-birth-date',
      sourceNode: '23168:229495',
      rawName: 'Date of birth Sheet',
      child: Material(
        color: roles.surfaceContainerBase,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            _M.pageHeadingPaddingInline,
            _M.inviteSheetTop,
            _M.pageHeadingPaddingInline,
            _M.inviteSheetBottom +
                _M.sectionPadding +
                MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _M.sectionPadding,
            children: [
              Center(
                child: Container(
                  width: _M.inviteSheetGrabberWidth,
                  height: _M.inviteSheetGrabberHeight,
                  decoration: BoxDecoration(
                    color: roles.onSurfaceMuted,
                    borderRadius: BorderRadiusDirectional.circular(
                      _M.inviteSheetGrabberRadius,
                    ),
                  ),
                ),
              ),
              Text(
                title,
                style: _T
                    .inviteSheetTitle(persian: persian)
                    .copyWith(color: roles.onSurfaceEmphasis),
              ),
              Text(
                note,
                style: _T
                    .kycBodyMedium(persian: persian)
                    .copyWith(color: roles.onSurfaceVariant),
              ),
              Container(
                key: const ValueKey('identity.birth-date.wheel'),
                padding: const EdgeInsetsDirectional.all(_M.kycWheelPadding),
                decoration: BoxDecoration(
                  color: roles.surfaceContainerBase,
                  borderRadius: BorderRadiusDirectional.circular(
                    _M.kycWheelRadius,
                  ),
                ),
                child: SizedBox(
                  height: row * _M.kycWheelVisibleRows,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      // D-324: preserve full-sized text at2x. Overflowing columns
                      // scroll together horizontally instead of truncating dates.
                      var columnWidth = constraints.maxWidth / 3;
                      for (final column in [
                        (choices: days, value: day),
                        (choices: months, value: month),
                        (choices: years, value: year),
                      ]) {
                        final selected = column.choices.indexWhere(
                          (c) => c.value == column.value,
                        );
                        for (final (index, choice) in column.choices.indexed) {
                          final distance = (selected - index).abs();
                          if (distance > 2) continue;
                          final painter = TextPainter(
                            text: TextSpan(
                              text: choice.label,
                              style: distance == 0
                                  ? _T.kycWheelSelected(persian: persian)
                                  : distance == 1
                                  ? _T.kycWheelNeighbor(persian: persian)
                                  : _T.kycWheelOuter(persian: persian),
                            ),
                            textDirection: Directionality.of(context),
                            textScaler: MediaQuery.textScalerOf(context),
                            maxLines: 1,
                          )..layout();
                          final width =
                              painter.width + _M.kycWheelRowInline * 2;
                          if (width > columnWidth) columnWidth = width;
                          painter.dispose();
                        }
                      }
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SizedBox(
                          width: columnWidth * 3,
                          child: Stack(
                            children: [
                              Center(
                                child: Container(
                                  height: row,
                                  decoration: BoxDecoration(
                                    color: roles.surfaceContainerHigh,
                                    borderRadius:
                                        BorderRadiusDirectional.circular(
                                          _M.kycWheelSelectionRadius,
                                        ),
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: _BirthWheelColumn(
                                      key: ValueKey(
                                        'day-$year-$month-${days.first.value}-${days.last.value}',
                                      ),
                                      kind: IdentityBirthWheelKind.day,
                                      label: dayLabel,
                                      choices: days,
                                      value: day,
                                      onChanged: onDay,
                                    ),
                                  ),
                                  Expanded(
                                    child: _BirthWheelColumn(
                                      key: ValueKey(
                                        'month-$year-${months.first.value}-${months.last.value}',
                                      ),
                                      kind: IdentityBirthWheelKind.month,
                                      label: monthLabel,
                                      choices: months,
                                      value: month,
                                      onChanged: onMonth,
                                    ),
                                  ),
                                  Expanded(
                                    child: _BirthWheelColumn(
                                      kind: IdentityBirthWheelKind.year,
                                      label: yearLabel,
                                      choices: years,
                                      value: year,
                                      onChanged: onYear,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _M.inviteSheetButtonGap,
                children: [
                  AppButton(
                    elementId: 'account.identity.birth-date.done',
                    family: AppButtonFamily.fill,
                    label: done,
                    onPressed: onDone,
                    backgroundColor: SettingsAccountInstanceColors.primary,
                    foregroundColor: SettingsAccountInstanceColors.onPrimary,
                  ),
                  AppButton(
                    elementId: 'account.identity.birth-date.cancel',
                    family: AppButtonFamily.fill,
                    type: AppButtonType.text,
                    label: cancel,
                    onPressed: onCancel,
                    foregroundColor: roles.onSurfaceEmphasis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A flat snapping PageView matches the five source rows, without imposing
/// a platform picker or inventing the perspective of a cylindrical wheel.
class _BirthWheelColumn extends StatefulWidget {
  const _BirthWheelColumn({
    super.key,
    required this.kind,
    required this.label,
    required this.choices,
    required this.value,
    required this.onChanged,
  });
  final IdentityBirthWheelKind kind;
  final String label;
  final List<IdentityWheelChoice> choices;
  final int value;
  final ValueChanged<int> onChanged;
  @override
  State<_BirthWheelColumn> createState() => _BirthWheelColumnState();
}

class _BirthWheelColumnState extends State<_BirthWheelColumn> {
  late final PageController _pages = PageController(
    keepPage: false,
    initialPage: widget.choices.indexWhere((c) => c.value == widget.value),
    viewportFraction: 1 / _M.kycWheelVisibleRows,
  );
  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _move(int offset) {
    final current = widget.choices.indexWhere((c) => c.value == widget.value);
    final next = (current + offset).clamp(0, widget.choices.length - 1);
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(next);
    } else {
      _pages.animateToPage(
        next,
        duration: AccountMenuTokens.pagePush,
        curve: AccountMenuTokens.enterCurve,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final current = widget.choices.indexWhere((c) => c.value == widget.value);
    assert(
      current >= 0,
      'Wheel value must be in its supplied server-bounded choices',
    );
    return Semantics(
      label: widget.label,
      value: widget.choices[current].label,
      increasedValue: current + 1 < widget.choices.length
          ? widget.choices[current + 1].label
          : null,
      decreasedValue: current > 0 ? widget.choices[current - 1].label : null,
      onIncrease: current + 1 < widget.choices.length ? () => _move(1) : null,
      onDecrease: current > 0 ? () => _move(-1) : null,
      child: PageView.builder(
        key: ValueKey('identity.birth-date.${widget.kind.name}.pages'),
        controller: _pages,
        scrollDirection: Axis.vertical,
        allowImplicitScrolling: true,
        itemCount: widget.choices.length,
        onPageChanged: (index) => widget.onChanged(widget.choices[index].value),
        itemBuilder: (context, index) {
          final distance = (index - current).abs();
          final style = distance == 0
              ? _T.kycWheelSelected(persian: rtl)
              : distance == 1
              ? _T.kycWheelNeighbor(persian: rtl)
              : _T.kycWheelOuter(persian: rtl);
          return Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: _M.kycWheelRowInline,
            ),
            child: Center(
              child: Opacity(
                opacity: distance > 1 ? _M.kycWheelOuterOpacity : 1,
                child: Text(
                  widget.choices[index].label,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: style.copyWith(
                    color: distance == 0
                        ? roles.onSurfaceEmphasis
                        : distance == 1
                        ? roles.onSurfaceBase
                        : roles.onSurfaceMuted,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
