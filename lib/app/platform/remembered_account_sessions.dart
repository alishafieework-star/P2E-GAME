import '../../features/auth/auth_session_data.dart';
import 'session_cookie_store.dart';

/// Private composition-root credential cache. No feature receives this record.
/// Its server identity is display metadata; selecting it still requires a live
/// server validity check. Durable storage is a separate platform adapter.
final class RememberedAccountSession {
  RememberedAccountSession({
    required this.identity,
    required Map<String, Map<String, String>> cookies,
  }) : cookies = Map.unmodifiable({
         for (final host in cookies.entries)
           host.key: Map<String, String>.unmodifiable({
             for (final name in sessionCookieNames)
               if (host.value[name] != null) name: host.value[name]!,
           }),
       });
  final DevSessionIdentity identity;
  final Map<String, Map<String, String>> cookies;
}

abstract interface class RememberedAccountSessionStore {
  Future<List<RememberedAccountSession>> read();
  Future<void> remember(RememberedAccountSession session);
  Future<void> forget(String id);
}

/// Process-local development/test adapter, matching the existing fake session
/// cookie lifetime. Do not claim persistence across application restarts.
final class MemoryRememberedAccountSessionStore
    implements RememberedAccountSessionStore {
  final _sessions = <String, RememberedAccountSession>{};
  @override
  Future<List<RememberedAccountSession>> read() async =>
      List.unmodifiable(_sessions.values);
  @override
  Future<void> remember(RememberedAccountSession session) async =>
      _sessions[session.identity.id] = session;
  @override
  Future<void> forget(String id) async => _sessions.remove(id);
}
