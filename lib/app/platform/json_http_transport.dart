import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import '../../core/diagnostics/app_logger.dart';
import '../../core/errors/app_failure.dart';
import '../../shared/backend/json_transport.dart';
import 'session_transport.dart';
import 'session_cookie_store.dart';

/// Development and product JSON GET/POST. Failures stay frontend types (D-122).
///
/// D-154: one client keeps a host-only jar for `AuthToken`, `AuthRemember`
/// and `PlayerPreAuth`. After every response those cookies are written to
/// [cookies]. [ready] finishes restoring them before the first request.
/// [clearSession] drops the jar and the store. A 401 on a request that sent
/// `AuthToken` does the same and calls [onUnauthorized]. Bodies, `Cookie`
/// and token values are not logged.
final class IoJsonTransport implements SessionTransport {
  IoJsonTransport({
    HttpClient? client,
    HttpClient Function()? clientFactory,
    this._cookies,
    this.onUnauthorized,
    AppLogger? logger,
    this.persistSessionCookies = true,
    DateTime Function()? clock,
    this.acceptLanguage,
  }) : _clientFactory = clientFactory ?? HttpClient.new,
       _client = client ?? (clientFactory ?? HttpClient.new)(),
       _logger = logger ?? AppLogger(),
       _clock = clock ?? DateTime.now {
    _ready = _restore();
  }

  HttpClient _client;
  final HttpClient Function() _clientFactory;
  final SessionCookieStore? _cookies;
  final void Function()? onUnauthorized;

  /// R14: the app language, sent once here for every request.
  final String? Function()? acceptLanguage;
  final AppLogger _logger;
  final DateTime Function() _clock;

  /// D-461 (S-TOK-08): when false, a cookie without `Max-Age` or `Expires`
  /// (a session cookie, `remember` off) lives in memory only and is never
  /// written to the store. The product provider turns this off; development
  /// and test transports keep the older "persist everything" behaviour.
  final bool persistSessionCookies;
  final Map<String, Map<String, String>> _jar = {};

  /// Expiry (epoch seconds) of the persisted cookies of each host. A cookie
  /// without an entry here is a session cookie.
  final Map<String, Map<String, int>> _expiry = {};
  int _sessionRevision = 0;
  int _requestEpoch = 0;
  final _inFlight = <HttpClientRequest>{};
  Future<void> _credentialWrites = Future.value();
  late final Future<void> _ready;

  /// Completes after durable cookies are back in the jar.
  @override
  Future<void> get ready => _ready;

  /// Stale work guard for the composition root; never authentication authority.
  @override
  int get sessionRevision => _sessionRevision;

  /// Detects whether the current transport has an authentication cookie for
  /// this host. The server still has to verify the session.
  Future<bool> hasAuthCookie(Uri base) async {
    await _ready;
    await _credentialWrites;
    return _jar[base.host]?['AuthToken']?.isNotEmpty ?? false;
  }

  /// D-311: an opaque local fence, never authentication proof. No token leaves
  /// this transport or is written into the cleanup receipt.
  String _credentialFingerprint() {
    final hosts = _jar.keys.toList()..sort();
    return sha256
        .convert(
          utf8.encode(
            jsonEncode({
              for (final host in hosts)
                host: {
                  for (final name in sessionCookieNames)
                    if (_jar[host]![name] != null) name: _jar[host]![name],
                },
            }),
          ),
        )
        .toString();
  }

  static final emptyCredentialFingerprint = sha256
      .convert(utf8.encode('{}'))
      .toString();

  Future<String> credentialFingerprint() async {
    await _ready;
    await _credentialWrites;
    return _credentialFingerprint();
  }

  /// Compare and clear in the same credential-write queue. A newer adoption
  /// cannot be erased after an asynchronous fingerprint precheck.
  Future<bool> clearSessionIfFingerprint(
    Set<String> accepted, {
    required bool Function() canCommit,
  }) async {
    await _ready;
    return _serializeCredentials(() async {
      if (!canCommit() || !accepted.contains(_credentialFingerprint())) {
        return false;
      }
      _sessionRevision++;
      _jar.clear();
      _expiry.clear();
      _client.close(force: true);
      _client = _clientFactory();
      await _cookies?.clear();
      return true;
    });
  }

  @override
  void close() {
    _requestEpoch++;
    for (final request in _inFlight.toList()) {
      request.abort();
    }
    _client.close(force: true);
  }

  /// Architecture10.4 step1. Keep current credentials for subsequent teardown
  /// requests while aborting/rejecting all work from the previous request epoch.
  Future<void> cancelInFlight() async {
    close();
    _client = _clientFactory();
    await _credentialWrites;
  }

