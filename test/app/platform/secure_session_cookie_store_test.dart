import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/first_run_cookie_store.dart';
import 'package:mygame_p2e/app/platform/secure_session_cookie_store.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';

void main() {
  group('SecureSessionCookieStore (S-TOK-02, S-TOK-03, S-TOK-10)', () {
    test('the default storage is hardware backed and this-device-only', () {
      final storage = SecureSessionCookieStore.defaultStorage;
      expect(storage.aOptions.params['encryptedSharedPreferences'], 'true');
      expect(
        storage.iOptions.params['accessibility'],
        'first_unlock_this_device',
      );
      expect(storage.iOptions.params['synchronizable'], 'false');
    });

    test('only session cookies and the expiry entry are stored', () async {
      final storage = _MapStorage();
      final store = SecureSessionCookieStore(storage);
      await store.writeAll({
        'player.test': {
          'AuthToken': 't1',
          'AuthRemember': '1',
          'PlayerPreAuth': 'f1',
          sessionCookieExpiryKey: '{"AuthToken":1}',
          'Other': 'x',
        },
      });
      final raw = jsonDecode(
        storage.values['p2e.player.session.cookies']!,
      ) as Map<String, dynamic>;
      final host = raw['player.test'] as Map<String, dynamic>;
      expect(host.keys, {
        'AuthToken',
        'AuthRemember',
        'PlayerPreAuth',
        sessionCookieExpiryKey,
      });
      expect((await store.readAll())['player.test'], {
        'AuthToken': 't1',
        'AuthRemember': '1',
        'PlayerPreAuth': 'f1',
        sessionCookieExpiryKey: '{"AuthToken":1}',
      });
    });

    test('an empty jar deletes the key', () async {
      final storage = _MapStorage();
      final store = SecureSessionCookieStore(storage);
      await store.writeAll({
        'a': {'AuthToken': 't'},
      });
      await store.writeAll({'a': {}});
      expect(storage.values, isEmpty);
    });

    test(
      'a keystore failure reads as signed out and removes the key',
      () async {
        final storage = _MapStorage(failRead: true);
        storage.values['p2e.player.session.cookies'] = 'x';
        final store = SecureSessionCookieStore(storage);
        expect(await store.readAll(), isEmpty);
        expect(storage.values, isEmpty);
      },
    );

    test('corrupt JSON reads as empty and removes the key', () async {
      final storage = _MapStorage();
      storage.values['p2e.player.session.cookies'] = '{not json';
      final store = SecureSessionCookieStore(storage);
      expect(await store.readAll(), isEmpty);
      expect(storage.values, isEmpty);
    });

    test('a failing delete is swallowed', () async {
      final storage = _MapStorage(failRead: true, failDelete: true);
      final store = SecureSessionCookieStore(storage);
      expect(await store.readAll(), isEmpty);
    });
  });

  group('FirstRunPurgingCookieStore (S-TOK-04)', () {
    test('the first run clears leftovers and sets the marker once', () async {
      final inner = MemorySessionCookieStore();
      await inner.writeAll({
        'player.test': {'AuthToken': 'from-previous-install'},
      });
      final marker = _Marker();
      final store = FirstRunPurgingCookieStore(inner, marker);
      expect(await store.readAll(), isEmpty);
      expect(inner.jars, isEmpty);
      expect(marker.isSetNow, isTrue);
      expect(marker.sets, 1);
      await inner.writeAll({
        'player.test': {'AuthToken': 'new-session'},
      });
      expect(
        (await store.readAll())['player.test']!['AuthToken'],
        'new-session',
      );
      expect(marker.sets, 1);
    });

    test('later runs pass through untouched', () async {
      final inner = MemorySessionCookieStore();
      await inner.writeAll({
        'player.test': {'AuthToken': 't1'},
      });
      final store = FirstRunPurgingCookieStore(inner, _Marker(already: true));
      expect((await store.readAll())['player.test']!['AuthToken'], 't1');
    });

    test('a marker failure never purges and never throws', () async {
      final inner = MemorySessionCookieStore();
      await inner.writeAll({
        'player.test': {'AuthToken': 't1'},
      });
      final store = FirstRunPurgingCookieStore(inner, _Marker(failRead: true));
      expect((await store.readAll())['player.test']!['AuthToken'], 't1');
    });

    test('a write before any read still sets the marker', () async {
      final marker = _Marker();
      final inner = MemorySessionCookieStore();
      final store = FirstRunPurgingCookieStore(inner, marker);
      await store.writeAll({
        'player.test': {'AuthToken': 't1'},
      });
      expect(marker.isSetNow, isTrue);
      expect(inner.jars['player.test']!['AuthToken'], 't1');
    });

    test('clear forwards to the inner store', () async {
      final inner = MemorySessionCookieStore();
      await inner.writeAll({
        'a': {'AuthToken': 't'},
      });
      final store = FirstRunPurgingCookieStore(inner, _Marker(already: true));
      await store.clear();
      expect(inner.jars, isEmpty);
    });
  });
}

final class _Marker implements InstallMarker {
  _Marker({bool already = false, this.failRead = false}) : isSetNow = already;

  bool isSetNow;
  final bool failRead;
  int sets = 0;

  @override
  Future<bool> isSet() async {
    if (failRead) throw StateError('prefs');
    return isSetNow;
  }

  @override
  Future<void> set() async {
    sets++;
    isSetNow = true;
  }
}

final class _MapStorage extends FlutterSecureStorage {
  _MapStorage({this.failRead = false, this.failDelete = false});

  final bool failRead;
  final bool failDelete;
  final Map<String, String> values = {};

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (failRead) throw PlatformException(code: 'keystore');
    return values[key];
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (failDelete) throw PlatformException(code: 'keystore');
    values.remove(key);
  }
}
