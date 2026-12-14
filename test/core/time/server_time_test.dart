import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/core/time/server_time.dart';

void main() {
  test('a zone-less server time is read as Tehran', () {
    expect(
      parseServerTime('2026-12-15T00:00:00'),
      DateTime.utc(2026, 12, 14, 20, 30),
    );
    expect(parseServerTime('2026-12-15T00:00:00Z'), DateTime.utc(2026, 12, 15));
    expect(parseServerTime(null), isNull);
    expect(parseServerTime('soon'), isNull);
  });

  test('the Tehran day turns at 20:30 UTC', () {
    expect(
      tehranDay(DateTime.utc(2026, 12, 14, 20, 29)),
      DateTime.utc(2026, 12, 14),
    );
    expect(
      tehranDay(DateTime.utc(2026, 12, 14, 20, 30)),
      DateTime.utc(2026, 12, 15),
    );
  });
}
