import 'package:flutter_riverpod/flutter_riverpod.dart';

enum DailyPlayLimitAction { remind, lock }

typedef DailyPlayLimit = ({Duration duration, DailyPlayLimitAction action});

final class DailyPlayLimitSettings {
  const DailyPlayLimitSettings({
    required this.value,
    required this.minimumMinutes,
    required this.maximumMinutes,
    required this.stepMinutes,
    required this.quickMinutes,
    required this.revision,
  });

  final DailyPlayLimit value;
  final int minimumMinutes, maximumMinutes, stepMinutes, revision;
  final List<int> quickMinutes;

  static DailyPlayLimitSettings? parse(Object? raw) {
    if (raw is! Map) return null;
    final minutes = raw['minutes'];
    final action = switch (raw['action']) {
      'remind' => DailyPlayLimitAction.remind,
      'lock' => DailyPlayLimitAction.lock,
      _ => null,
    };
    final minimum = raw['minimumMinutes'];
    final maximum = raw['maximumMinutes'];
    final step = raw['stepMinutes'];
    final revision = raw['revision'];
    final quick = raw['quickMinutes'];
    if (minutes is! int ||
        action == null ||
        minimum is! int ||
        maximum is! int ||
        step is! int ||
        step <= 0 ||
        minimum <= 0 ||
        maximum < minimum ||
        maximum > 24 * Duration.minutesPerHour ||
        (maximum - minimum).remainder(step) != 0 ||
        revision is! int ||
        revision < 0 ||
        quick is! List ||
        quick.isEmpty ||
        quick.toSet().length != quick.length) {
      return null;
    }
    bool valid(Object? value) =>
        value is int &&
        (value == 0 ||
            (value >= minimum &&
                value <= maximum &&
                (value - minimum).remainder(step) == 0));
    if (!valid(minutes) || !quick.every(valid)) return null;
    return DailyPlayLimitSettings(
      value: (duration: Duration(minutes: minutes), action: action),
      minimumMinutes: minimum,
      maximumMinutes: maximum,
      stepMinutes: step,
      quickMinutes: List<int>.unmodifiable(quick),
      revision: revision,
    );
  }
}

/// The composition root projects the authenticated account policy.
final dailyPlayLimitProvider = Provider<DailyPlayLimit?>((_) => null);

final readDailyPlayLimitProvider =
    Provider<Future<DailyPlayLimit?> Function()?>((_) => null);
