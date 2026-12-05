import 'dart:convert';

import '../../../../shared/backend/json_transport.dart';
import '../domain/identity_verification.dart';

/// Temporary authenticated mock contract; root transport alone owns credentials.
final class HttpIdentityVerificationGateway
    implements IdentityVerificationGateway {
  HttpIdentityVerificationGateway(this.transport, this.base);
  final JsonHttpTransport transport;
  final Uri base;
  Future<Object?> _send(
    String action,
    IdentityVerificationRequest request, [
    Map<String, Object?>? body,
  ]) async {
    final response = await transport.send(
      uri: base.resolve('auth/identity/$action'),
      method: body == null ? JsonMethod.get : JsonMethod.post,
      body: body,
      timeout: const Duration(seconds: 15),
      attachAbort: request.attach,
    );
    final json = jsonDecode(response.body);
    if (response.status != 200) {
      throw IdentityVerificationFailure(
        json is Map && json['error'] is String
            ? json['error'] as String
            : 'request_failed',
      );
    }
    return json;
  }

  @override
  Future<IdentityVerificationOptions> options(
    IdentityVerificationRequest request,
  ) async =>
      IdentityVerificationOptions.fromJson(await _send('options', request));
  @override
  Future<IdentityVerificationSnapshot> start(
    String requestId,
    IdentityVerificationRequest request,
  ) async => IdentityVerificationSnapshot.fromJson(
    await _send('start', request, {'requestId': requestId}),
  );
  @override
  Future<IdentityVerificationSnapshot> fetch(
    String sessionId,
    IdentityVerificationRequest request,
  ) async => IdentityVerificationSnapshot.fromJson(
    await _send('status', request, {'sessionId': sessionId}),
  );
  @override
  Future<IdentityVerificationSnapshot> command(
    String sessionId,
    String action,
    int revision,
    String requestId,
    Map<String, Object?> values,
    IdentityVerificationRequest request,
  ) async => IdentityVerificationSnapshot.fromJson(
    await _send('command', request, {
      'sessionId': sessionId,
      'action': action,
      'revision': revision,
      'requestId': requestId,
      'values': values,
    }),
  );
}
