import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/digits.dart';
import '../../../../shared/formatting/solar_birth_date.dart';
import 'widgets/account_sheet_host.dart';
import 'widgets/identity_birth_wheel.dart';

/// A local draft. Done returns one Gregorian civil day; Cancel/route dismissal
/// never changes the parent form and no wheel action writes to a server.
class IdentityBirthDateSheet extends StatefulWidget {
  const IdentityBirthDateSheet({
    super.key,
    required this.minimum,
    required this.maximum,
    required this.initial,
    required this.onDone,
    required this.onCancel,
  });
  final DateTime minimum, maximum, initial;
  final ValueChanged<DateTime> onDone;
  final VoidCallback onCancel;
  @override
  State<IdentityBirthDateSheet> createState() => _IdentityBirthDateSheetState();
}

class _IdentityBirthDateSheetState extends State<IdentityBirthDateSheet> {
  late final _range = SolarBirthDateRange(
    minimum: widget.minimum,
    maximum: widget.maximum,
  );
  late SolarBirthDate _date = _range.clamp(solarBirthDate(widget.initial));
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context),
        language = Localizations.localeOf(context).languageCode;
    final monthNames = [
      s.accountIdentitySolarMonth1,
      s.accountIdentitySolarMonth2,
      s.accountIdentitySolarMonth3,
      s.accountIdentitySolarMonth4,
      s.accountIdentitySolarMonth5,
      s.accountIdentitySolarMonth6,
      s.accountIdentitySolarMonth7,
      s.accountIdentitySolarMonth8,
      s.accountIdentitySolarMonth9,
      s.accountIdentitySolarMonth10,
      s.accountIdentitySolarMonth11,
      s.accountIdentitySolarMonth12,
    ];
    List<IdentityWheelChoice> numbers(List<int> values) => [
      for (final value in values)
        (
          value: value,
          label: localizedDigits('$value', languageCode: language),
        ),
    ];
    return AccountSheetHost(
      child: IdentityBirthDateSheetSurface(
        title: s.accountIdentityBirthDate,
        note: s.accountIdentityBirthNote,
        done: s.accountIdentityBirthDone,
        cancel: s.accountIdentityBirthCancel,
        dayLabel: s.accountIdentityBirthDay,
        monthLabel: s.accountIdentityBirthMonth,
        yearLabel: s.accountIdentityBirthYear,
        day: _date.day,
        month: _date.month,
        year: _date.year,
        days: numbers(_range.days(_date.year, _date.month)),
        years: numbers(_range.years),
        months: [
          for (final month in _range.months(_date.year))
            (value: month, label: monthNames[month - 1]),
        ],
        onDay: (day) => setState(() => _date = _range.select(_date, day: day)),
        onMonth: (month) =>
            setState(() => _date = _range.select(_date, month: month)),
        onYear: (year) =>
            setState(() => _date = _range.select(_date, year: year)),
        onDone: () => widget.onDone(solarBirthDateToWire(_date)),
        onCancel: widget.onCancel,
      ),
    );
  }
}
