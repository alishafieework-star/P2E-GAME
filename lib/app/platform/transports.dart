import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../shared/session/session.dart';
import '../app.dart' show appLocaleProvider;
import 'dev_otp_transport.dart';
import 'first_run_cookie_store.dart';
import 'json_http_transport.dart';
import 'session_transport.dart';
import 'session_transport_factory.dart';
import 'secure_session_cookie_store.dart';
import 'session_cookie_store.dart';

part 'transports.g.dart';

/// Long-lived HTTP clients for the composition root. Repository providers
/// rebuild freely; a fresh client per rebuild would abandon its keep-alive
/// sockets, so the transports outlive them and close on container teardown.
/// D-154: one store for the process. Tests override this with memory.
///
/// D-461: the secure store sits behind a first-run purge, because the iOS
/// Keychain outlives an uninstall and would bring back the previous session.
final sessionCookieStoreProvider = Provider<SessionCookieStore>(
  (ref) => FirstRunPurgingCookieStore(
    const SecureSessionCookieStore(),
    const SharedPreferencesInstallMarker(),
  ),
);

@Riverpod(keepAlive: true)
SessionTransport jsonHttpTransport(Ref ref) {
  final transport = createSessionTransport(
    cookies: () => ref.watch(sessionCookieStoreProvider),
    onUnauthorized: () {
      ref
          .read(sessionControllerProvider.notifier)
          .update(SessionStatus.expired);
    },
    // R14: every request carries the current app language.
    acceptLanguage: () => ref.read(appLocaleProvider).toLanguageTag(),
  );
  ref.onDispose(transport.close);
  return transport;
}

@Riverpod(keepAlive: true)
IoDevOtpTransport devOtpTransport(Ref ref) {
  final transport = IoDevOtpTransport.shared(
    ref.watch(jsonHttpTransportProvider),
  );
  ref.onDispose(transport.close);
  return transport;
}

/// Development account tools (fake backend only) need the native cookie jar.
/// The browser transport has none, so those tools do not exist on the web.
final devIoTransportProvider = Provider<IoJsonTransport>((ref) {
  final transport = ref.watch(jsonHttpTransportProvider);
  if (transport is! IoJsonTransport) {
    throw StateError('Development account tools need the native transport.');
  }
  return transport;
});
