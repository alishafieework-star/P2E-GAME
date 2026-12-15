import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Interface languages the Language screen can select (D-505). Arabic is
/// listed in Settings but not selectable until its ARB file ships.
const selectableAppLanguages = <String>['fa', 'en'];
const defaultAppLanguage = 'fa';

abstract interface class DeviceLocaleStore {
  Future<String?> read();
  Future<void> write(String languageCode);
}

final class SharedPrefsDeviceLocaleStore implements DeviceLocaleStore {
  const SharedPrefsDeviceLocaleStore();
  static const _key = 'pref.appLanguage';

  @override
  Future<String?> read() async =>
      (await SharedPreferences.getInstance()).getString(_key);

  @override
  Future<void> write(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(_key, languageCode)) {
      throw StateError('Language preference was not saved');
    }
  }
}

final deviceLocaleStoreProvider = Provider<DeviceLocaleStore>(
  (ref) => const SharedPrefsDeviceLocaleStore(),
);

/// The chosen interface language code. Starts at the product default and
/// switches to the stored choice as soon as it is read.
final class DeviceLocalePreference extends Notifier<String> {
  @override
  String build() {
    _restore();
    return defaultAppLanguage;
  }

  Future<void> _restore() async {
    try {
      final stored = await ref.read(deviceLocaleStoreProvider).read();
      if (!ref.mounted) return;
      if (stored != null && selectableAppLanguages.contains(stored)) {
        state = stored;
      }
    } on Object {
      // Keep the default when the store cannot be read.
    }
  }

  /// Applies the language immediately, then persists it. The choice is kept
  /// for this run even if saving fails; the error is rethrown for feedback.
  Future<void> select(String languageCode) async {
    if (!selectableAppLanguages.contains(languageCode)) return;
    state = languageCode;
    await ref.read(deviceLocaleStoreProvider).write(languageCode);
  }
}

final deviceLocalePreferenceProvider =
    NotifierProvider<DeviceLocalePreference, String>(
      DeviceLocalePreference.new,
    );
