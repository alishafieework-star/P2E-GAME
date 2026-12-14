import 'package:http/browser_client.dart';

import 'browser_json_transport.dart';
import 'session_cookie_store.dart';
import 'session_transport.dart';

/// The browser owns the cookies; the store argument is ignored (P8, D-470).
SessionTransport createSessionTransport({
  required SessionCookieStore Function() cookies,
  void Function()? onUnauthorized,
  String? Function()? acceptLanguage,
}) => BrowserJsonTransport(
  client: BrowserClient()..withCredentials = true,
  onUnauthorized: onUnauthorized,
  acceptLanguage: acceptLanguage,
);
