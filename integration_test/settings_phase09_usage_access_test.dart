import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/platform/responsible_usage_adapter.dart';
import 'package:mygame_p2e/shared/platform/responsible_usage.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const port = SystemResponsibleUsage();

  testWidgets('Android Usage Access returns only measured MyGame time', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox.expand());
    final initial = await port.readWeek();
    expect(initial.status, ResponsibleUsageStatus.accessRequired);
    expect(initial.days, isEmpty);
    debugPrint('USAGE_PROBE_OPEN');
    expect(await port.openSettings(), isTrue);

    final granted = await _waitFor(port, ResponsibleUsageStatus.ready);
    expect(granted.days, hasLength(7));
    expect(granted.days.last.foreground, isNotNull);
    expect(granted.days.last.foreground, greaterThan(Duration.zero));
    debugPrint('USAGE_PROBE_GRANTED');
    expect(await port.openSettings(), isTrue);

    final revoked = await _waitFor(port, ResponsibleUsageStatus.accessRequired);
    expect(revoked.days, isEmpty);
    final evidence = {
      'initial': initial.status.name,
      'returned': granted.status.name,
      'bands': granted.days.length,
      'todayMilliseconds': granted.days.last.foreground!.inMilliseconds,
      'revoked': revoked.status.name,
    };
    binding.reportData = evidence;
    debugPrint('USAGE_PROBE_FINISHED ${jsonEncode(evidence)}');
  });
}

Future<ResponsibleUsageWeek> _waitFor(
  ResponsibleUsagePort port,
  ResponsibleUsageStatus status,
) async {
  final elapsed = Stopwatch()..start();
  while (elapsed.elapsed < const Duration(seconds: 90)) {
    final reading = await port.readWeek();
    if (reading.status == status &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      return reading;
    }
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }
  throw StateError('Native Usage Access did not reach ${status.name}');
}
