/// Parses a time from the Users API.
///
/// `PlayerCodeResult.expiresAtUtc` is a `DateTimeOffset` and carries `Z` or an
/// offset. `Current.expiresAtUtc` is a .NET `DateTime` that the server writes
/// as Iran wall-clock time (UTC+3:30, no daylight saving since 2022) without
/// any offset, in spite of its name (audit D-AUTH-14). A value without a zone
/// is therefore read as Iran time; a value with one is exact. The result is
/// always UTC.
DateTime parseUsersTime(String text) {
  final value = text.trim();
  final parsed = DateTime.parse(value);
  final hasZone = RegExp(r'(?:[zZ]|[+-]\d{2}(?::?\d{2})?)$')
      .hasMatch(value.contains('T') ? value.substring(value.indexOf('T')) : '');
  if (hasZone) return parsed.toUtc();
  return DateTime.utc(
    parsed.year,
    parsed.month,
    parsed.day,
    parsed.hour,
    parsed.minute,
    parsed.second,
    parsed.millisecond,
    parsed.microsecond,
  ).subtract(const Duration(hours: 3, minutes: 30));
}
