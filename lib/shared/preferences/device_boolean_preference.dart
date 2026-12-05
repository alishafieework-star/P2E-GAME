import 'package:shared_preferences/shared_preferences.dart';

abstract interface class DeviceBoolStore {
  Future<bool> read();
  Future<void> write(bool value);
}

class SharedPrefsBoolPreferenceStore implements DeviceBoolStore {
  const SharedPrefsBoolPreferenceStore(this.key, {required this.defaultValue});

  final String key;
  final bool defaultValue;

  @override
  Future<bool> read() async =>
      (await SharedPreferences.getInstance()).getBool(key) ?? defaultValue;

  @override
  Future<void> write(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setBool(key, value)) {
      await preferences.reload();
      throw StateError('Device preference was not saved');
    }
  }
}

final class EphemeralDeviceBoolStore implements DeviceBoolStore {
  EphemeralDeviceBoolStore(this._value);
  bool _value;

  @override
  Future<bool> read() async => _value;

  @override
  Future<void> write(bool value) async => _value = value;
}
