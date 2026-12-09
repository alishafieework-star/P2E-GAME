import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/auth_bindings.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/home_bindings.dart';
import 'package:mygame_p2e/app/lifecycle/dev_session_lifecycle.dart';
import 'package:mygame_p2e/app/platform/confirmed_logout_store.dart';
import 'package:mygame_p2e/app/platform/account_profile_media_cache.dart';
import 'package:mygame_p2e/app/platform/account_download_cache.dart';
import 'package:mygame_p2e/app/platform/game_details_store.dart';
import 'package:mygame_p2e/app/platform/game_play_history_store.dart';
import 'package:mygame_p2e/app/platform/account_game_play_history.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/platform/session_recovery_store.dart';
import 'package:mygame_p2e/app/platform/transports.dart';
import 'package:mygame_p2e/app/platform/webview_data_cleanup.dart';
import 'package:mygame_p2e/app/startup/session_recovery.dart';
import 'package:mygame_p2e/core/storage/account_json_store.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/core/storage/file_json_store.dart';
import 'package:mygame_p2e/core/storage/json_store.dart';
import 'package:mygame_p2e/core/storage/memory_json_store.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:mygame_p2e/shared/platform/identity_camera.dart';

import '../../support/dev_session_http_client.dart';

final _base = Uri.parse('https://logout-recovery.example/');
const _first = '+989110001111', _second = '+989110002111';

String _login(String phone) {
  final response = DevOtpApi.handle(
    OtpApiRequest(
      method: 'POST',
      path: '/auth/phone/password',
      body: jsonEncode({'phone': phone, 'password': DevOtpApi.phonePassword}),
    ),
  );
  return Cookie.fromSetCookieValue(response.headers['set-cookie']!).value;
}

class _Web implements WebViewDataCleanup {
  bool fail = false;
  int calls = 0;
  Future<void> Function()? before;
  @override
  Future<void> clear() async {
    calls++;
    await before?.call();
    if (fail) throw StateError('Controlled cleanup failure');
  }
}

