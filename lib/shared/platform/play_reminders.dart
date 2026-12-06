import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef PlayReminders = ({Duration interval, bool lateNight});

typedef PlayReminderSettings = ({
  PlayReminders value,
  List<int> options,
  int revision,
});

PlayReminderSettings? parsePlayReminderSettings(Object? raw) {
  if (raw is! Map) return null;
  final minutes = raw['minutes'];
  final lateNight = raw['lateNight'];
  final options = raw['options'];
  final revision = raw['revision'];
  if (minutes is! int ||
      lateNight is! bool ||
      revision is! int ||
      revision < 0 ||
      options is! List ||
      options.toSet().length != options.length ||
      !options.contains(0) ||
      !options.contains(minutes) ||
      !options.every((value) => value is int && value >= 0 && value <= 720)) {
    return null;
  }
  return (
    value: (interval: Duration(minutes: minutes), lateNight: lateNight),
    options: List<int>.unmodifiable(options),
    revision: revision,
  );
}

final playRemindersProvider = Provider<PlayReminders?>((_) => null);
