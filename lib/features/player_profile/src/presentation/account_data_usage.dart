import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/platform/device_data_usage.dart';
import '../../../../shared/session/session.dart';

final deviceDataUsagePortProvider = Provider<DeviceDataUsagePort?>((_) => null);

final accountDeviceDataUsageProvider =
    FutureProvider.autoDispose<DeviceDataUsage?>((ref) {
      ref.watch(sessionScopeProvider);
      if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
        return null;
      }
      final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
      ref.onDispose(lifecycle.dispose);
      return ref.watch(deviceDataUsagePortProvider)?.readUsage();
    });
