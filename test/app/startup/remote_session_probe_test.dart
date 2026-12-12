import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/auth_bindings.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/platform/transports.dart';
import 'package:mygame_p2e/app/platform/users_api_provider.dart';
import 'package:mygame_p2e/app/startup/remote_session_probe.dart';
import 'package:mygame_p2e/app/startup/session_recovery.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';
import 'package:mygame_p2e/shared/session/session.dart';

const _config = AppConfig(
  environment: AppEnvironment.stage,
  remoteApiBase: 'https://player.example/api/persons',
  remoteApiOrigin: 'https://player.example',
);
final _bind = UsersApiBind(_config.remoteApiBase, _config.remoteApiOrigin);

final class _Me implements JsonHttpTransport {
  _Me(this.reply);
  final Future<JsonHttpResponse> Function() reply;
  int calls = 0;
  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) {
    expect(uri.path, '/api/persons/general/auth/Me');
    calls++;
    return reply();
  }
}

ProviderContainer _container(_Me me) {
  final transport = IoJsonTransport(cookies: MemorySessionCookieStore());
  final container = ProviderContainer(
    overrides: [
      ...authBindings(_config),
      jsonHttpTransportProvider.overrideWithValue(transport),
      usersApiClientProvider.overrideWith(
        (ref, bind) => UsersApiClient(
          base: Uri.parse(bind.base),
          origin: bind.origin,
          transport: me,
        ),
      ),
    ],
  );
  addTearDown(() {
    container.dispose();
    transport.close();
  });
  return container;
}

void main() {
  test(
    'the startup gate waits for Me and a player restores signedIn',
    () async {
      final me = _Me(
        () async => const JsonHttpResponse(
          status: 200,
          body: '{"status":200,"data":{"id":7,"userType":4,"fullName":"Nova"}}',
        ),
      );
      final container = _container(me);
      expect(
        container.read(sessionControllerProvider),
        SessionStatus.signedOut,
      );
      await container.read(startupSessionRecoveryProvider.future);
      expect(me.calls, 1);
      expect(container.read(sessionControllerProvider), SessionStatus.signedIn);
    },
  );

  test('a 401 leaves the player signed out and the gate still opens', () async {
    final me = _Me(
      () async => const JsonHttpResponse(
        status: 401,
        body: '{"status":401,"errorCode":"SESSION_INVALID"}',
      ),
    );
    final container = _container(me);
    await container.read(startupSessionRecoveryProvider.future);
    expect(container.read(sessionControllerProvider), SessionStatus.signedOut);
  });

  test(
    'a network failure leaves the player signed out, never an error',
    () async {
      final me = _Me(() async => throw const OfflineFailure());
      final container = _container(me);
      await container.read(startupSessionRecoveryProvider.future);
      expect(
        container.read(sessionControllerProvider),
        SessionStatus.signedOut,
      );
    },
  );

  test('one probe per run: the widget and the gate share the answer', () async {
    final me = _Me(
      () async => const JsonHttpResponse(status: 401, body: '{"status":401}'),
    );
    final container = _container(me);
    await container.read(startupSessionRecoveryProvider.future);
    await container.read(remoteSessionProbeProvider(_bind).future);
    expect(me.calls, 1);
  });
}
