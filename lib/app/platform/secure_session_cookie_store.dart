import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'session_cookie_store.dart';

/// Android Keystore / iOS Keychain via the platform secure store (D-154).
///
/// Android uses EncryptedSharedPreferences. iOS items are readable after the
/// first unlock and never leave this device (no backup migration, no iCloud
/// Keychain). A storage or decoding failure reads as "no stored session"
/// and removes the key, so a damaged store can never stop networking
/// (D-461, S-TOK-10). This class does not log values.
final class SecureSessionCookieStore implements SessionCookieStore {
  const SecureSessionCookieStore([FlutterSecureStorage? storage])
    : _storage = storage ?? defaultStorage;

  static const defaultStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  static const _key = 'p2e.player.session.cookies';
  static final _allowed = {...sessionCookieNames, sessionCookieExpiryKey};

  final FlutterSecureStorage _storage;

  @override
  Future<Map<String, Map<String, String>>> readAll() async {
    final String? raw;
    try {
      raw = await _storage.read(key: _key);
    } on Object {
      await _discard();
      return {};
    }
    if (raw == null || raw.isEmpty) return {};
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      await _discard();
      return {};
    }
    if (decoded is! Map) {
      await _discard();
      return {};
    }
    return {
      for (final host in decoded.entries)
        if (host.key is String && host.value is Map)
          host.key as String: {
            for (final cookie in (host.value as Map).entries)
              if (cookie.key is String &&
                  cookie.value is String &&
                  _allowed.contains(cookie.key))
                cookie.key as String: cookie.value as String,
          },
    };
  }

  @override
  Future<void> writeAll(Map<String, Map<String, String>> cookies) async {
    final kept = {
      for (final host in cookies.entries)
        host.key: {
          for (final name in _allowed)
            if (host.value[name] != null) name: host.value[name]!,
        },
    }..removeWhere((_, value) => value.isEmpty);
    if (kept.isEmpty) {
      await clear();
      return;
    }
    await _storage.write(key: _key, value: jsonEncode(kept));
  }

  @override
  Future<void> clear() => _storage.delete(key: _key);

  Future<void> _discard() async {
    try {
      await _storage.delete(key: _key);
    } on Object {
      // Nothing more can be done; the caller already treats this as signed out.
    }
  }
}
