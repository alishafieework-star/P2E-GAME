import 'dart:convert';

import '../../../../shared/backend/json_transport.dart';
import '../domain/account_deletion.dart';

/// D-319: temporary authenticated mock contract. Root binds this only for the
/// development backend; no production deletion endpoint is inferred.
final class HttpAccountDeletionGateway implements AccountDeletionGateway {
  const HttpAccountDeletionGateway(this.transport, this.base);
  final JsonHttpTransport transport;
  final Uri base;

  Future<Map<String, Object?>> _send(
    String action,
    AccountDeletionRequest request, [
    Map<String, Object?>? body,
  ]) async {
    if (request.cancelled) throw const AccountDeletionFailure('cancelled');
    final response = await transport.send(
      uri: base.resolve('auth/account/delete/$action'),
      method: body == null ? JsonMethod.get : JsonMethod.post,
      body: body,
      headers: const {'accept': 'application/json'},
      timeout: const Duration(seconds: 8),
      attachAbort: request.attach,
    );
    if (request.cancelled) throw const AccountDeletionFailure('cancelled');
    final value = jsonDecode(response.body);
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Deletion response must be an object');
    }
    if (response.status != 200) {
      final error = value['error'];
      throw AccountDeletionFailure(error is String ? error : 'request_failed');
    }
    return value;
  }

  @override
  Future<AccountDeletionOptions> options(
    AccountDeletionRequest request,
  ) async => AccountDeletionOptions.fromJson(await _send('options', request));

  @override
  Future<AccountDeletionChallenge> requestCode(
    AccountDeletionReason reason,
    AccountDeletionChannel channel,
    String requestId,
    AccountDeletionRequest request,
  ) async {
    final result = AccountDeletionChallenge.fromJson(
      await _send('request', request, {
        'reason': reason.name,
        'channel': channel.name,
        'requestId': requestId,
      }),
    );
    if (result.reason != reason || result.channel != channel) {
      throw const FormatException('Deletion challenge does not match request');
    }
    return result;
  }

  @override
  Future<AccountDeletionReceipt> confirm(
    String challenge,
    String code,
    String operationId,
    AccountDeletionRequest request, {
    List<String> knownReferences = const [],
  }) async {
    final receipt = AccountDeletionReceipt.fromJson(
      await _send('confirm', request, {
        'challenge': challenge,
        'code': code,
        'operationId': operationId,
        'references': knownReferences,
      }),
    );
    if (receipt.challenge != challenge || receipt.operationId != operationId) {
      throw const FormatException('Deletion receipt does not match operation');
    }
    return receipt;
  }
}
