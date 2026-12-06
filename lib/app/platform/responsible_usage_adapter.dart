import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../shared/platform/responsible_usage.dart';

// PLATFORM(PE-018): iOS has no configured entitlement for native usage history.
final class SystemResponsibleUsage implements ResponsibleUsagePort {
  const SystemResponsibleUsage();

  static const channel = MethodChannel('ir.mci.mygame.p2e/responsible_usage');

  @override
  Future<ResponsibleUsageWeek> readWeek() async {
    if (defaultTargetPlatform != TargetPlatform.android || kIsWeb) {
      return ResponsibleUsageWeek(ResponsibleUsageStatus.unsupported);
    }
    try {
      final reply = await channel.invokeMapMethod<String, Object?>('readWeek');
      return switch (reply?['status']) {
        'ready' => _decodeWeek(reply!['days']),
        'accessRequired' => ResponsibleUsageWeek(
          ResponsibleUsageStatus.accessRequired,
        ),
        _ => ResponsibleUsageWeek(ResponsibleUsageStatus.unavailable),
      };
    } on PlatformException {
      return ResponsibleUsageWeek(ResponsibleUsageStatus.unavailable);
    } on MissingPluginException {
      return ResponsibleUsageWeek(ResponsibleUsageStatus.unavailable);
    }
  }

  ResponsibleUsageWeek _decodeWeek(Object? values) {
    final unavailable = ResponsibleUsageWeek(
      ResponsibleUsageStatus.unavailable,
    );
    if (values is! List || values.length != 7) return unavailable;
    final days = <ResponsibleUsageDay>[];
    for (final value in values) {
      if (value is! Map ||
          value['date'] is! String ||
          !value.containsKey('milliseconds')) {
        return unavailable;
      }
      final label = value['date'] as String;
      final date = DateTime.tryParse('${label}T00:00:00Z');
      if (date == null ||
          date.toIso8601String().split('T').first != label ||
          (days.isNotEmpty && date.difference(days.last.date).inDays != 1)) {
        return unavailable;
      }
      final amount = value['milliseconds'];
      if (amount != null && (amount is! int || amount <= 0)) {
        return unavailable;
      }
      days.add((
        date: date,
        foreground: amount is int ? Duration(milliseconds: amount) : null,
      ));
    }
    return ResponsibleUsageWeek(ResponsibleUsageStatus.ready, days);
  }

  @override
  Future<bool> openSettings() async {
    if (defaultTargetPlatform != TargetPlatform.android || kIsWeb) return false;
    try {
      return await channel.invokeMethod<Object?>('openSettings') == true;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
