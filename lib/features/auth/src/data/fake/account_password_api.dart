part of 'otp_api.dart';

/// D-261: authenticated, development-only account password operation. The same
/// password store is used by sign-in. No change ticket or code is a session.
abstract final class DevAccountPasswordApi {
  static final _tickets =
      <
        String,
        ({String account, String session, DateTime until, String? committed})
      >{};
  static final _codes =
      <
        String,
        ({
          String account,
          String session,
          String channel,
          String requestId,
          DateTime until,
          DateTime resendAt,
          int attempts,
        })
      >{};
  static final _changedAt = <String, String>{};
  static final _verifiedCodes =
      <
        String,
        ({String account, String session, String ticket, DateTime until})
      >{};
  static final _sentAt = <(String, String), DateTime>{};
  static final _failures = <String, ({int count, DateTime until})>{};
  static const code = 'P12345';

  static void reset() {
    _tickets.clear();
    _codes.clear();
    _changedAt.clear();
    _verifiedCodes.clear();
    _sentAt.clear();
    _failures.clear();
  }

  static String? changedAt(String token) =>
      _changedAt[DevOtpApi.accountForSession(token)];

  static String _password(String account) =>
      DevOtpApi.passwords[account] ??
      (account.startsWith('+')
          ? account == DevOtpApi.prototypePhone
                ? DevOtpApi.prototypePassword
                : DevOtpApi.phonePassword
          : DevOtpApi.acceptedCode);

  static Map<String, String> _contacts(String account) => {
    // Explicit development-only linked contacts. Never used by remote builds.
    'email': account.contains('@')
        ? account
        : 'player_${sha256.convert(utf8.encode(account)).toString().substring(0, 8)}@example.test',
    'phone': account.startsWith('+') ? account : DevOtpApi.prototypePhone,
  };

  static String _mask(String value) {
    if (!value.contains('@')) {
      return '${value.substring(0, 3)} ••• ${value.substring(value.length - 4)}';
    }
    final parts = value.split('@');
    return '${parts[0].substring(0, min(3, parts[0].length))}•••@${parts[1]}';
  }

  static OtpApiResponse _ok(Map<String, Object?> value) =>
      OtpApiResponse(200, jsonEncode(value));
  static OtpApiResponse _error(int status, String error) =>
      OtpApiResponse(status, jsonEncode({'error': error}));

  static String _ticket(String account, String session, DateTime now) {
    final id = DevOtpApi._opaqueId('dev-password-ticket-');
    _tickets[id] = (
      account: account,
      session: session,
      until: now.add(const Duration(minutes: 10)),
      committed: null,
    );
    return id;
  }

