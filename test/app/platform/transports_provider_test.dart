import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/first_run_cookie_store.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/transports.dart';
import 'package:mygame_p2e/shared/session/session.dart';

void main() {
  test('the product transport keeps session cookies out of the store', () {
    final container = ProviderContainer(
      overrides: [
        sessionCookieStoreProvider.overrideWithValue(
          MemorySessionCookieStore(),
        ),
      ],
    );
    addTearDown(container.dispose);
    expect(
      (container.read(
        jsonHttpTransportProvider,
      ) as IoJsonTransport).persistSessionCookies,
      isFalse,
    );
  });

  test('the default store is the secure store behind a first-run purge', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(
      container.read(sessionCookieStoreProvider),
      isA<FirstRunPurgingCookieStore>(),
    );
  });

  test('a 401 expiry reaches the session controller', () {
    final container = ProviderContainer(
      overrides: [
        sessionCookieStoreProvider.overrideWithValue(
          MemorySessionCookieStore(),
        ),
      ],
    );
    addTearDown(container.dispose);
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedIn);
    (container.read(jsonHttpTransportProvider) as IoJsonTransport)
        .onUnauthorized
        ?.call();
    expect(container.read(sessionControllerProvider), SessionStatus.expired);
  });
}
