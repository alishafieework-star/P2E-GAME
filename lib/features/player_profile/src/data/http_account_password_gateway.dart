import 'dart:convert';

import '../../../../shared/backend/json_transport.dart';
import '../domain/account_password.dart';

/// Auth cookies are attached by the existing session transport. No remote
/// production endpoint is inferred from this development contract (D-261).
final class HttpAccountPasswordGateway implements AccountPasswordGateway {
  const HttpAccountPasswordGateway(this.transport, this.base);
  final JsonHttpTransport transport;
  final Uri base;

  Future<Map<String, dynamic>> _send(
    String action,
    AccountPasswordRequest request, [
    Map<String, Object?>? body,
  ]) async {
    if (request.cancelled) throw const AccountPasswordFailure('cancelled');
    final response = await transport.send(
      uri: base.resolve('auth/account/password/$action'),
      method: body == null ? JsonMethod.get : JsonMethod.post,
      body: body,
      headers: const {'accept': 'application/json'},
      timeout: const Duration(seconds: 8),
      attachAbort: request.attach,
    );
    if (request.cancelled) throw const AccountPasswordFailure('cancelled');
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Password response');
    }
    if (response.status != 200) {
      throw AccountPasswordFailure(
        decoded['error'] as String? ?? 'request_failed',
      );
    }
    return decoded;
  }

  @override
  Future<AccountPasswordOptions> options(AccountPasswordRequest request) async {
    final data = await _send('options', request);
    final minimum = data['minLength'] as int;
    final maximum = data['maxLength'] as int;
    if (minimum < 1 || maximum < minimum || maximum > 1024) {
      throw const FormatException('Password policy');
    }
    return AccountPasswordOptions(
      [
        for (final row in data['channels'] as List)
          AccountPasswordContact(
            AccountPasswordChannel.values.byName(row['channel'] as String),
            row['destination'] as String,
          ),
      ],
      minimum,
      maximum,
    );
  }

  @override
  Future<String> verifyCurrent(
    String password,
    AccountPasswordRequest request,
  ) async =>
      (await _send('current', request, {'current': password}))['ticket']
          as String;
  @override
  Future<AccountPasswordChallenge> requestCode(
    AccountPasswordChannel channel,
    String requestId,
    AccountPasswordRequest request,
  ) async {
    final data = await _send('request', request, {
      'channel': channel.name,
      'requestId': requestId,
    });
    if (data['channel'] != channel.name) {
      throw const FormatException('Password channel');
    }
    if (data['codePrefix'] is! String ||
        !RegExp(r'^[A-Z]$').hasMatch(data['codePrefix'] as String)) {
      throw const FormatException('Password code prefix');
    }
    return AccountPasswordChallenge(
      prefix: data['codePrefix'] as String,
      id: data['challenge'] as String,
      channel: channel,
      destination: data['destination'] as String,
      expiresAt: DateTime.parse(data['expiresAt'] as String),
      resendAt: DateTime.parse(data['resendAt'] as String),
    );
  }

  @override
  Future<String> verifyCode(
    String challenge,
    String code,
    AccountPasswordRequest request,
  ) async =>
      (await _send('verify', request, {
            'challenge': challenge,
            'code': code,
          }))['ticket']
          as String;
  @override
  Future<void> commit(
    String ticket,
    String password,
    AccountPasswordRequest request,
  ) async {
    final data = await _send('commit', request, {
      'ticket': ticket,
      'password': password,
    });
    if (data['confirmed'] != true) {
      throw const FormatException('Unconfirmed password change');
    }
  }
}