  static OtpApiResponse handle(
    OtpApiRequest request,
    DateTime Function() clock,
  ) {
    final session = request.authToken;
    final account = session == null
        ? null
        : DevOtpApi.accountForSession(session);
    if (account == null) return _error(401, 'unauthorized');
    final now = clock();
    final action = request.path.split('/').last;
    if (action == 'options' && request.method == 'GET') {
      return _ok({
        'channels': [
          for (final e in _contacts(account).entries)
            {'channel': e.key, 'destination': _mask(e.value)},
        ],
        'minLength': 8,
        'maxLength': 128,
      });
    }
    if (request.method != 'POST') return _error(405, 'method');
    final body = DevOtpApi._decode(request.body);
    if (body == null) return _error(400, 'body');
    switch (action) {
      case 'current':
        final failure = _failures[account];
        if (failure != null &&
            failure.count >= 5 &&
            now.isBefore(failure.until)) {
          return _error(429, 'locked');
        }
        final current = body['current'];
        final expected = _password(account);
        final matches =
            current is String &&
            (current == expected ||
                (!DevOtpApi.passwords.containsKey(account) &&
                    account == DevOtpApi.prototypePhone &&
                    current == DevOtpApi.phonePassword));
        if (!matches) {
          _failures[account] = (
            count: failure != null && now.isBefore(failure.until)
                ? failure.count + 1
                : 1,
            until: now.add(const Duration(seconds: 30)),
          );
          return _error(422, 'wrong_password');
        }
        _failures.remove(account);
        return _ok({'ticket': _ticket(account, session!, now)});
      case 'request':
        final channel = body['channel'];
        final requestId = body['requestId'];
        if (requestId is! String ||
            requestId.isEmpty ||
            requestId.length > 80) {
          return _error(422, 'request_id');
        }
        if (channel is! String || !_contacts(account).containsKey(channel)) {
          return _error(422, 'channel');
        }
        for (final entry in _codes.entries) {
          final c = entry.value;
          if (c.account == account &&
              c.session == session &&
              c.channel == channel &&
              c.requestId == requestId) {
            if (!now.isBefore(c.until)) return _error(410, 'expired');
            return _ok({
              'challenge': entry.key,
              'codePrefix': 'P',
              'channel': channel,
              'destination': _mask(_contacts(account)[channel]!),
              'expiresAt': c.until.toIso8601String(),
              'resendAt': c.resendAt.toIso8601String(),
            });
          }
        }
        final sentAt = _sentAt[(account, channel)];
        if (sentAt != null && now.isBefore(sentAt)) {
          return _error(429, 'resend_wait');
        }
        _codes.removeWhere(
          (_, c) => c.account == account && c.session == session,
        );
        _verifiedCodes.removeWhere(
          (_, value) => value.account == account && value.session == session,
        );
        final id = DevOtpApi._opaqueId('dev-password-code-');
        final until = now.add(const Duration(minutes: 5));
        final resendAt = now.add(const Duration(seconds: 60));
        _sentAt[(account, channel)] = resendAt;
        _codes[id] = (
          account: account,
          session: session!,
          channel: channel,
          requestId: requestId,
          until: until,
          resendAt: resendAt,
          attempts: 0,
        );
        return _ok({
          'challenge': id,
          'codePrefix': 'P',
          'channel': channel,
          'destination': _mask(_contacts(account)[channel]!),
          'expiresAt': until.toIso8601String(),
          'resendAt': resendAt.toIso8601String(),
        });
      case 'verify':
        final id = body['challenge'];
        final verified = _verifiedCodes[id];
        if (verified != null) {
          final ticket = _tickets[verified.ticket];
          if (verified.account == account &&
              verified.session == session &&
              body['code'] == code &&
              now.isBefore(verified.until) &&
              ticket != null &&
              ticket.committed == null) {
            return _ok({'ticket': verified.ticket});
          }
          return _error(410, 'expired');
        }
        final c = _codes[id];
        if (c == null ||
            c.account != account ||
            c.session != session ||
            !now.isBefore(c.until) ||
            c.attempts >= 5) {
          return _error(410, 'expired');
        }
        if (body['code'] != code) {
          _codes[id as String] = (
            account: c.account,
            session: c.session,
            channel: c.channel,
            requestId: c.requestId,
            until: c.until,
            resendAt: c.resendAt,
            attempts: c.attempts + 1,
          );
          return _error(422, 'wrong_code');
        }
        _codes.remove(id);
        final ticket = _ticket(account, session!, now);
        _verifiedCodes[id as String] = (
          account: account,
          session: session,
          ticket: ticket,
          until: c.until,
        );
        return _ok({'ticket': ticket});
      case 'commit':
        final id = body['ticket'];
        final t = _tickets[id];
        if (t == null ||
            t.account != account ||
            t.session != session ||
            !now.isBefore(t.until)) {
          return _error(410, 'expired');
        }
        final next = body['password'];
        if (next is! String ||
            next.length > 128 ||
            !DevOtpApi.passwordAcceptable(next)) {
          return _error(422, 'invalid_password');
        }
        final digest = sha256.convert(utf8.encode(next)).toString();
        if (t.committed != null) {
          return t.committed == digest
              ? _ok({'confirmed': true, 'changedAt': _changedAt[account]})
              : _error(409, 'used');
        }
        if (next == _password(account)) return _error(422, 'reused_password');
        DevOtpApi.passwords[account] = next;
        _changedAt[account] = now.toIso8601String();
        _tickets[id as String] = (
          account: t.account,
          session: t.session,
          until: t.until,
          committed: digest,
        );
        // Other uncommitted tickets and recovery codes are invalidated.
        _tickets.removeWhere(
          (key, value) => key != id && value.account == account,
        );
        _codes.removeWhere((_, value) => value.account == account);
        _verifiedCodes.removeWhere((_, value) => value.account == account);
        return _ok({'confirmed': true, 'changedAt': _changedAt[account]});
      default:
        return _error(404, 'not_found');
    }
  }
}
