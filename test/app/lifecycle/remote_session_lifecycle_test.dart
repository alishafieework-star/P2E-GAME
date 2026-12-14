import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/lifecycle/remote_session_lifecycle.dart';
import 'package:mygame_p2e/app/platform/game_details_store.dart';
import 'package:mygame_p2e/app/platform/session_transport.dart';
import 'package:mygame_p2e/app/platform/transports.dart';
import 'package:mygame_p2e/app/platform/webview_data_cleanup.dart';
import 'package:mygame_p2e/core/storage/memory_json_store.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';

final class _Transport implements SessionTransport {
  int revision = 0;
  final asked = <String>[];

  @override
  Future<void> get ready => Future.value();

  @override
  int get sessionRevision => revision;

  @override
  Future<void> clearSession() async => revision++;

  @override
  void close() {}

  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) async {
    asked.add(uri.path);
    return const JsonHttpResponse(
      status: 200,
      body: '{"status":200,"data":{"id":42,"userType":4,"fullName":"P"}}',
    );
  }
}

final class _Cleanup implements WebViewDataCleanup {
  int calls = 0;

  @override
  Future<void> clear() async => calls++;
}

void main() {
  testWidgets('signing in scopes the account; signing out wipes it', (
    tester,
  ) async {
    final store = MemoryJsonStore();
    final transport = _Transport();
    final cleanup = _Cleanup();
    final container = ProviderContainer(
      overrides: [
        jsonHttpTransportProvider.overrideWithValue(transport),
        webViewDataCleanupProvider.overrideWithValue(cleanup),
        gameDetailsCacheStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const RemoteSessionLifecycle(
          config: AppConfig(
            environment: AppEnvironment.stage,
            fakeApiBase: 'http://127.0.0.1:8787',
            fakeMediaBase: 'http://127.0.0.1:8788',
            backendMode: BackendMode.remote,
            remoteApiBase: 'https://x.test/api/persons',
          ),
          child: SizedBox(),
        ),
      ),
    );
    expect(container.read(sessionScopeProvider).userId, isNull);
    // Welcome Back's placeholder must never overwrite the server avatar.
    container
        .read(profileSelectionProvider.notifier)
        .apply(const Profile(displayName: 'p'));

    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    await tester.pumpAndSettle();
    expect(container.read(sessionScopeProvider).userId, '42');

    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.expired);
    await tester.pumpAndSettle();
    expect(container.read(sessionScopeProvider).userId, isNull);
    expect(cleanup.calls, 1);
    expect(
      transport.asked,
      isNot(contains('/api/persons/player/profile/SelectAvatar')),
    );
  });
}
