import 'dart:convert';

import '../../../../../core/errors/app_failure.dart';
import '../../../../../shared/backend/json_transport.dart';

/// Development server identity, not a credential or cached authentication proof.
final class DevSessionIdentity {
  const DevSessionIdentity({
    required this.id,
    required this.username,
    required this.contact,
  });
  final String id, username, contact;
}

/// Temporary Phase02 mock contract. Production UsersService is unchanged.
/// The caller supplies an isolated credential-bound transport for selection;
/// active-session cookie attachment remains centralized in that transport.
final class HttpDevSessionClient {
  const HttpDevSessionClient(this.transport, this.base);
  final JsonHttpTransport transport;
  final Uri base;

  Future<DevSessionIdentity> current() async {
    final result = await _send('auth/session', JsonMethod.get);
    final id = result['id'],
        username = result['username'],
        contact = result['contact'];
    if (id is! String ||
        id.isEmpty ||
        username is! String ||
        contact is! String) {
      throw const ServerFailure();
    }
    return DevSessionIdentity(id: id, username: username, contact: contact);
  }

  Future<void> logout() async {
    final result = await _send('auth/session/logout', JsonMethod.post);
    if (result['loggedOut'] != true) {
      throw const ServerFailure();
    }
  }

  Future<void> unbindPush() async {
    final result = await _send('auth/session/push/unbind', JsonMethod.post);
    if (result['unbound'] != true) throw const ServerFailure();
  }

  Future<DevLogoutReceipt> logoutForTeardown(List<String> known) async {
    final result = await _send(
      'auth/session/logout',
      JsonMethod.post,
      body: {'references': known},
    );
    if (result['loggedOut'] != true || result['pushUnbound'] is! bool) {
      throw const ServerFailure();
    }
    final projection = _projection(result);
    return DevLogoutReceipt(result['pushUnbound'] as bool, projection);
  }

  Future<DevPendingProjection> pendingReferences(List<String> known) async {
    final result = await _send(
      'auth/session/pending/reconcile',
      JsonMethod.post,
      body: {'references': known},
    );
    return _projection(result);
  }

  DevPendingProjection _projection(Map<String, Object?> result) {
    final pending = result['pending'], resolved = result['resolved'];
    bool ids(Object? value) =>
        value is List && value.every((id) => id is String && id.isNotEmpty);
    if (!ids(pending) || !ids(resolved)) throw const ServerFailure();
    final waiting = List<String>.from(pending as List);
    final finished = List<String>.from(resolved as List);
    if (waiting.any(finished.contains)) throw const ServerFailure();
    return DevPendingProjection(waiting, finished);
  }

  Future<Map<String, Object?>> _send(
    String path,
    JsonMethod method, {
    Object? body,
  }) async {
    final response = await transport.send(
      uri: base.resolve(path),
      method: method,
      body: body,
      headers: const {'accept': 'application/json'},
    );
    if (response.status == 401) {
      throw const UnauthorizedFailure();
    }
    if (response.status != 200) {
      throw const ServerFailure();
    }
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException();
      }
      return decoded;
    } on FormatException {
      throw const ServerFailure();
    }
  }
}

final class DevPendingProjection {
  DevPendingProjection(Iterable<String> pending, Iterable<String> resolved)
    : pending = List.unmodifiable(pending),
      resolved = List.unmodifiable(resolved);
  final List<String> pending, resolved;
}

final class DevLogoutReceipt {
  const DevLogoutReceipt(this.pushUnbound, this.references);
  final bool pushUnbound;
  final DevPendingProjection references;
}
