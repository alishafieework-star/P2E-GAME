import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/backend/api_client.dart';
import '../config/app_config.dart';
import 'transports.dart';

/// The one player API client of the real backend. Null outside remote mode;
/// `authBindings` overrides it with [apiClientFor], because the app config is a
/// composition input, not a provider this file may depend on.
final apiClientProvider = Provider<ApiClient?>((_) => null);

ApiClient? apiClientFor(Ref ref, AppConfig config) {
  if (config.backendMode != BackendMode.remote ||
      config.remoteApiBase.isEmpty) {
    return null;
  }
  return ApiClient(
    transport: ref.watch(jsonHttpTransportProvider),
    root: ApiClient.rootOf(config.remoteApiBase),
    origin: config.remoteApiOrigin,
  );
}
