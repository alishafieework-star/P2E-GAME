import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'json_store.dart';

/// Private cache namespace derived from the server's opaque account id.
/// Consumers still see their existing logical keys; financial stores are separate.
final class AccountJsonStore implements ConditionalJsonStore {
  AccountJsonStore(this.store, String accountId)
    : _prefix = 'account/${sha256.convert(utf8.encode(accountId))}/';
  final JsonStore store;
  final String _prefix;
  String _key(String key) => requireStoreKey('$_prefix${requireStoreKey(key)}');
  @override
  Future<String?> read(String key) => store.read(_key(key));
  @override
  Future<void> write(String key, String value) => store.write(_key(key), value);
  @override
  Future<void> delete(String key) => store.delete(_key(key));
  @override
  Future<bool> deleteIfUnchanged(String key, String expected) {
    final underlying = store;
    if (underlying is! ConditionalJsonStore) {
      return Future.error(
        UnsupportedError('Conditional cache removal unavailable'),
      );
    }
    return underlying.deleteIfUnchanged(_key(key), expected);
  }

  @override
  Future<List<String>> keys() async => [
    for (final key in await store.keys())
      if (key.startsWith(_prefix)) key.substring(_prefix.length),
  ];
}
