import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/shared/platform/play_warnings.dart';

void main() {
  test(
    'unusual play uses only measured previous dates and separates today',
    () {
      final today = DateTime.utc(2026, 12, 5);
      final history = [
        for (final offset in [1, 2, 7, 8, -1, 0])
          (
            date: today.subtract(Duration(days: offset)),
            games: {'game': Duration(minutes: offset == 0 ? 44 : 30)},
          ),
      ];
      expect(
        timeUntilUnusualPlay(history, today, 50),
        const Duration(minutes: 1),
      );
      expect(timeUntilUnusualPlay(history.take(2).toList(), today, 50), isNull);
    },
  );
}
