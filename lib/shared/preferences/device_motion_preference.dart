import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'device_boolean_preference.dart';

/// App-wide display preference, independent of the signed-in account.
typedef DeviceMotionStore = DeviceBoolStore;

final class SharedPrefsDeviceMotionStore
    extends SharedPrefsBoolPreferenceStore {
  const SharedPrefsDeviceMotionStore()
    : super('pref.reduceMotion', defaultValue: false);
}

final deviceMotionStoreProvider = Provider<DeviceMotionStore>(
  (_) => EphemeralDeviceBoolStore(false),
);

final deviceReduceMotionProvider =
    AsyncNotifierProvider<DeviceReduceMotion, bool>(DeviceReduceMotion.new);

class DeviceReduceMotion extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => ref.watch(deviceMotionStoreProvider).read();

  Future<void> setReduced(bool value) async {
    final store = ref.read(deviceMotionStoreProvider);
    await store.write(value);
    if (ref.mounted && identical(ref.read(deviceMotionStoreProvider), store)) {
      state = AsyncData(value);
    }
  }
}
