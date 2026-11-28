import 'app_logger.dart';

/// Temporary diagnostics stay local, redacted and absent from product builds.
void agentDebugLog({
  required String location,
  required String message,
  required String hypothesisId,
  Map<String, Object?> data = const {},
}) {
  if (const bool.fromEnvironment('dart.vm.product')) return;
  AppLogger(minimumLevel: LogLevel.debug).log(
    LogLevel.debug,
    message,
    fields: {'location': location, 'hypothesisId': hypothesisId, ...data},
  );
}
