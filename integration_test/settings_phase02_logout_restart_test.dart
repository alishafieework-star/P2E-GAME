import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/auth_bindings.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/home_bindings.dart';
import 'package:mygame_p2e/app/lifecycle/dev_session_lifecycle.dart';
import 'package:mygame_p2e/app/platform/confirmed_logout_store.dart';
import 'package:mygame_p2e/app/platform/account_download_cache.dart';
import 'package:mygame_p2e/app/platform/game_details_store.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/platform/session_recovery_store.dart';
import 'package:mygame_p2e/app/platform/transports.dart';
import 'package:mygame_p2e/app/platform/webview_data_cleanup.dart';
import 'package:mygame_p2e/app/router/app_router.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/core/storage/account_json_store.dart';
import 'package:mygame_p2e/core/storage/file_json_store.dart';
import 'package:mygame_p2e/features/auth/auth.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/preferences/device_preferences.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:path_provider/path_provider.dart';

/// Controlled local failure only. D-307 separately verifies the real native
/// WebView adapter; this fixture must not clear unrelated browser data.
class _Cleanup implements WebViewDataCleanup {
  int calls = 0;
  bool fail = true;
  @override
  Future<void> clear() async {
    calls++;
    if (fail) throw StateError('Controlled restart cleanup failure');
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('confirmed logout resumes after an observed Android process kill', (
    tester,
  ) async {
    const run = String.fromEnvironment('SETTINGS_LOGOUT_RESTART_RUN');
    const verifyArchives = bool.fromEnvironment(
      'SETTINGS_LOGOUT_ARCHIVE_PROBE',
    );
    expect(RegExp(r'^[a-f0-9]{32}$').hasMatch(run), isTrue);
    final support = await getApplicationSupportDirectory();
    final root = Directory('${support.path}/settings-logout-restart-$run');
    final metadata = File('${root.path}/checkpoint.json');
    Future<Directory> downloads(String user) async =>
        Directory('${root.path}/downloads/$user');
    Future<File> archive(String user) async {
      final folder = await downloads(user);
      return File('${folder.path}/transfer-interrupted/game.apk');
    }

    final after = await metadata.exists();
    if (!after) {
      expect(await root.exists(), isFalse);
      await root.create();
    }
    final recovery = FileJsonStore(
      Future.value(Directory('${root.path}/recovery')),
    );
    final cache = FileJsonStore(Future.value(Directory('${root.path}/cache')));
    final cookies = MemorySessionCookieStore();
    final transport = IoJsonTransport(cookies: cookies);
    addTearDown(transport.close);
    final cleanup = _Cleanup();
    var requests = 0, logoutRequests = 0;
    late final Uri base;
    late final String user;
    late final Map<String, dynamic> checkpoint;
    DevOtpApi.debugReset();
    final server = await HttpServer.bind(
      InternetAddress.loopbackIPv4,
      after
          ? (jsonDecode(await metadata.readAsString()) as Map)['port'] as int
          : 0,
    );
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      requests++;
      if (after) {
        request.response.statusCode = HttpStatus.serviceUnavailable;
        await request.response.close();
        return;
      }
      if (request.uri.path.endsWith('/logout')) logoutRequests++;
      final token = request.cookies
          .where((cookie) => cookie.name == 'AuthToken')
          .firstOrNull
          ?.value;
      final response = DevOtpApi.handle(
        OtpApiRequest(
          method: request.method,
          path: request.uri.path,
          body: await utf8.decoder.bind(request).join(),
          authToken: token,
        ),
      );
      request.response.statusCode = response.status;
      request.response.headers.contentType = ContentType.json;
      response.headers.forEach(request.response.headers.set);
      request.response.write(response.body);
      await request.response.close();
    });
    base = Uri.parse('http://127.0.0.1:${server.port}/');
    final config = AppConfig(
      environment: AppEnvironment.dev,
      fakeApiBase: base.toString(),
    );
    final overrides = [
      ...authBindings(config),
      ...homeBindings(config),
      sessionCookieStoreProvider.overrideWithValue(cookies),
      jsonHttpTransportProvider.overrideWithValue(transport),
      sessionRecoveryStoreProvider.overrideWithValue(recovery),
      gameDetailsCacheStoreProvider.overrideWithValue(cache),
      if (verifyArchives)
        accountDownloadDirectoryProvider.overrideWithValue(downloads),
      webViewDataCleanupProvider.overrideWithValue(cleanup),
      devicePreferencesRepositoryProvider.overrideWithValue(
        EphemeralDevicePreferences()..value = const DevicePreferences(),
      ),
    ];
    final container = ProviderContainer(
      overrides: {for (final override in overrides) override.origin: override}
          .values
          .toList(),
    );
    addTearDown(container.dispose);
    final receipts = container.read(confirmedLogoutStoreProvider);
    final journal = container.read(pendingOperationJournalProvider);
    final lifecycle = container.read(devSessionLifecycleProvider(base));
    if (!after) {
      const phone = '+989110001111';
      DevOtpApi.debugPendingReferences[phone] = {'restart-payment': true};
      DevOtpApi.debugPushUnbindFailures.add(phone);
      expect(
        (await transport.send(
          uri: base.resolve('auth/phone/password'),
          method: JsonMethod.post,
          body: {'phone': phone, 'password': DevOtpApi.phonePassword},
          timeout: const Duration(seconds: 30),
        )).status,
        200,
      );
      final identity = await HttpDevSessionClient(transport, base).current();
      user = identity.id;
      container
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.signedIn);
      await lifecycle.restore(identity);
      await AccountJsonStore(
        cache,
        user,
      ).write('game/en/private', 'old-private');
      await AccountJsonStore(
        cache,
        'other-fixture',
      ).write('game/en/private', 'other-private');
      if (verifyArchives) {
        for (final owner in [user, 'other-fixture']) {
          final file = await archive(owner);
          await file.parent.create(recursive: true);
          await file.writeAsBytes([1, 2, 3], flush: true);
        }
      }
      await expectLater(lifecycle.logout(), throwsStateError);
      expect(logoutRequests, 1);
      final record = (await receipts.load(base))!;
      expect(record.userId, user);
      expect(record.pending, ['restart-payment']);
      expect(record.pushUnbound, isFalse);
      expect(cleanup.calls, 1);
      expect(
        await AccountJsonStore(cache, user).read('game/en/private'),
        'old-private',
      );
      checkpoint = {
        'run': run,
        'port': server.port,
        'user': user,
        'originalPid': pid,
        'logoutRequests': logoutRequests,
        'requestCount': requests,
        'receiptWrittenByActualLogout': true,
        if (verifyArchives)
          'archivePresentBeforeKill': await (await archive(user)).exists(),
      };
      await metadata.writeAsString(jsonEncode(checkpoint), flush: true);
      debugPrint('LOGOUT_RESTART_CHECKPOINT_$run:${jsonEncode(checkpoint)}');
      // The host must kill this process. This checkpoint is not a passing test.
      final deadline = DateTime.now().add(const Duration(minutes: 2));
      while (DateTime.now().isBefore(deadline)) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      fail('Expected host-observed process termination did not occur');
    }

