import 'package:shared_preferences/shared_preferences.dart';

import 'session_cookie_store.dart';

/// A flag that lives in app-private storage which the OS wipes on uninstall
/// (SharedPreferences / UserDefaults). The iOS Keychain does not survive that
/// wipe the same way: it outlives a reinstall, so the marker tells a fresh
/// install from a later launch (D-461, S-TOK-04).
abstract interface class InstallMarker {
  Future<bool> isSet();

  Future<void> set();
}

final class SharedPreferencesInstallMarker implements InstallMarker {
  const SharedPreferencesInstallMarker();

  static const key = 'pref.sessionStoreInstalled.v1';

  @override
  Future<bool> isSet() async =>
      (await SharedPreferences.getInstance()).getBool(key) ?? false;

  @override
  Future<void> set() async {
    await (await SharedPreferences.getInstance()).setBool(key, true);
  }
}

/// Clears a session left in secure storage by a previous install, once.
///
/// The first [readAll] on a device without the marker deletes whatever the
/// inner store holds and sets the marker. A failing marker never purges and
/// never throws: signing the player out must not depend on preferences.
final class FirstRunPurgingCookieStore implements SessionCookieStore {
  FirstRunPurgingCookieStore(this._inner, this._marker);

  final SessionCookieStore _inner;
  final InstallMarker _marker;
  Future<void>? _checked;

  Future<void> _ensure() => _checked ??= _check();

  Future<void> _check() async {
    final bool seen;
    try {
      seen = await _marker.isSet();
    } on Object {
      return;
    }
    if (seen) return;
    try {
      await _inner.clear();
    } on Object {
      // The store failure surfaces on the next read; nothing to do here.
    }
    try {
      await _marker.set();
    } on Object {
      // Without the marker the purge repeats at the next launch, which is
      // safe: it only signs the player out.
    }
  }

  @override
  Future<Map<String, Map<String, String>>> readAll() async {
    await _ensure();
    return _inner.readAll();
  }

  @override
  Future<void> writeAll(Map<String, Map<String, String>> cookies) async {
    await _ensure();
    return _inner.writeAll(cookies);
  }

  @override
  Future<void> clear() => _inner.clear();
}
