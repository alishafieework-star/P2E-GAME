import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../session/session.dart';
import 'game_play_history.dart';

typedef PlayWarnings = ({Duration? longSession, int? unusualPercent});

typedef PlayWarningSettings = ({
  PlayWarnings value,
  int longMinutes,
  int unusualPercent,
  int revision,
});

PlayWarningSettings? parsePlayWarningSettings(Object? raw) {
  if (raw is! Map) return null;
  final long = raw['longSession'];
  final unusual = raw['unusual'];
  final minutes = raw['longMinutes'];
  final percent = raw['unusualPercent'];
  final revision = raw['revision'];
  if (long is! bool ||
      unusual is! bool ||
      minutes is! int ||
      minutes <= 0 ||
      minutes > 720 ||
      percent is! int ||
      percent <= 0 ||
      percent > 1000 ||
      revision is! int ||
      revision < 0) {
    return null;
  }
  return (
    value: (
      longSession: long ? Duration(minutes: minutes) : null,
      unusualPercent: unusual ? percent : null,
    ),
    longMinutes: minutes,
    unusualPercent: percent,
    revision: revision,
  );
}

final playWarningsProvider = Provider<PlayWarnings?>((_) => null);

/// Keeps an already shown daily warning across stages in the same login.
final unusualPlayNoticeProvider = Provider<UnusualPlayNotice>((ref) {
  ref.watch(sessionScopeProvider);
  return UnusualPlayNotice();
});

class UnusualPlayNotice {
  DateTime? day;
}

/// Time until today's measured play reaches the chosen percentage above the
/// average of measured days in the seven-date window before today.
Duration? timeUntilUnusualPlay(
  List<GamePlayDay> history,
  DateTime day,
  int percentage,
) {
  final from = day.subtract(const Duration(days: 7));
  var total = 0;
  var count = 0;
  var today = 0;
  for (final entry in history) {
    if (entry.date.isBefore(from) || entry.date.isAfter(day)) continue;
    final measured = entry.games.values.fold<int>(
      0,
      (sum, elapsed) => sum + elapsed.inMicroseconds,
    );
    if (entry.date == day) {
      today = measured;
    } else if (measured > 0) {
      total += measured;
      count++;
    }
  }
  if (count < 3) return null;
  final divisor = count * 100;
  final threshold = (total * (100 + percentage) + divisor - 1) ~/ divisor;
  return Duration(microseconds: threshold - today);
}
