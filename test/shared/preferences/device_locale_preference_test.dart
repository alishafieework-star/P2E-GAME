import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/shared/preferences/device_locale_preference.dart';

final class _MemoryStore implements DeviceLocaleStore {
  _MemoryStore([this.value]);
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String languageCode) async => value = languageCode;
}

void main() {
  ProviderContainer make(_MemoryStore store) {
    final container = ProviderContainer(
      overrides: [deviceLocaleStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('defaults to Persian and switching changes the app locale', () async {
    final store = _MemoryStore();
    final container = make(store);
    expect(container.read(appLocaleProvider), const Locale('fa'));
    await container.read(deviceLocalePreferenceProvider.notifier).select('en');
    expect(container.read(appLocaleProvider), const Locale('en'));
    expect(store.value, 'en');
  });

  test('restores the stored language', () async {
    final container = make(_MemoryStore('en'));
    container.listen(appLocaleProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);
    expect(container.read(appLocaleProvider), const Locale('en'));
  });

  test('ignores a language that is not selectable', () async {
    final store = _MemoryStore();
    final container = make(store);
    await container.read(deviceLocalePreferenceProvider.notifier).select('ar');
    expect(container.read(appLocaleProvider), const Locale('fa'));
    expect(store.value, isNull);
  });
}
