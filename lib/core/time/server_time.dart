/// The backend writes host-local (Tehran) wall-clock times without a zone
/// (audit 2, T11). Iran has had no daylight saving since 2022, so the offset is
/// a constant UTC+03:30.
const tehranOffset = Duration(hours: 3, minutes: 30);

/// Parses a server time into UTC. A value with its own zone keeps it.
DateTime? parseServerTime(Object? value) {
  if (value is! String || value.isEmpty) return null;
  final parsed = DateTime.tryParse(value);
  if (parsed == null) return null;
  if (parsed.isUtc) return parsed;
  return DateTime.utc(
    parsed.year,
    parsed.month,
    parsed.day,
    parsed.hour,
    parsed.minute,
    parsed.second,
    parsed.millisecond,
  ).subtract(tehranOffset);
}

/// The Tehran calendar day of [instant], used to drop day-scoped caches.
DateTime tehranDay(DateTime instant) {
  final local = instant.toUtc().add(tehranOffset);
  return DateTime.utc(local.year, local.month, local.day);
}
