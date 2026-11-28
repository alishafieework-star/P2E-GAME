import 'dart:convert';

import '../../features/auth/auth.dart';
import '../../features/player_profile/player_profile.dart';
import '../../shared/backend/json_transport.dart';
import 'json_http_transport.dart';
import 'session_cookie_store.dart';

/// Authenticates on its own connection and jar. The current account is only
/// exchanged after the development server issues a verified session.
final class DevAddAccount implements AddAccountSession {
  DevAddAccount(this.base, this.active, this.onSwitch);

  final Uri base;
  final IoJsonTransport active;
  final void Function() onSwitch;
  final _cookies = MemorySessionCookieStore();
  late final _candidate = IoJsonTransport(cookies: _cookies);
  String? _challenge;
  bool _disposed = false;

  @override
  Future<void> requestCode(String phone) async {
    _challenge = null;
    final identifier = IdentifierClassifier.classify(phone);
    if (identifier is! Phone) throw StateError('Invalid phone number');
    final result = await _post('auth/otp/request', {
      'destination': identifier.e164,
    });
    if (_disposed) return;
    final id = result['challengeId'];
    if (id is! String || id.isEmpty) throw StateError('Missing challenge');
    _challenge = id;
  }

  @override
  Future<void> verifyAndSwitch(String code) async {
    final id = _challenge;
    if (id == null || _disposed) throw StateError('Missing challenge');
    final result = await _post('auth/otp/verify', {
      'challengeId': id,
      'code': code,
    });
    if (_disposed) return;
    if (result['verified'] != true) throw StateError('Unverified account');
    if (await active.adoptDevelopmentSession(
      base,
      _cookies,
      canCommit: () => !_disposed,
    )) {
      onSwitch();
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
