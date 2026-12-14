// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/errors/app_failure.dart';
import '../../shared/backend/json_transport.dart';
import 'session_transport.dart';

/// P8 / D-470: the PWA transport. The browser owns the HttpOnly session
/// cookies and sends them with `credentials: include` on a same-origin base,
/// so Dart never reads, stores or attaches a token. The browser also sets
/// `Origin` itself, so that header (and `Cookie`) is never forwarded from
/// here. Only a `SESSION_INVALID` 401 ends the session (S-TOK-09).
///
/// The [client] must send credentials (`BrowserClient()..withCredentials`).
final class BrowserJsonTransport implements SessionTransport {
  BrowserJsonTransport({
    required http.Client client,
    this.onUnauthorized,
    this.acceptLanguage,
  }) : _client = client;

  final http.Client _client;
  final void Function()? onUnauthorized;

  /// R14: the app language, sent once here for every request.
  final String? Function()? acceptLanguage;
  int _revision = 0;
  bool _closed = false;

  @override
  Future<void> get ready => Future.value();

  @override
  int get sessionRevision => _revision;

  /// There is no local credential: the browser clears its own cookie from the
  /// server's `Set-Cookie`. This only fences stale work.
  @override
  Future<void> clearSession() async {
    _revision++;
  }

  @override
  void close() {
    _closed = true;
    _client.close();
  }

  static const _forbidden = {'origin', 'cookie', 'host', 'content-length'};

  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) async {
    if (_closed) throw const UnauthorizedFailure();
    final revision = _revision;
    final abort = Completer<void>();
    final request = http.AbortableRequest(
      method == JsonMethod.post ? 'POST' : 'GET',
      uri,
      abortTrigger: abort.future,
    );
    headers.forEach((name, value) {
      if (!_forbidden.contains(name.toLowerCase())) {
        request.headers[name] = value;
      }
    });
    final language = acceptLanguage?.call();
    if (language != null && !hasAcceptLanguage(headers)) {
      request.headers['accept-language'] = language;
    }
    if (body != null && method == JsonMethod.post) {
      request.headers['content-type'] = 'application/json; charset=utf-8';
      request.body = body is String ? body : jsonEncode(body);
    }
    void cancel() {
      if (!abort.isCompleted) abort.complete();
    }

    attachAbort?.call(cancel);
    try {
      final response = await (() async {
        return http.Response.fromStream(await _client.send(request));
      })().timeout(timeout ?? const Duration(seconds: 8));
      if (revision != _revision) throw const UnauthorizedFailure();
      if (response.statusCode == 401 && _endsSession(response.body)) {
        _revision++;
        onUnauthorized?.call();
      }
      return JsonHttpResponse(
        status: response.statusCode,
        body: utf8.decode(response.bodyBytes, allowMalformed: true),
        headers: {
          for (final name in ['etag', 'content-language', 'retry-after'])
            name: ?response.headers[name],
        },
      );
    } on TimeoutException {
      cancel();
      throw const TimeoutFailure();
    } on AppFailure {
      rethrow;
    } on http.RequestAbortedException {
      throw const UnauthorizedFailure();
    } on http.ClientException {
      // The browser hides why (offline, blocked, TLS): treat it as offline.
      if (revision != _revision) throw const UnauthorizedFailure();
      throw const OfflineFailure();
    }
  }

  static bool _endsSession(String body) {
    try {
      final decoded = jsonDecode(body);
      return decoded is Map && decoded['errorCode'] == 'SESSION_INVALID';
    } on FormatException {
      return false;
    }
  }
}