class _CameraCleanup implements IdentityCameraPort {
  bool fail = false;
  int calls = 0;
  @override
  Future<void> stopAll() async {
    calls++;
    if (fail) throw StateError('Controlled camera cleanup failure');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FaultStore implements JsonStore {
  _FaultStore(this.inner);
  final JsonStore inner;
  bool failReceiptWrite = false, failReceiptDelete = false;
  @override
  Future<String?> read(String key) => inner.read(key);
  @override
  Future<List<String>> keys() => inner.keys();
  @override
  Future<void> write(String key, String value) {
    if (failReceiptWrite && key.startsWith('confirmed-logout/')) {
      throw StateError('Controlled receipt write failure');
    }
    return inner.write(key, value);
  }

  @override
  Future<void> delete(String key) {
    if (failReceiptDelete && key.startsWith('confirmed-logout/')) {
      throw StateError('Controlled receipt delete failure');
    }
    return inner.delete(key);
  }
}

class _Host {
  _Host(
    this.cookies,
    this.recovery,
    this.cache,
    this.backend, {
    IdentityCameraPort? camera,
    Future<Directory> Function(String)? downloadDirectory,
    JsonStore? playHistory,
  }) {
    active = IoJsonTransport(
      cookies: cookies,
      clientFactory: () => DevSessionHttpClient(backend),
    );
    final config = AppConfig(
      environment: AppEnvironment.dev,
      fakeApiBase: _base.toString(),
    );
    final overrides = [
      ...authBindings(config),
      ...homeBindings(config),
      sessionCookieStoreProvider.overrideWithValue(cookies),
      jsonHttpTransportProvider.overrideWithValue(active),
      sessionRecoveryStoreProvider.overrideWithValue(recovery),
      gameDetailsCacheStoreProvider.overrideWithValue(cache),
      if (playHistory != null)
        gamePlayHistoryStoreProvider.overrideWithValue(playHistory),
      webViewDataCleanupProvider.overrideWithValue(web),
      if (downloadDirectory != null)
        accountDownloadDirectoryProvider.overrideWithValue(downloadDirectory),
      if (camera != null) identityCameraPortProvider.overrideWithValue(camera),
    ];
    container = ProviderContainer(
      overrides: {for (final override in overrides) override.origin: override}
          .values
          .toList(),
    );
  }
  final MemorySessionCookieStore cookies;
  final JsonStore recovery, cache;
  final DevSessionHttpBackend backend;
  final web = _Web();
  late final IoJsonTransport active;
  late final ProviderContainer container;
  DevSessionLifecycle get lifecycle =>
      container.read(devSessionLifecycleProvider(_base));
  ConfirmedLogoutStore get receipts =>
      container.read(confirmedLogoutStoreProvider);
  Future<DevSessionIdentity> activate() async {
    final identity = await HttpDevSessionClient(active, _base).current();
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    await lifecycle.restore(identity);
    return identity;
  }

  void close() {
    container.dispose();
    active.close();
  }
}

Future<Directory> _downloadDirectory(Directory root, String user) async {
  return Directory('${root.path}/downloads/$user');
}

Future<File> _orphan(Directory root, String user) async {
  final directory = await _downloadDirectory(root, user);
  final transfer = await Directory('${directory.path}/transfer-orphan')
      .create(recursive: true);
  return File('${transfer.path}/game.apk').writeAsBytes([1, 2, 3]);
}

Future<Directory> _ownedDirectory() async {
  final directory = await Directory.systemTemp.createTemp(
    'settings-logout-recovery-',
  );
  addTearDown(() async {
    final target = await directory.resolveSymbolicLinks();
    final parent = await Directory.systemTemp.resolveSymbolicLinks();
    if (Directory(target).parent.path != parent ||
        !Directory(target).uri.pathSegments
            .where((s) => s.isNotEmpty)
            .last
            .startsWith('settings-logout-recovery-')) {
      throw StateError(
        'Refusing cleanup outside the owned temporary directory',
      );
    }
    await Directory(target).delete(recursive: true);
  });
  return directory;
}

void main() {
  setUp(DevOtpApi.debugReset);
  for (final deleted in [false, true]) {
    test(
      'cold confirmed exit preserves observations unless account deleted=$deleted',
      () async {
        final cookies = MemorySessionCookieStore();
        await cookies.writeAll({
          _base.host: {'AuthToken': _login(_first)},
        });
        final recovery = MemoryJsonStore(),
            cache = MemoryJsonStore(),
            durable = MemoryJsonStore();
        final backend = DevSessionHttpBackend();
        final old = _Host(
          cookies,
          recovery,
          cache,
          backend,
          playHistory: durable,
        );
        final identity = await old.activate();
        final now = DateTime.now();
        final day = DateTime.utc(
          now.year,
          now.month,
          now.day,
        ).toIso8601String().split('T').first;
        final observation = jsonEncode({
          day: {'runner': const Duration(minutes: 3).inMicroseconds},
        });
        await AccountJsonStore(
          cache,
          identity.id,
        ).write(AccountGamePlayHistory.storageKey, observation);
        await AccountJsonStore(
          durable,
          'other',
        ).write(AccountGamePlayHistory.storageKey, observation);
        old.web.fail = true;
        if (deleted) {
          final gateway = old.container.read(accountDeletionGatewayProvider)!;
          final challenge = await gateway.requestCode(
            AccountDeletionReason.privacy,
            AccountDeletionChannel.phone,
            'request_history_delete_0123456789',
            AccountDeletionRequest(),
          );
          await expectLater(
            gateway.confirm(
              challenge.id,
              DevAccountDeletionApi.code,
              'operation_history_delete_0123456789',
              AccountDeletionRequest(),
            ),
            throwsStateError,
          );
        } else {
          await expectLater(old.lifecycle.logout(), throwsStateError);
        }
        final record = (await old.receipts.load(_base))!;
        expect(record.accountDeleted, deleted);
        final requests = backend.requests;
        old.close();
        final fresh = _Host(
          cookies,
          recovery,
          cache,
          backend,
          playHistory: durable,
        );
        addTearDown(fresh.close);
        await fresh.container.read(startupSessionRecoveryProvider.future);
        expect(backend.requests, requests);
        expect(await fresh.receipts.load(_base), isNull);
        expect(
          await AccountJsonStore(
            cache,
            identity.id,
          ).read(AccountGamePlayHistory.storageKey),
          isNull,
        );
        expect(
          await AccountJsonStore(
            durable,
            identity.id,
          ).read(AccountGamePlayHistory.storageKey),
          deleted ? isNull : observation,
        );
        expect(
          await AccountJsonStore(
            durable,
            'other',
          ).read(AccountGamePlayHistory.storageKey),
          observation,
        );
      },
    );
  }
  test('camera cleanup is awaited before WebView/credential teardown and retried after an ACK', () async {
    final cookies = MemorySessionCookieStore();
    final token = _login(_first);
    await cookies.writeAll({
      _base.host: {'AuthToken': token},
    });
    final camera = _CameraCleanup()..fail = true;
    final host = _Host(
      cookies,
      MemoryJsonStore(),
      MemoryJsonStore(),
      DevSessionHttpBackend(),
      camera: camera,
    );
    addTearDown(host.close);
    await host.activate();
    final gateway = host.container.read(accountDeletionGatewayProvider)!;
    final challenge = await gateway.requestCode(
      AccountDeletionReason.privacy,
      AccountDeletionChannel.phone,
      'request_camera_cleanup_0123456789',
      AccountDeletionRequest(),
    );
    await expectLater(
      gateway.confirm(
        challenge.id,
        DevAccountDeletionApi.code,
        'operation_camera_cleanup_0123456789',
        AccountDeletionRequest(),
      ),
      throwsStateError,
    );
    expect(camera.calls, 1);
    expect(host.web.calls, 0);
    expect(host.container.read(sessionScopeProvider).userId, isNotNull);
    expect(
      host.container.read(accountDeletionCompletionProvider).status,
      DeletionCompletionStatus.cleanupFailed,
    );
    camera.fail = false;
    await host.container.read(accountDeletionCleanupRetryProvider)!();
    expect(camera.calls, 2);
    expect(host.web.calls, 1);
    expect(host.container.read(sessionScopeProvider).userId, isNull);
    expect(
      host.container.read(accountDeletionCompletionProvider).status,
      DeletionCompletionStatus.complete,
    );
  });

  test('delayed deletion response cannot tear down an independently adopted account', () async {
    final cookies = MemorySessionCookieStore();
    await cookies.writeAll({
      _base.host: {'AuthToken': _login(_first)},
    });
    final backend = DevSessionHttpBackend();
    final cache = MemoryJsonStore();
    final host = _Host(cookies, MemoryJsonStore(), cache, backend);
    addTearDown(host.close);
    await host.activate();
    final gateway = host.container.read(accountDeletionGatewayProvider)!;
    final challenge = await gateway.requestCode(
      AccountDeletionReason.privacy,
      AccountDeletionChannel.phone,
      'request_delayed_0123456789',
      AccountDeletionRequest(),
    );
    final arrived = Completer<void>(), release = Completer<void>();
    backend.afterResponse = (uri, response) async {
      if (uri.path.endsWith('/delete/confirm')) {
        arrived.complete();
        await release.future;
      }
    };
    final deleting = expectLater(
      gateway.confirm(
        challenge.id,
        DevAccountDeletionApi.code,
        'operation_delayed_0123456789',
        AccountDeletionRequest(),
      ),
      throwsA(isA<UnauthorizedFailure>()),
    );
    await arrived.future;
    final otherToken = _login(_second);
    final candidate = MemorySessionCookieStore();
    await candidate.writeAll({
      _base.host: {'AuthToken': otherToken},
    });
    await host.active.adoptDevelopmentSession(
      _base,
      candidate,
      canCommit: () => true,
    );
    final other = await HttpDevSessionClient(host.active, _base).current();
    await host.lifecycle.restore(other);
    final otherCache = AccountJsonStore(cache, other.id);
    await otherCache.write('game/en/keep', 'other verified account cache');
    release.complete();
    await deleting;
    expect(host.container.read(sessionScopeProvider).userId, other.id);
    expect(
      host.container.read(accountDeletionCompletionProvider).confirmed,
      isFalse,
    );
    expect(host.web.calls, 0);
    expect(
      await otherCache.read('game/en/keep'),
      'other verified account cache',
    );
    expect(await host.receipts.load(_base), isNull);
    expect(
      (await HttpDevSessionClient(host.active, _base).current()).id,
      other.id,
    );
  });

  test('deletion ACK adopts durable cleanup; WebView Retry sends no further delete or logout', () async {
    final root = await _ownedDirectory();
    final cookies = MemorySessionCookieStore();
    final token = _login(_first);
    await cookies.writeAll({
      _base.host: {'AuthToken': token},
    });
    final backend = DevSessionHttpBackend();
    var deleteRequests = 0, logoutRequests = 0;
    backend.beforeResponse = (_, uri) async {
      if (uri.path.endsWith('/delete/confirm')) deleteRequests++;
      if (uri.path.endsWith('/auth/logout')) logoutRequests++;
    };
    final durable = MemoryJsonStore();
    final host = _Host(
      cookies,
      MemoryJsonStore(),
      MemoryJsonStore(),
      backend,
      downloadDirectory: (id) => _downloadDirectory(root, id),
      playHistory: durable,
    );
    addTearDown(host.close);
    final user = await host.activate();
    await AccountJsonStore(
      durable,
      user.id,
    ).write(AccountGamePlayHistory.storageKey, '{}');
    await AccountJsonStore(
      durable,
      'other',
    ).write(AccountGamePlayHistory.storageKey, '{}');
    final archive = await _orphan(root, user.id);
    final gateway = host.container.read(accountDeletionGatewayProvider)!;
    final challenge = await gateway.requestCode(
      AccountDeletionReason.privacy,
      AccountDeletionChannel.phone,
      'request_root_delete_0123456789',
      AccountDeletionRequest(),
    );
    host.web.fail = true;
    await expectLater(
      gateway.confirm(
        challenge.id,
        DevAccountDeletionApi.code,
        'operation_root_delete_0123456789',
        AccountDeletionRequest(),
      ),
      throwsStateError,
    );
    expect(DevOtpApi.identityForSession(token), isNull);
    expect((await host.receipts.load(_base))!.userId, user.id);
    expect(
      host.container.read(accountDeletionCompletionProvider).status,
      DeletionCompletionStatus.cleanupFailed,
    );
    expect(host.container.read(sessionScopeProvider).userId, user.id);
    expect(deleteRequests, 1);
    expect(await archive.exists(), isTrue);
    expect(
      await AccountJsonStore(
        durable,
        user.id,
      ).read(AccountGamePlayHistory.storageKey),
      '{}',
    );
    host.web.fail = false;
    await host.container.read(accountDeletionCleanupRetryProvider)!();
    expect(await archive.exists(), isFalse);
    expect(
      await AccountJsonStore(
        durable,
        user.id,
      ).read(AccountGamePlayHistory.storageKey),
      isNull,
    );
    expect(
      await AccountJsonStore(
        durable,
        'other',
      ).read(AccountGamePlayHistory.storageKey),
      '{}',
    );
    expect(deleteRequests, 1);
    expect(logoutRequests, 0);
    expect(
      host.container.read(sessionControllerProvider),
      SessionStatus.signedOut,
    );
    expect(host.container.read(sessionScopeProvider).userId, isNull);
    expect(
      host.container.read(accountDeletionCompletionProvider).status,
      DeletionCompletionStatus.complete,
    );
    expect(await host.receipts.load(_base), isNull);
  });

  test('lost deletion ACK retains one operation; another operation cannot release its lock', () async {
    final cookies = MemorySessionCookieStore();
    final token = _login(_first);
    await cookies.writeAll({
      _base.host: {'AuthToken': token},
    });
    final backend = DevSessionHttpBackend();
    final host = _Host(cookies, MemoryJsonStore(), MemoryJsonStore(), backend);
    addTearDown(host.close);
    await host.activate();
    final gateway = host.container.read(accountDeletionGatewayProvider)!;
    final challenge = await gateway.requestCode(
      AccountDeletionReason.privacy,
      AccountDeletionChannel.phone,
      'request_lost_delete_0123456789',
      AccountDeletionRequest(),
    );
    var lost = false;
    backend.afterResponse = (uri, response) async {
      if (uri.path.endsWith('/delete/confirm') && !lost) {
        lost = true;
        throw const SocketException('Controlled lost response');
      }
    };
    const operation = 'operation_lost_delete_0123456789';
    await expectLater(
      gateway.confirm(
        challenge.id,
        DevAccountDeletionApi.code,
        operation,
        AccountDeletionRequest(),
      ),
      throwsA(isA<OfflineFailure>()),
    );
    expect(
      host.container.read(accountDeletionCompletionProvider).uncertain,
      isTrue,
    );
    expect(host.lifecycle.current, isFalse);
    await expectLater(
      gateway.confirm(
        challenge.id,
        DevAccountDeletionApi.code,
        'operation_other_delete_0123456789',
        AccountDeletionRequest(),
      ),
      throwsA(isA<AccountDeletionFailure>()),
    );
    expect(
      host.container.read(accountDeletionCompletionProvider).uncertain,
      isTrue,
    );
    await gateway.confirm(
      challenge.id,
      DevAccountDeletionApi.code,
      operation,
      AccountDeletionRequest(),
    );
    expect(
      host.container.read(accountDeletionCompletionProvider).status,
      DeletionCompletionStatus.complete,
    );
    expect(host.web.calls, 1);
  });

  for (final pushFailure in [false, true]) {
    test(
      'confirmed disk receipt reopens without auth replay; pushFailure=$pushFailure',
      () async {
        DevOtpApi.debugPendingReferences[_first] = {'unresolved-payment': true};
        if (pushFailure) DevOtpApi.debugPushUnbindFailures.add(_first);
        final root = await _ownedDirectory();
        final cookies = MemorySessionCookieStore();
        final token = _login(_first);
        await cookies.writeAll({
          _base.host: {'AuthToken': token},
        });
        final backend = DevSessionHttpBackend();
        final cache = MemoryJsonStore();
        final first = _Host(
          cookies,
          FileJsonStore(Future.value(root)),
          cache,
          backend,
        );
        final identity = await first.activate();
        final archive = await _orphan(root, identity.id);
        final otherArchive = await _orphan(root, 'other-user');
        final oldCache = AccountJsonStore(cache, identity.id);
        final otherCache = AccountJsonStore(cache, 'other-user');
        await oldCache.write('game/en/private', 'old-private-cache');
        await otherCache.write('game/en/private', 'other-private-cache');
        const avatarKey = AccountProfileMediaCache.avatarKey;
        const inviteKey = AccountProfileMediaCache.inviteKey;
        await oldCache.write(avatarKey, 'retired photo');
        await otherCache.write(avatarKey, 'other photo');
        await oldCache.write(inviteKey, 'retired invitation');
        await otherCache.write(inviteKey, 'other invitation');
        await first.container
            .read(pendingOperationJournalProvider)
            .reconcile(
              identity.id,
              pending: ['unresolved-payment'],
              resolved: [],
              suspend: false,
            );
        first.web.fail = true;
        await expectLater(first.lifecycle.logout(), throwsStateError);
        final record = (await first.receipts.load(_base))!;
        expect(record.userId, identity.id);
        expect(record.pushUnbound, !pushFailure);
        expect(record.encode(), isNot(contains(token)));
        expect(record.encode(), isNot(contains('AuthToken')));
        final requests = backend.requests;
        first.close();

        // New container, transport revision0 and actual newly opened file store.
        final second = _Host(
          cookies,
          FileJsonStore(Future.value(root)),
          cache,
          backend,
          downloadDirectory: (id) => _downloadDirectory(root, id),
        );
        addTearDown(second.close);
        await second.container.read(startupSessionRecoveryProvider.future);
        expect(backend.requests, requests);
        expect(second.web.calls, 1);
        expect(await second.receipts.load(_base), isNull);
        expect(await oldCache.read('game/en/private'), isNull);
        expect(await otherCache.read('game/en/private'), 'other-private-cache');
        expect(await oldCache.read(avatarKey), isNull);
        expect(await otherCache.read(avatarKey), 'other photo');
        expect(await oldCache.read(inviteKey), isNull);
        expect(await archive.exists(), isFalse);
        expect(await otherArchive.exists(), isTrue);
        expect(await otherCache.read(inviteKey), 'other invitation');
        final journal = second.container.read(pendingOperationJournalProvider);
        expect(await journal.references(identity.id), ['unresolved-payment']);
        expect(await journal.visible(identity.id), isEmpty);
        expect(
          await second.container
              .read(pushUnbindRetryProvider)
              .contains(identity.id),
          pushFailure,
        );
        expect(await cookies.readAll(), isEmpty);
        expect(
          second.container.read(sessionControllerProvider),
          SessionStatus.signedOut,
        );
        expect(second.container.read(sessionScopeProvider).userId, isNull);
      },
    );
  }

  test('corrupt startup receipt cannot clear credentials, cache or call the server', () async {
    final token = _login(_first);
    final cookies = MemorySessionCookieStore();
    await cookies.writeAll({
      _base.host: {'AuthToken': token},
    });
    final recovery = MemoryJsonStore(), cache = MemoryJsonStore();
    final backend = DevSessionHttpBackend();
    final host = _Host(cookies, recovery, cache, backend);
    addTearDown(host.close);
    await host.receipts.save(
      ConfirmedLogoutRecord(
        server: _base,
        userId: 'storage-parser-fixture',
        credentialFingerprint: await host.active.credentialFingerprint(),
        pushUnbound: true,
        pending: [],
        resolved: [],
      ),
    );
    final key = (await recovery.keys()).single;
    await recovery.write(key, '{"version":999}');
    await AccountJsonStore(
      cache,
      'storage-parser-fixture',
    ).write('game/en/private', 'keep');
    await expectLater(
      host.container.read(startupSessionRecoveryProvider.future),
      throwsFormatException,
    );
    expect(host.web.calls, 0);
    expect(backend.requests, 0);
    expect((await cookies.readAll())[_base.host]?['AuthToken'], token);
    expect(
      await AccountJsonStore(
        cache,
        'storage-parser-fixture',
      ).read('game/en/private'),
      'keep',
    );
    expect(await recovery.read(key), '{"version":999}');
  });

  test('confirmed logout retries archive cleanup and preserves the installer lease', () async {
    final root = await _ownedDirectory();
    final cookies = MemorySessionCookieStore();
    await cookies.writeAll({
      _base.host: {'AuthToken': _login(_first)},
    });
    final backend = DevSessionHttpBackend();
    var logouts = 0;
    backend.beforeResponse = (_, uri) async {
      if (uri.path.endsWith('/logout')) logouts++;
    };
    var fail = false;
    final host = _Host(
      cookies,
      MemoryJsonStore(),
      MemoryJsonStore(),
      backend,
      downloadDirectory: (id) async {
        if (fail) {
          throw const FileSystemException('Controlled archive read failure');
        }
        return _downloadDirectory(root, id);
      },
    );
    addTearDown(host.close);
    final identity = await host.activate();
    final archive = await _orphan(root, identity.id);
    final other = await _orphan(root, 'other-user');
    final installer = host.container.read(accountDownloadCacheProvider)!;
    final active = await installer.createArchive();
    await active.writeAsBytes([4, 5, 6]);
    addTearDown(() => installer.discard(active.path));
    fail = true;
    await expectLater(
      host.lifecycle.logout(),
      throwsA(isA<FileSystemException>()),
    );
    expect(await host.receipts.load(_base), isNotNull);
    expect(await archive.exists(), isTrue);
    fail = false;
    await host.lifecycle.logout();
    expect(logouts, 1);
    expect(await host.receipts.load(_base), isNull);
    expect(await archive.exists(), isFalse);
    expect(await other.exists(), isTrue);
    expect(await active.readAsBytes(), [4, 5, 6]);
    await installer.discard(active.path);
    expect(await active.exists(), isFalse);
  });

  test('startup stops archive retirement after same-user replacement credentials arrive', () async {
    final root = await _ownedDirectory();
    final cookies = MemorySessionCookieStore();
    await cookies.writeAll({
      _base.host: {'AuthToken': _login(_first)},
    });
    final backend = DevSessionHttpBackend();
    final recovery = MemoryJsonStore();
    final old = _Host(cookies, recovery, MemoryJsonStore(), backend);
    final identity = await old.activate();
    old.web.fail = true;
    await expectLater(old.lifecycle.logout(), throwsStateError);
    old.close();
    final entered = Completer<void>(), release = Completer<void>();
    final fresh = _Host(
      cookies,
      recovery,
      MemoryJsonStore(),
      backend,
      downloadDirectory: (id) async {
        expect(id, identity.id);
        entered.complete();
        await release.future;
        return _downloadDirectory(root, id);
      },
    );
    addTearDown(fresh.close);
    final replay = fresh.container.read(startupSessionRecoveryProvider.future);
    await entered.future;
    final newArchive = await _orphan(root, identity.id);
    final token = _login(_first);
    final replacement = MemorySessionCookieStore();
    await replacement.writeAll({
      _base.host: {'AuthToken': token},
    });
    expect(
      await fresh.active.adoptDevelopmentSession(
        _base,
        replacement,
        canCommit: () => true,
      ),
      isTrue,
    );
    release.complete();
    await replay;
    expect(await newArchive.exists(), isTrue);
    expect((await cookies.readAll())[_base.host]?['AuthToken'], token);
    expect(await fresh.receipts.load(_base), isNull);
  });

  test('new verified login to the same user keeps its fresh cache and active financial projection', () async {
    DevOtpApi.debugPendingReferences[_first] = {'old-payment': true};
    final cookies = MemorySessionCookieStore();
    await cookies.writeAll({
      _base.host: {'AuthToken': _login(_first)},
    });
    final recovery = MemoryJsonStore(), cache = MemoryJsonStore();
    final backend = DevSessionHttpBackend();
    final old = _Host(cookies, recovery, cache, backend);
    final identity = await old.activate();
    old.web.fail = true;
    await expectLater(old.lifecycle.logout(), throwsStateError);
    old.close();
    DevOtpApi.debugPendingReferences[_first] = {'new-payment': true};
    final newToken = _login(_first);
    await cookies.writeAll({
      _base.host: {'AuthToken': newToken},
    });
    final fresh = _Host(cookies, recovery, cache, backend);
    addTearDown(fresh.close);
    expect((await fresh.activate()).id, identity.id);
    final scope = fresh.container.read(sessionScopeProvider);
    final activeCache = AccountJsonStore(cache, identity.id);
    await activeCache.write('game/en/private', 'fresh-verified-cache');
    final requests = backend.requests;
    await fresh.container.read(startupSessionRecoveryProvider.future);
    expect(fresh.web.calls, 0);
    expect(backend.requests, requests);
    expect(await activeCache.read('game/en/private'), 'fresh-verified-cache');
    expect(
      await fresh.container
          .read(pendingOperationJournalProvider)
          .visible(identity.id),
      ['new-payment'],
    );
    expect((await cookies.readAll())[_base.host]?['AuthToken'], newToken);
    expect(fresh.container.read(sessionScopeProvider), scope);
    expect(
      fresh.container.read(sessionControllerProvider),
      SessionStatus.signedIn,
    );
    expect(await fresh.receipts.load(_base), isNull);
  });

  test('new same-user credentials adopted during cleanup preserve fresh unpublished data', () async {
    DevOtpApi.debugPendingReferences[_first] = {'old-payment': true};
    final cookies = MemorySessionCookieStore();
    await cookies.writeAll({
      _base.host: {'AuthToken': _login(_first)},
    });
    final recovery = MemoryJsonStore(), cache = MemoryJsonStore();
    final backend = DevSessionHttpBackend();
    final old = _Host(cookies, recovery, cache, backend);
    final identity = await old.activate();
    old.web.fail = true;
    await expectLater(old.lifecycle.logout(), throwsStateError);
    old.close();
    final fresh = _Host(cookies, recovery, cache, backend);
    addTearDown(fresh.close);
    final entered = Completer<void>(), release = Completer<void>();
    fresh.web.before = () async {
      entered.complete();
      await release.future;
    };
    final replay = fresh.container.read(startupSessionRecoveryProvider.future);
    await entered.future;
    DevOtpApi.debugPendingReferences[_first] = {'new-payment': true};
    final token = _login(_first);
    final candidate = MemorySessionCookieStore();
    await candidate.writeAll({
      _base.host: {'AuthToken': token},
    });
    final journal = fresh.container.read(pendingOperationJournalProvider);
    // Server-verified candidate data is prepared before scope publication.
    await journal.reconcile(
      identity.id,
      pending: ['new-payment'],
      resolved: ['old-payment'],
      suspend: false,
    );
    journal.activateVerified(identity.id);
    final activeCache = AccountJsonStore(cache, identity.id);
    await activeCache.write('game/en/private', 'fresh-unpublished-cache');
    expect(
      await fresh.active.adoptDevelopmentSession(
        _base,
        candidate,
        canCommit: () => true,
      ),
      isTrue,
    );
    release.complete();
    await replay;
    expect(
      await activeCache.read('game/en/private'),
      'fresh-unpublished-cache',
    );
    expect(await journal.visible(identity.id), ['new-payment']);
    expect((await cookies.readAll())[_base.host]?['AuthToken'], token);
    expect(fresh.container.read(sessionScopeProvider).userId, isNull);
    expect(await fresh.receipts.load(_base), isNull);
  });

  test('receipt write failure stops teardown; same-lifecycle Retry never logs out twice', () async {
    final cookies = MemorySessionCookieStore();
    await cookies.writeAll({
      _base.host: {'AuthToken': _login(_first)},
    });
    final recovery = _FaultStore(MemoryJsonStore())..failReceiptWrite = true;
    final backend = DevSessionHttpBackend();
    var logouts = 0;
    backend.beforeResponse = (_, uri) async {
      if (uri.path.endsWith('/logout')) logouts++;
    };
    final cache = MemoryJsonStore();
    final host = _Host(cookies, recovery, cache, backend);
    addTearDown(host.close);
    final identity = await host.activate();
    final avatarCache = AccountJsonStore(cache, identity.id);
    const avatarKey = AccountProfileMediaCache.avatarKey;
    const inviteKey = AccountProfileMediaCache.inviteKey;
    await avatarCache.write(avatarKey, 'confirmed photo');
    await avatarCache.write(inviteKey, 'confirmed invitation');
    await expectLater(host.lifecycle.logout(), throwsStateError);
    expect(logouts, 1);
    expect(host.web.calls, 0);
    expect(await host.receipts.load(_base), isNull);
    expect(await avatarCache.read(avatarKey), 'confirmed photo');
    expect(await avatarCache.read(inviteKey), 'confirmed invitation');
    recovery.failReceiptWrite = false;
    await host.lifecycle.logout();
    expect(await avatarCache.read(avatarKey), isNull);
    expect(await avatarCache.read(inviteKey), isNull);
    expect(logouts, 1);
    expect(host.web.calls, 1);
    expect(
      host.container.read(sessionControllerProvider),
      SessionStatus.signedOut,
    );
  });

  test(
    'receipt removal failure after clear remains locally retryable',
    () async {
      final cookies = MemorySessionCookieStore();
      await cookies.writeAll({
        _base.host: {'AuthToken': _login(_first)},
      });
      final recovery = _FaultStore(MemoryJsonStore())..failReceiptDelete = true;
      final backend = DevSessionHttpBackend();
      var logouts = 0;
      backend.beforeResponse = (_, uri) async {
        if (uri.path.endsWith('/logout')) logouts++;
      };
      final host = _Host(cookies, recovery, MemoryJsonStore(), backend);
      addTearDown(host.close);
      await host.activate();
      await expectLater(host.lifecycle.logout(), throwsStateError);
      expect(await cookies.readAll(), isEmpty);
      expect(await host.receipts.load(_base), isNotNull);
      recovery.failReceiptDelete = false;
      await host.lifecycle.logout();
      expect(logouts, 1);
      expect(await host.receipts.load(_base), isNull);
      expect(
        host.container.read(sessionControllerProvider),
        SessionStatus.signedOut,
      );
    },
  );

  for (final newerDuringCleanup in [false, true]) {
    test(
      'restart preserves newer credentials; duringCleanup=$newerDuringCleanup',
      () async {
        final cookies = MemorySessionCookieStore();
        await cookies.writeAll({
          _base.host: {'AuthToken': _login(_first)},
        });
        final recovery = MemoryJsonStore(), cache = MemoryJsonStore();
        final backend = DevSessionHttpBackend();
        final old = _Host(cookies, recovery, cache, backend);
        await old.activate();
        old.web.fail = true;
        await expectLater(old.lifecycle.logout(), throwsStateError);
        old.close();
        final replacementToken = _login(_second);
        final replacement = MemorySessionCookieStore();
        await replacement.writeAll({
          _base.host: {'AuthToken': replacementToken},
        });
        if (!newerDuringCleanup) {
          await cookies.writeAll(await replacement.readAll());
        }
        final fresh = _Host(cookies, recovery, cache, backend);
        addTearDown(fresh.close);
        final entered = Completer<void>(), release = Completer<void>();
        if (newerDuringCleanup) {
          fresh.web.before = () async {
            entered.complete();
            await release.future;
          };
        }
        final requests = backend.requests;
        final completed = expectLater(
          fresh.container.read(startupSessionRecoveryProvider.future),
          completes,
        );
        if (newerDuringCleanup) {
          await entered.future;
          expect(
            await fresh.active.adoptDevelopmentSession(
              _base,
              replacement,
              canCommit: () => true,
            ),
            isTrue,
          );
          release.complete();
        }
        await completed;
        expect(backend.requests, requests);
        expect(
          (await cookies.readAll())[_base.host]?['AuthToken'],
          replacementToken,
        );
        expect(await fresh.receipts.load(_base), isNull);
        expect(fresh.web.calls, newerDuringCleanup ? 1 : 0);
        expect(
          fresh.container.read(sessionControllerProvider),
          SessionStatus.signedOut,
        );
        expect(fresh.container.read(sessionScopeProvider).userId, isNull);
        expect(
          (await HttpDevSessionClient(fresh.active, _base).current()).contact,
          _second,
        );
      },
    );
  }

  test(
    'strict record parsing and write-once retries reject conflicting metadata',
    () async {
      final memory = MemoryJsonStore();
      final store = ConfirmedLogoutStore(memory);
      ConfirmedLogoutRecord record(String user) => ConfirmedLogoutRecord(
        server: _base,
        userId: user,
        credentialFingerprint: IoJsonTransport.emptyCredentialFingerprint,
        pushUnbound: false,
        pending: ['payment'],
        resolved: [],
      );
      await store.save(record('first'));
      await store.save(record('first'));
      await expectLater(store.save(record('other')), throwsStateError);
      expect((await store.load(_base))!.userId, 'first');
      final key = (await memory.keys()).single;
      await memory.write(key, '{"version":999}');
      await expectLater(store.load(_base), throwsFormatException);
      await expectLater(store.remove(record('first')), throwsFormatException);
      expect(await memory.read(key), '{"version":999}');
    },
  );
}
