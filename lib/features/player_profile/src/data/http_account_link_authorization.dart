import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../../../../shared/backend/json_transport.dart';
import '../domain/account_link_authorization.dart';

/// Temporary development BFF contract, not a production provider integration.
/// Authentication stays in the shared transport; the browser receives only an
/// operation-specific ticket. Proof material remains in this scoped instance.
final class HttpDevAccountLinkAuthorization extends AccountLinkAuthorization {
  HttpDevAccountLinkAuthorization({
    required this.transport,
    required this.base,
    required this.browser,
    required this.current,
    Future<void> Function(Duration)? delay,
  }) : delay = delay ?? _pause;
  final JsonHttpTransport transport;
  final Uri base;
  final AccountLinkBrowser browser;
  final bool Function() current;
  final Future<void> Function(Duration) delay;
  _Attempt? _pending;
  ({String provider, String verifier, String request})? _initiation;
  AccountLinkBrowserSession? _session;
  bool _busy = false, _disposed = false;
  @override
  String? get pendingProviderId => _pending?.provider ?? _initiation?.provider;
  @override
  void acknowledge(String providerId) {
    if (_pending?.provider == providerId) {
      _pending = null;
      _initiation = null;
    }
  }

  void dispose() {
    _disposed = true;
    unawaited(_session?.close());
  }

  void _guard() {
    if (_disposed || !current()) throw const AccountLinkCancelled();
  }

  static Future<void> _pause(Duration duration) =>
      Future<void>.delayed(duration);
  static String _nonce() {
    final random = Random.secure();
    return List.generate(
      32,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  Future<Map<String, dynamic>> _post(
    String action,
    Map<String, Object?> body,
  ) async {
    _guard();
    final response = await transport.send(
      uri: base.resolve('v1/missions/account-link/$action'),
      method: JsonMethod.post,
      body: body,
      headers: const {'accept': 'application/json'},
      timeout: const Duration(seconds: 8),
    );
    _guard();
    if (response.status != 200) {
      if (action == 'begin' &&
          response.status >= 400 &&
          response.status < 500) {
        _initiation = null;
      }
      throw StateError('Account link request failed (${response.status})');
    }
    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Invalid link response');
    }
    return data;
  }

  void _receipt(Map<String, dynamic> data, _Attempt attempt) {
    if (data['operation'] != attempt.id ||
        data['provider'] != attempt.provider ||
        data['requestId'] != attempt.request ||
        data['expiresAt'] != attempt.expires.toUtc().toIso8601String() ||
        !{
          'pending',
          'authorized',
          'connected',
          'cancelled',
          'expired',
        }.contains(data['status'])) {
      throw const FormatException('Account link operation mismatch');
    }
  }

  Future<_Attempt> _begin(String provider) async {
    final seed = _initiation ??= (
      provider: provider,
      verifier: _nonce(),
      request: _nonce(),
    );
    if (seed.provider != provider) {
      throw StateError('Another initiation is pending');
    }
    final verifier = seed.verifier, request = seed.request;
    final data = await _post('begin', {
      'provider': provider,
      'requestId': request,
      'challenge': sha256.convert(utf8.encode(verifier)).toString(),
    });
    final id = data['operation'],
        rawUrl = data['authorizationUrl'],
        expires = data['expiresAt'];
    final url = rawUrl is String ? Uri.tryParse(rawUrl) : null;
    final expiration = expires is String ? DateTime.tryParse(expires) : null;
    if (expiration != null && !expiration.isAfter(DateTime.now())) {
      _initiation = null;
      throw StateError('Account link initiation expired');
    }
    final secure =
        base.scheme == 'https' ||
        base.scheme == 'http' &&
            {'127.0.0.1', 'localhost', '10.0.2.2'}.contains(base.host);
    if (!secure ||
        id is! String ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(id) ||
        url == null ||
        url.origin != base.origin ||
        url.userInfo.isNotEmpty ||
        url.hasFragment ||
        url.path != '/v1/missions/account-link/browser' ||
        url.queryParameters.length != 2 ||
        url.queryParameters['op'] != id ||
        !RegExp(r'^[a-f0-9]{64}$')
            .hasMatch(url.queryParameters['ticket'] ?? '') ||
        expiration == null ||
        !expiration.isAfter(DateTime.now()) ||
        expiration.difference(DateTime.now()) > const Duration(minutes: 5)) {
      throw const FormatException('Invalid account link initiation');
    }
    final result = _Attempt(id, provider, request, verifier, url, expiration);
    _receipt(data, result);
    return result;
  }

  @override
  Future<void> authorize(String providerId) async {
    _guard();
    if (_busy || _pending != null && _pending!.provider != providerId) {
      throw StateError('Another account link is pending');
    }
    _busy = true;
    try {
      final attempt = _pending ??= await _begin(providerId);
      while (true) {
        _guard();
        final status = await _post('status', {'operation': attempt.id});
        _receipt(status, attempt);
        switch (status['status']) {
          case 'authorized' || 'connected':
            final receipt = await _post('finalize', {
              'operation': attempt.id,
              'verifier': attempt.verifier,
            });
            _receipt(receipt, attempt);
            if (receipt['status'] != 'connected') {
              throw const FormatException('Connection was not confirmed');
            }
            return;
          case 'cancelled':
            _pending = null;
            _initiation = null;
            throw const AccountLinkCancelled();
          case 'expired':
            _pending = null;
            _initiation = null;
            throw StateError('Account link expired');
        }
        if (_session?.isClosed == true) {
          final cancelled = await _post('cancel', {'operation': attempt.id});
          _receipt(cancelled, attempt);
          if (cancelled['status'] == 'cancelled') {
            _pending = null;
            _initiation = null;
            throw const AccountLinkCancelled();
          }
          throw StateError('Account link cancellation was not confirmed');
        }
        _session ??= await browser.open(attempt.url);
        _guard();
        await Future.any([delay(const Duration(seconds: 1)), _session!.closed]);
      }
    } finally {
      final session = _session;
      _session = null;
      _busy = false;
      if (session != null) await session.close();
    }
  }
}

final class _Attempt {
  const _Attempt(
    this.id,
    this.provider,
    this.request,
    this.verifier,
    this.url,
    this.expires,
  );
  final String id, provider, request, verifier;
  final Uri url;
  final DateTime expires;
}
