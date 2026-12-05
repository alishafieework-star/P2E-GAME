import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'device_boolean_preference.dart';

final homeBalanceStoreProvider = Provider<DeviceBoolStore>(
  (_) => EphemeralDeviceBoolStore(true),
);

final homeBalanceVisibleProvider =
    AsyncNotifierProvider<HomeBalanceVisibility, bool>(
      HomeBalanceVisibility.new,
    );

class HomeBalanceVisibility extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => ref.watch(homeBalanceStoreProvider).read();

  Future<void> setVisible(bool value) async {
    final store = ref.read(homeBalanceStoreProvider);
    await store.write(value);
    if (ref.mounted && identical(ref.read(homeBalanceStoreProvider), store)) {
      state = AsyncData(value);
    }
  }
}
