part of 'otp_api.dart';

/// D-319: explicit development-only verification service. Code delivery and
/// lifecycle are simulated by this server, never by a product widget.
abstract final class DevAccountDeletionApi {
  static const code = 'P46883';
  static const _reasons = [
    'noLongerUsed',
    'anotherAccount',
    'privacy',
    'notifications',
    'rewards',
    'somethingElse',
  ];
  static final _challenges = <String, _DeletionChallenge>{};
  static final _requests = <(String, String), String>{};
  static final _active = <String, String>{};
  static final _sentAt = <(String, String), DateTime>{};
  static final _receipts =
      <(String, String), ({String fingerprint, Map<String, Object?> body})>{};

  static void reset() {
    _challenges.clear();
    _requests.clear();
    _active.clear();
    _sentAt.clear();
    _receipts.clear();
  }

  static OtpApiResponse _error(int status, String error) =>
      OtpApiResponse(status, jsonEncode({'error': error}));
  static OtpApiResponse _ok(Map<String, Object?> body, {String? deletedId}) =>
      OtpApiResponse(200, jsonEncode(body), deletedAccountId: deletedId);
  static bool _nonce(Object? value) =>
      value is String && RegExp(r'^[A-Za-z0-9_-]{16,96}$').hasMatch(value);

  static OtpApiResponse handle(
    OtpApiRequest request,
    DateTime Function() clock,
  ) {
    final token = request.authToken;
    final decoded = request.body.isEmpty
        ? <String, dynamic>{}
        : DevOtpApi._decode(request.body);
    if (decoded == null) return _error(400, 'invalid_request');
    final action = request.path.split('/').last;
    if (request.method != (action == 'options' ? 'GET' : 'POST')) {
      return _error(405, 'method');
    }
    // Idempotent ACK replay is restricted to the original exact credential and
    // request fingerprint. A revoked token gets no other account capability.
    final operation = decoded['operationId'];
    final fingerprint = sha256
        .convert(
          utf8.encode(jsonEncode([decoded['challenge'], decoded['code']])),
        )
        .toString();
    if (action == 'confirm' && token != null && operation is String) {
      final receipt = _receipts[(token, operation)];
      if (receipt != null) {
        return receipt.fingerprint == fingerprint
            ? _ok(receipt.body)
            : _error(409, 'operation_conflict');
      }
    }
    final account = token == null ? null : DevOtpApi.accountForSession(token);
    final identity = token == null ? null : DevOtpApi.identityForSession(token);
    if (account == null || identity == null) return _error(401, 'unauthorized');
    final now = clock().toUtc();
    final contacts = DevAccountPasswordApi._contacts(account);
    if (action == 'options') {
      return _ok({
        'reasons': _reasons,
        'defaultReason': _reasons.first,
        'channels': [
          for (final channel in ['phone', 'email'])
            if (contacts[channel] case final destination?)
              {
                'channel': channel,
                'label': DevAccountPasswordApi._mask(destination),
              },
        ],
        'defaultChannel': contacts.containsKey('phone') ? 'phone' : 'email',
      });
    }
    if (action == 'request') {
      final reason = decoded['reason'],
          channel = decoded['channel'],
          id = decoded['requestId'];
      if (!_reasons.contains(reason) ||
          channel is! String ||
          !contacts.containsKey(channel) ||
          !_nonce(id)) {
        return _error(400, 'invalid_request');
      }
      final repeated = _requests[(token!, id as String)];
      if (repeated != null) {
        final existing = _challenges[repeated]!;
        if (existing.reason != reason || existing.channel != channel) {
          return _error(409, 'operation_conflict');
        }
        if (existing.used || _active[token] != repeated) {
          return _error(409, 'used');
        }
        if (!now.isBefore(existing.expiresAt)) return _error(410, 'expired');
        return _ok(existing.json);
      }
      final last = _sentAt[(account, channel)];
      if (last != null && now.isBefore(last.add(const Duration(seconds: 94)))) {
        return _error(429, 'resend_wait');
      }
      final challenge = _DeletionChallenge(
        id: DevOtpApi._opaqueId('dev-delete-'),
        session: token,
        account: account,
        channel: channel,
        reason: reason as String,
        destination: contacts[channel]!,
        expiresAt: now.add(const Duration(minutes: 5)),
        resendAt: now.add(const Duration(seconds: 94)),
      );
      final previous = _challenges[_active[token]];
      if (previous != null) previous.used = true;
      _challenges[challenge.id] = challenge;
      _requests[(token, id)] = challenge.id;
      _active[token] = challenge.id;
      _sentAt[(account, channel)] = now;
      return _ok(challenge.json);
    }
    if (action != 'confirm') return _error(404, 'not_found');
    final challenge = _challenges[decoded['challenge']];
    final references = decoded['references'];
    if (!_nonce(operation) ||
        references is! List ||
        references.length > 10000 ||
        references.any(
          (id) => id is! String || id.isEmpty || id.length > 512,
        ) ||
        references.toSet().length != references.length) {
      return _error(400, 'invalid_request');
    }
    if (challenge == null ||
        challenge.session != token ||
        challenge.account != account) {
      return _error(404, 'unknown_challenge');
    }
    if (challenge.used || _active[token] != challenge.id) {
      return _error(409, 'used');
    }
    if (!now.isBefore(challenge.expiresAt)) return _error(410, 'expired');
    if (challenge.attempts >= 5) return _error(429, 'locked');
    if (decoded['code'] != code) {
      challenge.attempts++;
      return _error(
        challenge.attempts >= 5 ? 429 : 422,
        challenge.attempts >= 5 ? 'locked' : 'wrong_code',
      );
    }
    final financial =
        DevOtpApi.debugPendingReferences[account] ?? const <String, bool>{};
    // No absence-based resolution: the temporary server blocks unknown/pending
    // financial references instead of inventing a terminal payment result.
    if (financial.values.any((pending) => pending) ||
        references.any((id) => financial[id] != false)) {
      return _error(409, 'pending_operations');
    }
    final pushUnbound = !DevOtpApi.debugPushUnbindFailures.contains(account);
    if (pushUnbound) DevOtpApi.debugPushBoundAccounts.remove(account);
    final body = <String, Object?>{
      'deleted': true,
      'operationId': operation,
      'challenge': challenge.id,
      'userId': identity['id'],
      'pushUnbound': pushUnbound,
      'pending': <String>[],
      'resolved': List<String>.from(references),
    };
    _receipts[(token!, operation as String)] = (
      fingerprint: fingerprint,
      body: Map.unmodifiable(body),
    );
    challenge.used = true;
    DevOtpApi._deleteVerifiedAccount(account);
    // Keep the opaque credential bytes at the client until local durable ACK
    // adoption. It is revoked server-side; only exact ACK replay remains valid.
    return _ok(body, deletedId: identity['id']);
  }
}

final class _DeletionChallenge {
  _DeletionChallenge({
    required this.id,
    required this.session,
    required this.account,
    required this.channel,
    required this.reason,
    required this.destination,
    required this.expiresAt,
    required this.resendAt,
  });
  final String id, session, account, channel, reason, destination;
  final DateTime expiresAt, resendAt;
  int attempts = 0;
  bool used = false;
  Map<String, Object?> get json => {
    'challenge': id,
    'channel': channel,
    'reason': reason,
    'destination': destination,
    'codePrefix': 'P',
    'expiresAt': expiresAt.toIso8601String(),
    'resendAt': resendAt.toIso8601String(),
  };
}
