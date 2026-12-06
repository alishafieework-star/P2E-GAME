import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import '../../core/diagnostics/app_logger.dart';
import '../../core/errors/app_failure.dart';
import '../../shared/backend/json_transport.dart';
import 'session_cookie_store.dart';

/// Development and product JSON GET/POST. Failures stay frontend types (D-122).
///
/// D-154: one client keeps a host-only jar for `AuthToken`, `AuthRemember`
/// and `PlayerPreAuth`. After every response those cookies are written to
/// [cookies]. [ready] finishes restoring them before the first request.
/// [clearSession] drops the jar and the store. A 401 on a request that sent
/// `AuthToken` does the same and calls [onUnauthorized]. Bodies, `Cookie`
/// and token values are not logged.
final class IoJsonTransport implements JsonHttpTransport {
  IoJsonTransport({
    HttpClient? client,
    HttpClient Function()? clientFactory,
    this._cookies,
    this.onUnauthorized,
    AppLogger? logger,
  }) : _clientFactory = clientFactory ?? HttpClient.new,
       _client = client ?? (clientFactory ?? HttpClient.new)(),
       _logger = logger ?? AppLogger() {
    _ready = _restore();
  }

  HttpClient _client;
  final HttpClient Function() _clientFactory;
  final SessionCookieStore? _cookies;
  final void Function()? onUnauthorized;
  final AppLogger _logger;
  final Map<String, Map<String, String>> _jar = {};
  int _sessionRevision = 0;
  int _requestEpoch = 0;
  final _inFlight = <HttpClientRequest>{};
  Future<void> _credentialWrites = Future.value();
  late final Future<void> _ready;

  /// Completes after durable cookies are back in the jar.
  Future<void> get ready => _ready;

  /// Stale work guard for the composition root; never authentication authority.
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
      _client.close(force: true);
      _client = _clientFactory();
      await _cookies?.clear();
      return true;
    });
  }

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
  Future<void> clearSession() async {
    _sessionRevision++;
    _jar.clear();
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
    final jar = (await verified.readAll())[base.host];
    if (!current()) return false;
    if (jar == null || (jar['AuthToken']?.isEmpty ?? true)) {
      throw StateError('No verified development session');
    }
    final next = {base.host: Map<String, String>.of(jar)};
    return _serializeCredentials(() async {
      if (!current()) return false;
      // Persist before exposing new credentials in memory. A failed write must
      // leave the current account intact. Serialize with logout and absorption.
      await _cookies?.writeAll(next);
      if (!current()) {
        await _cookies?.writeAll(_copyJar());
        return false;
      }
      _sessionRevision++;
      _client.close(force: true);
      _client = _clientFactory();
      _jar
        ..clear()
        ..addAll(next);
      return true;
    });
  }

  Map<String, Map<String, String>> _copyJar() => {
    for (final entry in _jar.entries) entry.key: Map.of(entry.value),
  };

  Future<T> _serializeCredentials<T>(Future<T> Function() operation) {
    final result = _credentialWrites.then((_) => operation());
    _credentialWrites = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result;
  }

  Future<void> _restore() async {
    final revision = _sessionRevision;
    final stored = await _cookies?.readAll() ?? const {};
    if (revision != _sessionRevision) return;
    for (final host in stored.entries) {
      final kept = {
        for (final name in sessionCookieNames)
          if (host.value[name] != null) name: host.value[name]!,
      };
      if (kept.isNotEmpty) _jar[host.key] = kept;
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

    final hadSession = _jar[uri.host]?['AuthToken']?.isNotEmpty ?? false;
    HttpClientRequest? tracked;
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
      headers.forEach(request.headers.set);
      _attachCookies(request, uri.host);
      if (body != null && method == JsonMethod.post) {
        request.headers.contentType = ContentType.json;
        request.write(body is String ? body : jsonEncode(body));
      }
      void abort() => request.abort();
      attachAbort?.call(abort);
      final response = await within(request.close());
      if (!current()) throw const UnauthorizedFailure();
      await _absorb(uri.host, response, current);
      final text = await within(utf8.decoder.bind(response).join());
      if (!current()) throw const UnauthorizedFailure();
      if (response.statusCode == 401 && hadSession) {
        await clearSession();
        onUnauthorized?.call();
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

  Future<void> _absorb(
    String host,
    HttpClientResponse response,
    bool Function() current,
  ) => _serializeCredentials(() async {
    if (!current()) return;
    final snapshot = _copyJar();
    final jar = snapshot.putIfAbsent(host, () => {});
    var changed = false;
    for (final cookie in response.cookies) {
      if (!sessionCookieNames.contains(cookie.name)) continue;
      final expired =
          cookie.expires != null &&
          !cookie.expires!.isAfter(DateTime.now().toUtc());
      if (expired || cookie.value.isEmpty) {
        changed = jar.remove(cookie.name) != null || changed;
        continue;
      }
      if (jar[cookie.name] != cookie.value) {
        jar[cookie.name] = cookie.value;
        changed = true;
      }
    }
    if (jar.isEmpty) snapshot.remove(host);
    if (changed) {
      await _cookies?.writeAll(snapshot);
      if (!current()) {
        await _cookies?.writeAll(_copyJar());
        return;
      }
      _jar
        ..clear()
        ..addAll(snapshot);
    }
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
