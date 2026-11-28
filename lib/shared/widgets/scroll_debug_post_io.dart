import 'package:mygame_p2e/core/diagnostics/app_logger.dart';

/// Legacy scroll hook uses the redacted local sink, with no platform IO.
void postScrollDebugLine(String line) {
  if (const bool.fromEnvironment('dart.vm.product')) return;
  AppLogger(minimumLevel: LogLevel.debug).log(LogLevel.debug, line);
}