  /// D-154: forget the in-memory jar and the secure store.
  @override
  Future<void> clearSession() async {
    _sessionRevision++;
    _jar.clear();
    _expiry.clear();
    _client.close(force: true);
    _client = _clientFactory();
    await _serializeCredentials(() async {
      await _cookies?.clear();
    });
  }

  /// Install a verified development login after its isolated flow succeeds.
  Future<bool> adoptDevelopmentSession(
    Uri base,
    SessionCookieStore verified, {
    required bool Function() canCommit,
  }) async {
    final revision = _sessionRevision;
    final requestEpoch = _requestEpoch;
    bool current() =>
        revision == _sessionRevision &&
        requestEpoch == _requestEpoch &&
        canCommit();
    await _ready;
    final raw = (await verified.readAll())[base.host];
    if (!current()) return false;
    final parsed = raw == null ? null : _ingest(raw);
    if (parsed == null || (parsed.cookies['AuthToken']?.isEmpty ?? true)) {
      throw StateError('No verified development session');
    }
    final next = {base.host: Map<String, String>.of(parsed.cookies)};
    final nextExpiry = {base.host: Map<String, int>.of(parsed.expiry)};
    return _serializeCredentials(() async {
      if (!current()) return false;
      // Persist before exposing new credentials in memory. A failed write must
      // leave the current account intact. Serialize with logout and absorption.
      await _cookies?.writeAll(_forStore(next, nextExpiry));
      if (!current()) {
        await _cookies?.writeAll(_forStore(_jar, _expiry));
        return false;
      }
      _sessionRevision++;
      _client.close(force: true);
      _client = _clientFactory();
      _jar
        ..clear()
        ..addAll(next);
      _expiry
        ..clear()
        ..addAll(nextExpiry);
      return true;
    });
  }

  Map<String, Map<String, String>> _copyJar() => {
    for (final entry in _jar.entries) entry.key: Map.of(entry.value),
  };

  int _nowSeconds() => _clock().toUtc().millisecondsSinceEpoch ~/ 1000;

  /// Splits one stored host entry into cookies and their expiry entry.
  ({Map<String, String> cookies, Map<String, int> expiry}) _ingest(
    Map<String, String> raw,
  ) {
    final expiry = <String, int>{};
    final text = raw[sessionCookieExpiryKey];
    if (text != null) {
      try {
        final decoded = jsonDecode(text);
        if (decoded is Map) {
          for (final entry in decoded.entries) {
            final value = entry.value;
            if (entry.key is String && value is num) {
              expiry[entry.key as String] = value.toInt();
            }
          }
        }
      } on FormatException {
        // A damaged expiry entry makes every cookie a session cookie.
      }
    }
    return (
      cookies: {
        for (final name in sessionCookieNames)
          if (raw[name] != null) name: raw[name]!,
      },
      expiry: expiry,
    );
  }

  /// What goes to the store: persisted cookies with their expiry entry. A
  /// session cookie is left out unless [persistSessionCookies] is on.
  Map<String, Map<String, String>> _forStore(
    Map<String, Map<String, String>> jar,
    Map<String, Map<String, int>> expiry,
  ) {
    final out = <String, Map<String, String>>{};
    for (final host in jar.entries) {
      final dates = expiry[host.key] ?? const <String, int>{};
      final entry = <String, String>{};
      final persisted = <String, int>{};
      for (final name in sessionCookieNames) {
        final value = host.value[name];
        if (value == null) continue;
        final expires = dates[name];
        if (expires != null) {
          entry[name] = value;
          persisted[name] = expires;
        } else if (persistSessionCookies) {
          entry[name] = value;
        }
      }
      if (entry.isEmpty) continue;
      if (persisted.isNotEmpty) {
        entry[sessionCookieExpiryKey] = jsonEncode(persisted);
      }
      out[host.key] = entry;
    }
    return out;
  }

  Future<T> _serializeCredentials<T>(Future<T> Function() operation) {
    final result = _credentialWrites.then((_) => operation());
    _credentialWrites = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result;
  }

