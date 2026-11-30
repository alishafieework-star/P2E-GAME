import 'dart:convert';

import '../../features/auth/auth.dart';
import '../../features/auth/auth_session_data.dart';
import '../../features/player_profile/player_profile.dart';
import '../../core/errors/app_failure.dart';
import '../../shared/backend/json_transport.dart';
import 'json_http_transport.dart';
import 'session_cookie_store.dart';
import 'remembered_account_sessions.dart';

/// Authenticates on its own connection and jar. The current account is only
/// exchanged after the development server issues a verified session.
final class DevAddAccount implements AddAccountSession {
  DevAddAccount(
    this.base,
    this.active,
    this.onSwitch, {
    required this.beforeSwitch,
    required this.activeCookies,
    required this.remembered,
    this.onFinished,
    IoJsonTransport Function(SessionCookieStore)? candidateTransport,
  }) : _candidateTransport =
           candidateTransport ?? ((store) => IoJsonTransport(cookies: store));

  final Uri base;
  final IoJsonTransport active;
  final void Function(DevSessionIdentity identity) onSwitch;
  final Future<void> Function(DevSessionIdentity identity) beforeSwitch;
  final void Function()? onFinished;
  final SessionCookieStore activeCookies;
  final RememberedAccountSessionStore remembered;
  final IoJsonTransport Function(SessionCookieStore) _candidateTransport;
  final _cookies = MemorySessionCookieStore();
  late final _candidate = _candidateTransport(_cookies);
  String? _challenge;
  int? _originRevision;
  bool _disposed = false, _busy = false;

  void _requireCurrent() {
    if (_disposed || _originRevision != active.sessionRevision) {
      throw const UnauthorizedFailure();
    }
  }

  void _begin() {
    if (_disposed) throw const UnauthorizedFailure();
    if (_busy) throw const BusinessFailure('account_change_in_progress');
    _busy = true;
  }

  @override
  Future<void> requestCode(String phone) async {
    _begin();
    try {
      _challenge = null;
      _originRevision = active.sessionRevision;
      final identifier = IdentifierClassifier.classify(phone);
      if (identifier is! Phone) throw StateError('Invalid phone number');
      final result = await _post('auth/otp/request', {
        'destination': identifier.e164,
      });
      _requireCurrent();
      final id = result['challengeId'];
      if (id is! String || id.isEmpty) throw StateError('Missing challenge');
      _challenge = id;
    } finally {
      _busy = false;
    }
  }

  @override
  Future<void> verifyAndSwitch(String code) async {
    _begin();
    var prepared = false;
    try {
      _requireCurrent();
      final id = _challenge;
      if (id == null) throw StateError('Missing challenge');
      final result = await _post('auth/otp/verify', {
        'challengeId': id,
        'code': code,
      });
      _requireCurrent();
      if (result['verified'] != true) throw StateError('Unverified account');
      // OTP acknowledgement and a cached cookie alone are not authorization.
      final next = await HttpDevSessionClient(_candidate, base).current();
      _requireCurrent();
      final previous = await HttpDevSessionClient(active, base).current();
      final previousCookies = await activeCookies.readAll();
      _requireCurrent();
      await remembered.remember(
        RememberedAccountSession(
          identity: previous,
          cookies: {base.host: previousCookies[base.host] ?? const {}},
        ),
      );
      _requireCurrent();
      await remembered.remember(
        RememberedAccountSession(
          identity: next,
          cookies: await _cookies.readAll(),
        ),
      );
      _requireCurrent();
      await beforeSwitch(next);
      prepared = true;
      _requireCurrent();
      final adopted = await active.adoptDevelopmentSession(
        base,
        _cookies,
        canCommit: () =>
            !_disposed && _originRevision == active.sessionRevision,
      );
      if (!adopted) throw const UnauthorizedFailure();
      _challenge = null;
      onSwitch(next);
    } finally {
      if (prepared) onFinished?.call();
      _busy = false;
    }
  }

  Future<Map<String, Object?>> _post(
    String path,
    Map<String, String> body,
  ) async {
    final response = await _candidate.send(
      uri: base.resolve(path),
      method: JsonMethod.post,
      body: body,
    );
    if (response.status != 200) {
      throw StateError('Account authentication failed');
    }
    return Map<String, Object?>.from(jsonDecode(response.body) as Map);
  }

  @override
  void dispose() {
    _disposed = true;
    _candidate.close();
  }
}
