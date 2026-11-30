import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'json_http_transport.dart';
import 'session_cookie_store.dart';

typedef IsolatedSessionTransport = IoJsonTransport Function(
  SessionCookieStore cookies,
);
final isolatedSessionTransportProvider = Provider<IsolatedSessionTransport>(
  (_) =>
      (cookies) => IoJsonTransport(cookies: cookies),
);
