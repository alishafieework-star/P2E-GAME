import 'json_http_transport.dart';
import 'session_cookie_store.dart';
import 'session_transport.dart';

/// Native: one cookie jar backed by the secure store (D-154, D-461).
SessionTransport createSessionTransport({
  required SessionCookieStore Function() cookies,
  void Function()? onUnauthorized,
  String? Function()? acceptLanguage,
}) => IoJsonTransport(
  cookies: cookies(),
  // A session cookie (remember off) never reaches the store (S-TOK-08).
  persistSessionCookies: false,
  onUnauthorized: onUnauthorized,
  acceptLanguage: acceptLanguage,
);