    checkpoint = Map<String, dynamic>.from(
      jsonDecode(await metadata.readAsString()) as Map,
    );
    expect(checkpoint['run'], run);
    expect(checkpoint['originalPid'], isNot(pid));
    expect(checkpoint['receiptWrittenByActualLogout'], isTrue);
    user = checkpoint['user'] as String;
    expect(await receipts.load(base), isNotNull);
    expect(await cookies.readAll(), isEmpty);
    expect(transport.sessionRevision, 0);
    expect(container.read(sessionScopeProvider).userId, isNull);
    expect(container.read(sessionControllerProvider), SessionStatus.signedOut);
    final capture = GlobalKey();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: RepaintBoundary(key: capture, child: const P2EApp()),
      ),
    );
    addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
    Future<void> until(bool Function() predicate) async {
      final deadline = DateTime.now().add(const Duration(seconds: 35));
      while (!predicate() && DateTime.now().isBefore(deadline)) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(
        predicate(),
        isTrue,
        reason:
            'startup=${container.read(startupControllerProvider).name}; cleanupCalls=${cleanup.calls}; recoveryRequests=$requests',
      );
    }

    await until(
      () =>
          container.read(startupControllerProvider) ==
          StartupState.recoveryFailure,
    );
    expect(cleanup.calls, 1);
    expect(await receipts.load(base), isNotNull);
    expect(
      await AccountJsonStore(cache, user).read('game/en/private'),
      'old-private',
    );
    expect(find.byType(AuthEntryScreen), findsNothing);
    expect(
      find.byKey(const ValueKey('startup.logout-recovery.failure')),
      findsOneWidget,
    );
    expect(requests, 0);
    await tester.pumpAndSettle();
    final boundary =
        capture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1);
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
    image.dispose();
    await File('${root.path}/startup-retry.png').writeAsBytes(
      bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      flush: true,
    );
    cleanup.fail = false;
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is AppButton &&
            widget.elementId == 'startup.logout-recovery.error.retry',
      ),
    );
    await until(
      () =>
          container.read(startupControllerProvider) == StartupState.onboarding,
    );
    // Onboarding deliberately repeats its wall motion. Await its route render
    // with bounded pumps; it must not settle or change motion for this test.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(cleanup.calls, 2);
    expect(await receipts.load(base), isNull);
    expect(await AccountJsonStore(cache, user).read('game/en/private'), isNull);
    if (verifyArchives) {
      expect(await (await archive(user)).exists(), isFalse);
      expect(await (await archive('other-fixture')).readAsBytes(), [1, 2, 3]);
    }
    expect(
      await AccountJsonStore(cache, 'other-fixture').read('game/en/private'),
      'other-private',
    );
    expect(await journal.references(user), ['restart-payment']);
    expect(await journal.visible(user), isEmpty);
    expect(
      await container.read(pushUnbindRetryProvider).contains(user),
      isTrue,
    );
    expect(await cookies.readAll(), isEmpty);
    expect(container.read(sessionScopeProvider).userId, isNull);
    expect(container.read(sessionControllerProvider), SessionStatus.signedOut);
    expect(requests, 0);
    expect(
      container.read(appRouterProvider).state.uri.path,
      '/entry/onboarding',
    );
    final result = {
      'run': run,
      'originalPid': checkpoint['originalPid'],
      'newPid': pid,
      'receiptWrittenByActualHttpLogout': true,
      'priorLogoutRequests': checkpoint['logoutRequests'],
      'recoveryRequests': requests,
      'freshProcessAndFiles': true,
      'actualStartupFailureAndRetry': true,
      'oldCacheRemoved': true,
      'otherAccountCachePreserved': true,
      if (verifyArchives) 'oldArchiveRemoved': true,
      if (verifyArchives) 'otherArchivePreserved': true,
      'pendingReferencePreservedAndHidden': true,
      'pushRetryPreserved': true,
      'receiptRemovedAfterSuccess': true,
      'guestPreserved': true,
      'realNativeWebViewCleanupClaimed': false,
      'productionCookiePersistenceClaimed': false,
      'iosVerified': false,
    };
    debugPrint('LOGOUT_RESTART_RESULT_$run:${jsonEncode(result)}');
  });
}