  /// Never throws: a storage failure starts the app signed out instead of
  /// failing every later request (D-461, S-TOK-10). Expired cookies, and
  /// cookies without an expiry when [persistSessionCookies] is off, are
  /// dropped and removed from the store.
  Future<void> _restore() async {
    final revision = _sessionRevision;
    final Map<String, Map<String, String>> stored;
    try {
      stored = await _cookies?.readAll() ?? const {};
    } on Object catch (error) {
      logTransportFailure(_logger, error);
      try {
        await _cookies?.clear();
      } on Object {
        // The next write replaces whatever is there.
      }
      return;
    }
    if (revision != _sessionRevision) return;
    final now = _nowSeconds();
    var dropped = false;
    for (final host in stored.entries) {
      final parsed = _ingest(host.value);
      final kept = <String, String>{};
      final keptExpiry = <String, int>{};
      for (final cookie in parsed.cookies.entries) {
        final expires = parsed.expiry[cookie.key];
        final drop = expires == null ? !persistSessionCookies : expires <= now;
        if (drop) {
          dropped = true;
          continue;
        }
        kept[cookie.key] = cookie.value;
        if (expires != null) keptExpiry[cookie.key] = expires;
      }
      if (kept.isEmpty) continue;
      _jar[host.key] = kept;
      if (keptExpiry.isNotEmpty) _expiry[host.key] = keptExpiry;
    }
    if (dropped) {
      try {
        await _cookies?.writeAll(_forStore(_jar, _expiry));
      } on Object catch (error) {
        logTransportFailure(_logger, error);
      }
    }
  }

  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
    bool retryStaleToken = true,
  }) async {
    final revision = _sessionRevision;
    final requestEpoch = _requestEpoch;
    bool current() =>
        revision == _sessionRevision && requestEpoch == _requestEpoch;
    await _ready;
    if (!current()) throw const UnauthorizedFailure();
    final limit = timeout ?? const Duration(seconds: 8);
    final deadline = DateTime.now().add(limit);
    Future<T> within<T>(Future<T> step) {
      final remaining = deadline.difference(DateTime.now());
      return step.timeout(
        remaining <= Duration.zero
            ? const Duration(milliseconds: 1)
            : remaining,
      );
    }

    // The token this request carries. A 401 may only end the session while
    // that token is still the current one (D-461, S-TOK-09).
    final sentToken = _jar[uri.host]?['AuthToken'];
    final hadSession = sentToken?.isNotEmpty ?? false;
    HttpClientRequest? tracked;
    Future<HttpClientResponse>? closing;
    try {
      final request = await within(
        method == JsonMethod.post ? _client.postUrl(uri) : _client.getUrl(uri),
      );
      if (!current()) {
        request.abort();
        throw const UnauthorizedFailure();
      }
      tracked = request;
      _inFlight.add(request);
      // Cookies never follow a redirect to another host (S-NET-04).
      request.followRedirects = false;
      headers.forEach(request.headers.set);
      final language = acceptLanguage?.call();
      if (language != null && !hasAcceptLanguage(headers)) {
        request.headers.set('accept-language', language);
      }
      _attachCookies(request, uri.host);
      if (body != null && method == JsonMethod.post) {
        request.headers.contentType = ContentType.json;
        request.write(body is String ? body : jsonEncode(body));
      }
      void abort() => request.abort();
      attachAbort?.call(abort);
      closing = request.close();
      final response = await within(closing);
      closing = null;
      if (!current()) throw const UnauthorizedFailure();
      await _absorb(uri.host, response, current);
      final text = await within(utf8.decoder.bind(response).join());
      if (!current()) throw const UnauthorizedFailure();
      if (response.statusCode == 401 && hadSession && _endsSession(text)) {
        // A second attempt never ends the session: a later request on the
        // current token decides that.
        if (retryStaleToken && _carriesCurrentToken(uri.host, sentToken)) {
          await clearSession();
          onUnauthorized?.call();
        } else if (retryStaleToken) {
          // Another response rotated the token while this request was on its
          // way. The server refused it before acting, so sending it once more
          // with the current token is safe (audit 3, S2).
          return await send(
            uri: uri,
            method: method,
            headers: headers,
            body: body,
            timeout: timeout,
            attachAbort: attachAbort,
            retryStaleToken: false,
          );
        }
      }
      return JsonHttpResponse(
        status: response.statusCode,
        body: text,
        headers: {
          for (final name in ['etag', 'content-language', 'retry-after'])
            name: ?_singleHeader(response.headers, name),
        },
      );
    } on TimeoutException {
      if (!current()) throw const UnauthorizedFailure();
      // The server may still answer, and a rotated token in that answer must
      // not be lost (S-TOK-07).
      _absorbLate(closing, uri.host, current);
      throw const TimeoutFailure();
    } on SocketException {
      if (!current()) throw const UnauthorizedFailure();
      throw const OfflineFailure();
    } on HandshakeException {
      if (!current()) throw const UnauthorizedFailure();
      throw const NetworkFailure();
    } on HttpException {
      if (!current()) throw const UnauthorizedFailure();
      throw const NetworkFailure();
    } on AppFailure {
      rethrow;
    } on Exception catch (error) {
      if (!current()) throw const UnauthorizedFailure();
      logTransportFailure(_logger, error);
      throw const NetworkFailure();
    } finally {
      if (tracked != null) _inFlight.remove(tracked);
    }
  }

  void _attachCookies(HttpClientRequest request, String host) {
    final saved = _jar[host];
    if (saved == null || saved.isEmpty) return;
    for (final name in sessionCookieNames) {
      final value = saved[name];
      if (value == null || value.isEmpty) continue;
      request.cookies.add(Cookie(name, value));
    }
  }

  /// A 401 ends the session only for `SESSION_INVALID`, or when the body is
  /// not a known envelope (older servers). `AUTH_ERROR` is a server fault and
  /// `INVALID_CREDENTIALS` answers a sign-in attempt; neither proves that the
  /// session is gone (D-461, S-TOK-09).
  static bool _endsSession(String body) {
    if (body.isEmpty) return true;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        final code = decoded['errorCode'];
        return code == null || code == 'SESSION_INVALID';
      }
    } on FormatException {
      // Not JSON: treat like an empty body.
    }
    return true;
  }

  /// True while [sent] is still the token in the jar, or the jar no longer
  /// holds one (the response itself removed it). A newer token that another
  /// request already absorbed must not be wiped by an older request's 401.
  bool _carriesCurrentToken(String host, String? sent) {
    final now = _jar[host]?['AuthToken'];
    return now == null || now == sent;
  }

  void _absorbLate(
    Future<HttpClientResponse>? closing,
    String host,
    bool Function() current,
  ) {
    if (closing == null) return;
    unawaited(
      closing
          .then((response) async {
            try {
              await _absorb(host, response, current);
            } finally {
              unawaited(response.drain<void>().catchError((Object _) {}));
            }
          })
          .catchError((Object _) {}),
    );
  }

  Future<void> _absorb(
    String host,
    HttpClientResponse response,
    bool Function() current,
  ) => _serializeCredentials(() async {
    if (!current()) return;
    final jarSnapshot = _copyJar();
    final expirySnapshot = {
      for (final entry in _expiry.entries) entry.key: Map.of(entry.value),
    };
    final jar = jarSnapshot.putIfAbsent(host, () => {});
    final dates = expirySnapshot.putIfAbsent(host, () => {});
    final now = _nowSeconds();
    var changed = false;
    for (final cookie in response.cookies) {
      if (!sessionCookieNames.contains(cookie.name)) continue;
      final maxAge = cookie.maxAge;
      final expires = cookie.expires;
      final deadline = maxAge != null
          ? now + maxAge
          : expires != null
          ? expires.toUtc().millisecondsSinceEpoch ~/ 1000
          : null;
      final gone =
          cookie.value.isEmpty || (deadline != null && deadline <= now);
      if (gone) {
        changed =
            jar.remove(cookie.name) != null ||
            dates.remove(cookie.name) != null ||
            changed;
        continue;
      }
      if (jar[cookie.name] != cookie.value) {
        jar[cookie.name] = cookie.value;
        changed = true;
      }
      if (deadline == null) {
        changed = dates.remove(cookie.name) != null || changed;
      } else if (dates[cookie.name] != deadline) {
        dates[cookie.name] = deadline;
        changed = true;
      }
    }
    if (jar.isEmpty) jarSnapshot.remove(host);
    if (dates.isEmpty) expirySnapshot.remove(host);
    if (!changed) return;
    // Persist before publishing in memory: a failed durable write must never
    // leave memory and the store holding different credentials (D-311). The
    // failure propagates and the previous credentials stay in force.
    await _cookies?.writeAll(_forStore(jarSnapshot, expirySnapshot));
    if (!current()) {
      await _cookies?.writeAll(_forStore(_jar, _expiry));
      return;
    }
    _jar
      ..clear()
      ..addAll(jarSnapshot);
    _expiry
      ..clear()
      ..addAll(expirySnapshot);
  });
}

/// Failure logs keep the type only. The message may echo a body or a cookie.
void logTransportFailure(AppLogger logger, Object error) {
  logger.log(
    LogLevel.warning,
    'Unrecognized transport failure',
    fields: {'type': error.runtimeType.toString()},
  );
}

/// First value only. `headers.value` throws when a name is repeated, and
/// `Set-Cookie` is left to the client jar instead of being folded into one
/// string (D-152).
String? _singleHeader(HttpHeaders headers, String name) {
  final values = headers[name];
  if (values == null || values.isEmpty) return null;
  return values.first;
}
