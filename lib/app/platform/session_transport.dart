import '../../shared/backend/json_transport.dart';

/// The product HTTP boundary plus the session controls the composition root
/// needs. The native implementation keeps its own cookie jar; the browser
/// implementation lets the browser own the HttpOnly cookies (P8, D-470).
abstract interface class SessionTransport implements JsonHttpTransport {
  /// Completes after any durable session has been restored.
  Future<void> get ready;

  /// Bumps whenever the session is cleared or replaced; a stale-work guard,
  /// never authentication proof.
  int get sessionRevision;

  /// Forgets the local session state. The server still ends the session.
  Future<void> clearSession();

  void close();
}
