import 'dart:convert';

import 'package:mygame_p2e/shared/backend/json_transport.dart';

/// In-process fake of the Persons/Users player authentication API (D-461).
///
/// It follows the real backend code, not the old `/auth/otp/*` development
/// fake: paths, the `{status,data,message,errorCode}` envelope, `P-`/5 codes,
/// attempt and cooldown rules, the 900 s `PlayerPreAuth` flow, cookie
/// rotation, the Origin / `X-Player-Auth` guard, password and username rules
/// and the registration state machine. Evidence for every rule is in
/// `docs/reports/Backend/auth/02-api-contract.md` and `07-otp-verification.md`.
///
/// It plays the browser/transport role too: the real transport hides
/// `Set-Cookie`, so the fake owns one cookie jar (flow nonce + session) and
/// records every cookie event in [cookieEvents]. Time is a manual clock.
final class UsersBackendFake implements JsonHttpTransport {
  UsersBackendFake({
    DateTime? start,
    this.allowedOrigins = const {'https://player.test'},
    this.requireOrigin = true,
    this.ipBudget,
    this.codePrefix = 'P-',
    this.codeDigits = 5,
    this.currentExpiryAsLocal = true,
    this.commonPasswords = const {'Password1!', 'Qwerty123!', 'Admin1234!'},
  }) : _now = start ?? DateTime.utc(2026, 12, 12, 9);

  // ---- configuration -----------------------------------------------------

  final Set<String> allowedOrigins;

  /// Native clients send `Origin`; a browser sets it itself (use `false` to
  /// model a request that carries none).
  final bool requireOrigin;

  /// Per-window request budget per IP (real: 30 per 900 s). Null = off.
  final int? ipBudget;
  final String codePrefix;
  final int codeDigits;

  /// The real `Current.expiresAtUtc` is a `DateTime` written as Iran wall
  /// clock (UTC+3:30) without an offset (audit D-AUTH-14).
  final bool currentExpiryAsLocal;
  final Set<String> commonPasswords;

  static const otpLifetime = Duration(seconds: 300);
  static const resendCooldown = Duration(seconds: 60);
  static const flowLifetime = Duration(seconds: 900);
  static const maxFailedAttempts = 5;
  static const failureWindowSeconds = 900;
  static const grantLifetime = Duration(seconds: 600);

  /// Failure switches for tests.
  bool authServiceDown = false;
  bool authErrorOnNextAuthenticated = false;
  bool rotateOnAuthenticated = false;
  bool otpServiceDown = false;

  // ---- clock -------------------------------------------------------------

  DateTime _now;
  DateTime get now => _now;
  void advance(Duration by) => _now = _now.add(by);

  // ---- observable state --------------------------------------------------

  final List<RecordedCall> calls = [];
  final List<String> cookieEvents = [];
  final List<SentCode> sentCodes = [];

  String? get lastCode => sentCodes.isEmpty ? null : sentCodes.last.code;
  String? get lastChallengeId =>
      sentCodes.isEmpty ? null : sentCodes.last.challengeId;

  bool get signedIn => _authToken != null;
  String? get authToken => _authToken;
  int get rotations => _rotations;
  String? get flowNonce => _flowNonce;
  bool get rememberCookie => _remember;

  void dropFlowCookie() => _flowNonce = null;
  void clearSessionCookies() {
    _authToken = null;
    _sessionPlayer = null;
  }

  /// Server side revocation (securityVersion bump): the next authenticated
  /// call is a 401 `SESSION_INVALID`.
  void revokeSession() {
    _authToken = null;
    _sessionPlayer = null;
  }

  List<RecordedCall> callsTo(String action) =>
      calls.where((call) => call.action == action).toList();

  FakeAccount addAccount({
    required String userName,
    String mobile = '',
    String email = '',
    required String password,
    bool isActive = true,
    bool mustChangePassword = false,
    bool mobileVerified = true,
    bool emailVerified = true,
  }) {
    final account = FakeAccount(
      id: _accounts.length + 1,
      userName: userName,
      mobile: mobile,
      email: email,
      password: password,
      isActive: isActive,
      mustChangePassword: mustChangePassword,
      mobileVerified: mobile.isNotEmpty && mobileVerified,
      emailVerified: email.isNotEmpty && emailVerified,
    );
    _accounts.add(account);
    return account;
  }

  FakeAccount? accountByUserName(String userName) {
    for (final account in _accounts) {
      if (account.userName == userName) return account;
    }
    return null;
  }

  int get accountCount => _accounts.length;

  // ---- private state -----------------------------------------------------

  final List<FakeAccount> _accounts = [];
  final List<_Attempt> _attempts = [];
  final Map<String, _Ticket> _tickets = {};
  final Map<String, DateTime> _lastSend = {};
  final Map<String, int> _ipCounts = {};
  DateTime? _ipWindowStart;
  int _guid = 0;
  int _codeCounter = 0;
  int _tokenCounter = 0;
  int _rotations = 0;
  String? _flowNonce;
  DateTime? _flowExpires;
  String? _authToken;
  int? _sessionPlayer;
  bool _remember = false;
  final Map<String, _Progress> _progress = {};

  // ---- transport ---------------------------------------------------------

  @override
  Future<JsonHttpResponse> send({
    required Uri uri,
    required JsonMethod method,
    Map<String, String> headers = const {},
    Object? body,
    Duration? timeout,
    void Function(void Function() abort)? attachAbort,
  }) async {
    final lower = {
      for (final entry in headers.entries) entry.key.toLowerCase(): entry.value,
    };
    final action = _action(uri);
    Map<String, Object?> data = const {};
    if (body is String && body.isNotEmpty) {
      final decoded = jsonDecode(body);
      if (decoded is Map) data = Map<String, Object?>.from(decoded);
    } else if (body is Map) {
      data = Map<String, Object?>.from(body);
    }
    calls.add(RecordedCall(method, action, data, lower));
    try {
      return _route(action, method, data, lower);
    } on _Reply catch (reply) {
      return reply.response;
    }
  }

  static String _action(Uri uri) {
    final segments = uri.pathSegments;
    for (var i = 0; i < segments.length; i++) {
      if (segments[i] == 'general' || segments[i] == 'player') {
        return segments.sublist(i).join('/');
      }
    }
    return uri.path;
  }

  JsonHttpResponse _route(
    String action,
    JsonMethod method,
    Map<String, Object?> body,
    Map<String, String> headers,
  ) {
    switch (action) {
      case 'general/auth/Me':
        return _me();
      case 'general/auth/Logout':
        return _logout();
      case 'player/profile/Mine':
        return _mine();
    }
    // Model binding runs before the action: a malformed Guid is a 400 with
    // an aggregated message and no `errorCode` (audit 07 §4).
    for (final key in const ['challengeId', 'requestId']) {
      final value = body[key];
      if (value is String && !_guidShape.hasMatch(value)) {
        return _fail(400, null);
      }
    }
    _guardPreAuth(headers);
    switch (action) {
      case 'general/auth/ResolvePlayerIdentifier':
        return _resolve(body);
      case 'general/auth/PlayerLogin':
        return _playerLogin(body);
      case 'general/auth/SendPlayerLoginCode':
        return _sendLoginCode(body);
      case 'general/auth/ChangeInitialPassword':
        return _changeInitialPassword(body);
      case 'general/auth/CheckPlayerPassword':
        return _ok(_evaluate(_str(body, 'password')).toJson());
      case 'general/auth/SendPlayerPasswordResetCode':
        return _sendResetCode(body);
      case 'general/auth/VerifyPlayerPasswordResetCode':
        return _verifyResetCode(body);
      case 'general/auth/ResetPlayerPassword':
        return _resetPassword(body);
      case 'general/player-registration/SendCode':
        return _registrationSend(body);
      case 'general/player-registration/VerifyCode':
        return _registrationVerify(body);
      case 'general/player-registration/CheckUserName':
        return _checkUserName(body, ideas: false);
      case 'general/player-registration/SuggestUserNames':
        return _checkUserName(body, ideas: true);
      case 'general/player-registration/SaveUserName':
        return _saveUserName(body);
      case 'general/player-registration/SavePassword':
        return _savePassword(body);
      case 'general/player-registration/Current':
        return _current();
      case 'general/player-registration/Complete':
        return _complete(body);
    }
    return _fail(404, null);
  }

  // ---- guard, flow cookie, limits ----------------------------------------

  void _guardPreAuth(Map<String, String> headers) {
    final origin = headers['origin'];
    final originOk = !requireOrigin
        ? origin == null || allowedOrigins.contains(origin)
        : origin != null && allowedOrigins.contains(origin);
    if (!originOk || headers['x-player-auth'] != '1') {
      throw _Reply(_fail(403, 'ORIGIN_OR_CSRF_REJECTED'));
    }
    _flow();
    final budget = ipBudget;
    if (budget != null) {
      final start = _ipWindowStart;
      if (start == null || !_now.isBefore(start.add(flowLifetime))) {
        _ipWindowStart = _now;
        _ipCounts.clear();
      }
      final used = (_ipCounts['ip'] ?? 0) + 1;
      _ipCounts['ip'] = used;
      if (used > budget) {
        final left = _ipWindowStart!
            .add(flowLifetime)
            .difference(_now)
            .inSeconds
            .clamp(1, flowLifetime.inSeconds);
        throw _Reply(_fail(429, 'PLAYER_RATE_LIMIT', retryAfter: left));
      }
    }
  }

  /// The `PlayerPreAuth` cookie: minted when missing or after 900 s.
  String _flow() {
    final expires = _flowExpires;
    if (_flowNonce == null || expires == null || !_now.isBefore(expires)) {
      _flowNonce = 'flow-${++_guid}';
      _flowExpires = _now.add(flowLifetime);
      cookieEvents.add('set:PlayerPreAuth');
    }
    return _flowNonce!;
  }

  // ---- identity ----------------------------------------------------------

  _Identity _parseIdentifier(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty || text.length > 320) {
      throw _Reply(_fail(400, 'INVALID_PLAYER_IDENTIFIER'));
    }
    final mobile = normalizeMobile(text);
    if (mobile != null) return _Identity(1, mobile);
    if (text.contains('@')) {
      final lowered = text.toLowerCase();
      final parts = lowered.split('@');
      final valid =
          parts.length == 2 &&
          parts[0].isNotEmpty &&
          parts[1].length >= 3 &&
          parts[1].contains('.') &&
          !parts[1].startsWith('.') &&
          !parts[1].endsWith('.') &&
          !parts[1].contains('..') &&
          !lowered.contains(' ');
      if (!valid) throw _Reply(_fail(400, 'INVALID_PLAYER_IDENTIFIER'));
      return _Identity(2, lowered);
    }
    final name = text.toLowerCase();
    if (RegExp(r'^[a-z0-9_.]{3,100}$').hasMatch(name)) {
      return _Identity(3, name);
    }
    throw _Reply(_fail(400, 'INVALID_PLAYER_IDENTIFIER'));
  }

  /// Backend `MobileNumber.Normalize`: strips separators, Persian and Arabic
  /// digits to ASCII, `+98`, `0098`, `98` (only when 12 chars) and a leading
  /// `0`; the result is `9` plus nine digits.
  static String? normalizeMobile(String raw) {
    var text = String.fromCharCodes(
      raw.runes.map(
        (r) => r >= 0x06f0 && r <= 0x06f9
            ? r - 0x06f0 + 0x30
            : r >= 0x0660 && r <= 0x0669
            ? r - 0x0660 + 0x30
            : r,
      ),
    ).replaceAll(RegExp(r'[\s\-()]'), '');
    if (text.startsWith('+98')) {
      text = text.substring(3);
    } else if (text.startsWith('0098')) {
      text = text.substring(4);
    } else if (text.startsWith('98') && text.length == 12) {
      text = text.substring(2);
    } else if (text.startsWith('0')) {
      text = text.substring(1);
    }
    return RegExp(r'^9[0-9]{9}$').hasMatch(text) ? text : null;
  }

  List<FakeAccount> _matching(_Identity id, {required bool forResolve}) {
    return _accounts.where((a) {
      switch (id.kind) {
        case 1:
          return a.mobile == id.value;
        case 2:
          return a.email == id.value && a.emailVerified;
        default:
          return a.userName == id.value;
      }
    }).toList();
  }

  FakeAccount? _single(_Identity id) {
    final found = _matching(id, forResolve: false);
    if (found.length > 1) {
      throw _Reply(_fail(409, 'PLAYER_IDENTIFIER_AMBIGUOUS'));
    }
    return found.isEmpty ? null : found.first;
  }

  JsonHttpResponse _resolve(Map<String, Object?> body) {
    final id = _parseIdentifier(_str(body, 'identifier'));
    final account = _single(id);
    if (account == null || (id.kind == 2 && !account.isActive)) {
      return _ok({
        'exists': false,
        'identifierKind': id.kind,
        'canUseOtp': false,
      });
    }
    final eligible = _otpEligible(account);
    final channel = _channelFor(account, id);
    return _ok({
      'exists': true,
      'identifierKind': id.kind,
      'canUseOtp': eligible,
      if (eligible) 'otpDestination': _mask(account, channel),
      if (eligible) 'otpChannel': channel,
    });
  }

  bool _otpEligible(FakeAccount a) =>
      a.isActive &&
      !a.mustChangePassword &&
      (a.mobileVerified || a.emailVerified);

  String _channelFor(FakeAccount a, _Identity id) {
    if (id.kind == 2 && a.emailVerified) return 'email';
    if (a.mobileVerified) return 'sms';
    return 'email';
  }

  String _mask(FakeAccount a, String channel) {
    if (channel == 'sms') {
      return '***${a.mobile.substring(a.mobile.length - 4)}';
    }
    return maskEmail(a.email);
  }

  static String maskEmail(String email) {
    final at = email.indexOf('@');
    return at <= 0 ? email : '${email[0]}***${email.substring(at)}';
  }

  // ---- password policy ---------------------------------------------------

  static final _letter = RegExp(r'\p{L}', unicode: true);
  static final _digit = RegExp(r'\p{Nd}', unicode: true);

  PasswordCheck _evaluate(String? password) {
    var length = 0;
    var unicode = true;
    final text = password ?? '';
    if (text.isNotEmpty) {
      if (text.length > 256) unicode = false;
      for (var i = 0; i < text.length && unicode; i++) {
        final unit = text.codeUnitAt(i);
        final high = unit >= 0xd800 && unit <= 0xdbff;
        final low = unit >= 0xdc00 && unit <= 0xdfff;
        if (high) {
          if (i + 1 >= text.length) {
            unicode = false;
          } else {
            final next = text.codeUnitAt(i + 1);
            if (next >= 0xdc00 && next <= 0xdfff) {
              i++;
            } else {
              unicode = false;
            }
          }
        } else if (low) {
          unicode = false;
        }
      }
      if (unicode) length = text.runes.length;
    }
    final characters = unicode && length >= 8 && length <= 128;
    final mixedCase =
        unicode &&
        RegExp(r'[A-Z]').hasMatch(text) &&
        RegExp(r'[a-z]').hasMatch(text);
    final runes = unicode
        ? text.runes.map(String.fromCharCode).toList()
        : <String>[];
    final number = unicode && runes.any(_digit.hasMatch);
    final symbol =
        unicode &&
        runes.any((c) => !_letter.hasMatch(c) && !_digit.hasMatch(c));
    final common =
        unicode &&
        text.isNotEmpty &&
        (commonPasswords.contains(text) || runes.toSet().length == 1);
    final score = [
      characters,
      mixedCase,
      number,
      symbol,
    ].where((v) => v).length;
    final accepted = score == 4 && !common;
    final level = !unicode || score < 3 || common
        ? 'Weak'
        : score == 4 && length >= 12
        ? 'Strong'
        : 'Good';
    return PasswordCheck(
      characters: characters,
      mixedCase: mixedCase,
      number: number,
      symbol: symbol,
      level: level,
      accepted: accepted,
    );
  }

  void _requirePolicy(String? password) {
    final check = _evaluate(password);
    if (!check.accepted) {
      throw _Reply(_fail(400, 'PASSWORD_RULE', data: check.toJson()));
    }
  }

  // ---- login -------------------------------------------------------------

  JsonHttpResponse _playerLogin(Map<String, Object?> body) {
    final method = body['method'];
    final flow = _flow();
    if (method == 1) {
      final hasIdentifier = body['identifier'] != null;
      final hasUserName = body['userName'] != null;
      final password = body['password'];
      if (hasIdentifier == hasUserName ||
          password is! String ||
          password.isEmpty ||
          password.length > 256 ||
          password.runes.length > 128 ||
          body['challengeId'] != null ||
          body['code'] != null) {
        return _fail(400, 'INVALID_LOGIN_REQUEST');
      }
      final id = _parseIdentifier(
        (hasIdentifier ? body['identifier'] : body['userName']) as String?,
      );
      final account = _single(id);
      if (account != null && account.lockedUntil != null) {
        if (_now.isBefore(account.lockedUntil!)) {
          return _fail(
            429,
            'PLAYER_RATE_LIMIT',
            retryAfter: account.lockedUntil!.difference(_now).inSeconds,
          );
        }
        account.lockedUntil = null;
        account.failures = 0;
      }
      if (account == null ||
          !account.isActive ||
          account.password != password) {
        if (account != null) {
          account.failures++;
          if (account.failures >= 5) {
            account.lockedUntil = _now.add(const Duration(seconds: 30));
            return _fail(429, 'PLAYER_RATE_LIMIT', retryAfter: 30);
          }
        }
        return _fail(401, 'INVALID_CREDENTIALS');
      }
      account.failures = 0;
      if (account.mustChangePassword) {
        final ticket = 'player.${_pad(++_guid, 43)}';
        _tickets[ticket] = _Ticket(account.id, flow, _now.add(grantLifetime));
        return _ok({
          'mustChangePassword': true,
          'changeTicket': ticket,
          'passwordChanged': false,
          'loginRequired': false,
        });
      }
      return _open(account, body['remember'] == true);
    }
    if (method == 2) {
      final challenge = _guidOrNull(body['challengeId']);
      final code = body['code'];
      if (body['identifier'] != null ||
          body['userName'] != null ||
          body['password'] != null ||
          challenge == null ||
          code is! String ||
          code.trim().isEmpty ||
          code.length > 32) {
        return _fail(400, 'INVALID_LOGIN_REQUEST');
      }
      final attempt = _byChallenge(challenge);
      if (attempt == null ||
          attempt.purpose != _Purpose.login ||
          attempt.flow != flow ||
          attempt.consumed ||
          !attempt.expires.isAfter(_now) ||
          attempt.playerId == null) {
        return _fail(400, 'INVALID_OR_EXPIRED_CODE');
      }
      final account = _accounts.firstWhere((a) => a.id == attempt.playerId);
      if (!account.isActive || account.mustChangePassword) {
        return _fail(400, 'INVALID_OR_EXPIRED_CODE');
      }
      final verdict = _verifyCode(attempt, code);
      if (verdict == _Verdict.tooMany) {
        return _fail(
          429,
          'PLAYER_RATE_LIMIT',
          retryAfter: failureWindowSeconds,
        );
      }
      if (verdict == _Verdict.invalid) {
        return _fail(400, 'INVALID_OR_EXPIRED_CODE');
      }
      if (!_isNewest(attempt)) return _fail(400, 'INVALID_OR_EXPIRED_CODE');
      attempt.consumed = true;
      return _open(account, body['remember'] == true);
    }
    return _fail(400, 'INVALID_LOGIN_METHOD');
  }

  JsonHttpResponse _open(FakeAccount account, bool remember) {
    _authToken = 'tok-${++_tokenCounter}';
    _sessionPlayer = account.id;
    _remember = remember;
    cookieEvents
      ..add('set:AuthToken')
      ..add('set:AuthRemember');
    return _ok({
      'mustChangePassword': false,
      'changeTicket': null,
      'passwordChanged': false,
      'loginRequired': false,
    });
  }

  JsonHttpResponse _changeInitialPassword(Map<String, Object?> body) {
    final flow = _flow();
    final ticketValue = _str(body, 'changeTicket');
    final ticket = ticketValue == null ? null : _tickets[ticketValue];
    if (ticketValue == null ||
        !ticketValue.startsWith('player.') ||
        ticket == null ||
        ticket.flow != flow ||
        ticket.used ||
        !ticket.expires.isAfter(_now)) {
      return _fail(400, 'INVALID_PASSWORD_GRANT');
    }
    final account = _accounts.firstWhere((a) => a.id == ticket.playerId);
    final password = _str(body, 'newPassword');
    _requirePolicy(password);
    if (password == account.password) {
      return _fail(400, 'PASSWORD_UNCHANGED');
    }
    ticket.used = true;
    account
      ..password = password!
      ..mustChangePassword = false;
    _open(account, body['remember'] == true);
    return _ok({
      'mustChangePassword': false,
      'changeTicket': null,
      'passwordChanged': true,
      'loginRequired': false,
    });
  }

  // ---- OTP core ----------------------------------------------------------

  JsonHttpResponse _sendLoginCode(Map<String, Object?> body) {
    final flow = _flow();
    final requestId = _guidOrNull(body['requestId']);
    final identifier = _str(body, 'identifier');
    final legacyMobile = _str(body, 'mobile') ?? '';
    if (requestId == null ||
        (identifier != null && legacyMobile.isNotEmpty) ||
        (identifier == null && normalizeMobile(legacyMobile) == null)) {
      return _fail(400, 'INVALID_CODE_REQUEST');
    }
    final id = identifier != null
        ? _parseIdentifier(identifier)
        : _Identity(1, normalizeMobile(legacyMobile)!);
    final account = _single(id);
    final eligible = account != null && _otpEligible(account);
    if (!eligible && identifier != null) {
      return _fail(403, 'PLAYER_OTP_UNAVAILABLE');
    }
    final channel = eligible ? _channelFor(account, id) : 'sms';
    final contact = eligible
        ? (channel == 'email' ? account.email : account.mobile)
        : id.value;
    return _send(
      requestId: requestId,
      flow: flow,
      purpose: _Purpose.login,
      contact: contact,
      email: channel == 'email',
      playerId: eligible ? account.id : null,
      deliver: eligible,
    );
  }

  /// Shared send path: requestId idempotency, a new attempt row that becomes
  /// the newest of the flow, the Notification cooldown, then the code.
  JsonHttpResponse _send({
    required String requestId,
    required String flow,
    required _Purpose purpose,
    required String contact,
    required bool email,
    required int? playerId,
    required bool deliver,
  }) {
    final existing = _attempts.where((a) => a.requestId == requestId);
    if (existing.isNotEmpty) {
      final a = existing.first;
      if (a.purpose != purpose ||
          a.flow != flow ||
          a.contact != contact ||
          a.emailChallenge != email) {
        return _fail(409, 'PLAYER_REQUEST_CONFLICT');
      }
      if (a.consumed || !a.expires.isAfter(_now)) {
        return _fail(400, 'INVALID_OR_EXPIRED_CODE');
      }
      return _codeResult(a);
    }
    if (otpServiceDown) return _fail(503, 'OTP_UNAVAILABLE');
    final attempt = _Attempt(
      requestId: requestId,
      challengeId: _newGuid(),
      flow: flow,
      purpose: purpose,
      contact: contact,
      emailChallenge: email,
      playerId: playerId,
      created: _now,
      expires: _now.add(
        otpLifetime < flowLifetime ? otpLifetime : flowLifetime,
      ),
      prefix: codePrefix,
      digits: codeDigits,
    );
    _attempts.add(attempt);
    if (!deliver) {
      // Neutral result for an ineligible destination: no code is sent.
      attempt.active = false;
      return _codeResult(attempt);
    }
    final key = '${purpose.name}:$contact';
    final last = _lastSend[key];
    if (last != null && _now.isBefore(last.add(resendCooldown))) {
      attempt.active = false;
      return _fail(
        429,
        'PLAYER_RATE_LIMIT',
        retryAfter: last.add(resendCooldown).difference(_now).inSeconds,
      );
    }
    // Sending deactivates every older challenge of the same scope.
    for (final older in _attempts) {
      if (!identical(older, attempt) &&
          older.flow == flow &&
          older.purpose == purpose &&
          older.contact == contact) {
        older.active = false;
      }
    }
    _lastSend[key] = _now;
    attempt.code =
        '$codePrefix${(10000 + _codeCounter++).toString().padLeft(codeDigits, '0')}';
    sentCodes.add(
      SentCode(
        contact: contact,
        purpose: purpose.name,
        code: attempt.code!,
        challengeId: attempt.challengeId,
      ),
    );
    return _codeResult(attempt);
  }

  JsonHttpResponse _codeResult(_Attempt a) => _ok({
    'challengeId': a.challengeId,
    'codePrefix': a.prefix,
    'codeDigits': a.digits,
    'expiresAtUtc': a.expires.toUtc().toIso8601String(),
    'resendAfterSeconds':
        (resendCooldown.inSeconds - _now.difference(a.created).inSeconds).clamp(
          0,
          resendCooldown.inSeconds,
        ),
  });

  /// Notification `Verify`: normalization, case-sensitive prefix, exact
  /// length, digits only. A malformed code counts as a failed attempt.
  _Verdict _verifyCode(_Attempt a, String raw) {
    if (a.failed >= maxFailedAttempts) return _Verdict.tooMany;
    if (!a.active || a.code == null) return _Verdict.invalid;
    final code = String.fromCharCodes(
      raw.trim().runes.map(
        (r) => r >= 0x06f0 && r <= 0x06f9
            ? r - 0x06f0 + 0x30
            : r >= 0x0660 && r <= 0x0669
            ? r - 0x0660 + 0x30
            : r,
      ),
    );
    final wellFormed =
        code.startsWith(a.prefix) &&
        code.length == a.prefix.length + a.digits &&
        RegExp(r'^[0-9]+$').hasMatch(code.substring(a.prefix.length));
    if (!wellFormed || code != a.code) {
      a.failed++;
      if (a.failed >= maxFailedAttempts) {
        a.active = false;
        return _Verdict.tooMany;
      }
      return _Verdict.invalid;
    }
    a.active = false;
    return _Verdict.verified;
  }

  _Attempt? _byChallenge(String challenge) {
    for (final a in _attempts) {
      if (a.challengeId == challenge) return a;
    }
    return null;
  }

  bool _isNewest(_Attempt attempt) {
    final index = _attempts.indexOf(attempt);
    return !_attempts.skip(index + 1).any((a) => a.flow == attempt.flow);
  }

  // ---- password reset ----------------------------------------------------

  JsonHttpResponse _sendResetCode(Map<String, Object?> body) {
    final flow = _flow();
    final identifier = _str(body, 'identifier') ?? _str(body, 'mobile');
    final requestId = _guidOrNull(body['requestId']);
    final id = _parseIdentifier(identifier);
    if (id.kind == 3) return _fail(400, 'RESET_CONTACT_REQUIRED');
    if (requestId == null) return _fail(400, 'INVALID_CODE_REQUEST');
    final masked = id.kind == 1
        ? '***${id.value.substring(id.value.length - 4)}'
        : maskEmail(id.value);
    final account = _single(id);
    if (account != null && _otpEligible(account)) {
      // Every send failure (cooldown, conflict) is swallowed: always 200.
      _send(
        requestId: requestId,
        flow: flow,
        purpose: _Purpose.reset,
        contact: id.value,
        email: id.kind == 2,
        playerId: account.id,
        deliver: true,
      );
    }
    return _ok({'maskedDestination': masked});
  }

  JsonHttpResponse _verifyResetCode(Map<String, Object?> body) {
    final flow = _flow();
    final id = _parseIdentifier(_str(body, 'identifier'));
    final code = _str(body, 'code');
    if (id.kind == 3 || code == null || code.trim().isEmpty) {
      return _fail(400, 'RESET_CODE_INVALID');
    }
    final candidates = _attempts.where(
      (a) =>
          a.purpose == _Purpose.reset &&
          a.flow == flow &&
          a.contact == id.value &&
          !a.consumed,
    );
    if (candidates.isEmpty) return _fail(400, 'RESET_CODE_INVALID');
    final attempt = candidates.last;
    if (!attempt.expires.isAfter(_now)) {
      return _fail(400, 'RESET_CODE_INVALID');
    }
    final verdict = _verifyCode(attempt, code);
    if (verdict == _Verdict.tooMany) {
      return _fail(429, 'PLAYER_RATE_LIMIT', retryAfter: failureWindowSeconds);
    }
    if (verdict == _Verdict.invalid) return _fail(400, 'RESET_CODE_INVALID');
    attempt.consumed = true;
    final ticket = 'reset.${_pad(++_guid, 43)}';
    _tickets[ticket] = _Ticket(
      attempt.playerId!,
      flow,
      _now.add(grantLifetime),
    );
    return _ok({'ticket': ticket});
  }

  JsonHttpResponse _resetPassword(Map<String, Object?> body) {
    final flow = _flow();
    final value = _str(body, 'ticket');
    final ticket = value == null ? null : _tickets[value];
    if (value == null ||
        !value.startsWith('reset.') ||
        ticket == null ||
        ticket.flow != flow ||
        ticket.used ||
        !ticket.expires.isAfter(_now)) {
      return _fail(400, 'RESET_TICKET_INVALID');
    }
    final password = _str(body, 'newPassword');
    _requirePolicy(password);
    ticket.used = true;
    final account = _accounts.firstWhere((a) => a.id == ticket.playerId);
    account
      ..password = password!
      ..mustChangePassword = false
      ..failures = 0
      ..lockedUntil = null;
    _open(account, body['remember'] == true);
    return _ok({
      'mustChangePassword': false,
      'changeTicket': null,
      'passwordChanged': true,
      'loginRequired': false,
    });
  }

  // ---- registration ------------------------------------------------------

  JsonHttpResponse _registrationSend(Map<String, Object?> body) {
    final flow = _flow();
    final requestId = _guidOrNull(body['requestId']);
    final identifier = _str(body, 'identifier');
    final mobileField = _str(body, 'mobile');
    if (requestId == null) {
      return _fail(400, 'REGISTRATION_CONTACT_REQUIRED');
    }
    late final String contact;
    late final bool email;
    if (identifier != null) {
      final id = _parseIdentifier(identifier);
      if (id.kind == 3) return _fail(400, 'REGISTRATION_CONTACT_REQUIRED');
      contact = id.value;
      email = id.kind == 2;
    } else {
      final mobile = mobileField == null ? null : normalizeMobile(mobileField);
      if (mobile == null) {
        return _fail(400, 'REGISTRATION_CONTACT_REQUIRED');
      }
      contact = mobile;
      email = false;
    }
    final taken = email
        ? _accounts.any((a) => a.email == contact && a.emailVerified)
        : _accounts.any((a) => a.mobile == contact);
    if (taken) return _fail(409, 'PLAYER_CONTACT_REGISTERED');
    final result = _send(
      requestId: requestId,
      flow: flow,
      purpose: _Purpose.registration,
      contact: contact,
      email: email,
      playerId: null,
      deliver: true,
    );
    if (result.status == 200) {
      final attempt = _attempts.firstWhere((a) => a.requestId == requestId);
      _progress[flow] = _Progress(attempt.challengeId, contact, email)
        ..step = 1;
    }
    return result;
  }

  JsonHttpResponse _registrationVerify(Map<String, Object?> body) {
    final flow = _flow();
    final challenge = _guidOrNull(body['challengeId']);
    final code = _str(body, 'code');
    if (challenge == null ||
        code == null ||
        code.trim().isEmpty ||
        code.length > 32) {
      return _fail(400, 'INVALID_OR_EXPIRED_CODE');
    }
    final attempt = _byChallenge(challenge);
    if (attempt == null ||
        attempt.purpose != _Purpose.registration ||
        attempt.flow != flow ||
        attempt.consumed ||
        !attempt.expires.isAfter(_now) ||
        !_isNewest(attempt)) {
      return _fail(400, 'INVALID_OR_EXPIRED_CODE');
    }
    if (attempt.verified) {
      if (attempt.emailChallenge) _finishEmail(attempt);
      return _ok(null);
    }
    final verdict = _verifyCode(attempt, code);
    if (verdict == _Verdict.tooMany) {
      return _fail(429, 'PLAYER_RATE_LIMIT', retryAfter: failureWindowSeconds);
    }
    if (verdict == _Verdict.invalid) {
      return _fail(400, 'INVALID_OR_EXPIRED_CODE');
    }
    attempt.verified = true;
    attempt.expires = _now.add(grantLifetime);
    final progress = _progress[flow];
    if (progress != null && !attempt.emailChallenge) progress.step = 2;
    if (attempt.emailChallenge) _finishEmail(attempt);
    return _ok(null);
  }

  /// A registration proof: a verified phone attempt, or any email draft.
  _Attempt _proof(Object? challengeValue) {
    final flow = _flow();
    final challenge = _guidOrNull(challengeValue);
    final attempt = challenge == null ? null : _byChallenge(challenge);
    final ok =
        attempt != null &&
        attempt.purpose == _Purpose.registration &&
        (attempt.emailChallenge || attempt.verified) &&
        attempt.flow == flow &&
        !attempt.consumed &&
        attempt.expires.isAfter(_now) &&
        _isNewest(attempt);
    if (!ok) throw _Reply(_fail(400, 'INVALID_OR_EXPIRED_CODE'));
    return attempt;
  }

  static bool validRegistrationUserName(String? name) =>
      name != null && RegExp(r'^[a-z][a-z0-9]{2,15}$').hasMatch(name);

  JsonHttpResponse _checkUserName(
    Map<String, Object?> body, {
    required bool ideas,
  }) {
    if (ideas) {
      if (_guidOrNull(body['challengeId']) == null) {
        return _fail(400, 'INVALID_REGISTRATION_REQUEST');
      }
      _proof(body['challengeId']);
      var stem = (_str(body, 'seed') ?? '')
          .trim()
          .toLowerCase()
          .replaceAll(RegExp('[^a-z0-9]'), '')
          .replaceFirst(RegExp(r'^[0-9]+'), '');
      if (stem.length > 12) stem = stem.substring(0, 12);
      if (stem.length < 3) stem = 'player';
      return _ok({'available': false, 'suggestions': _freeNames(stem, 1)});
    }
    final name = _str(body, 'userName')?.trim().toLowerCase();
    if (_guidOrNull(body['challengeId']) == null ||
        !validRegistrationUserName(name)) {
      return _fail(400, 'INVALID_REGISTRATION_REQUEST');
    }
    _proof(body['challengeId']);
    return _ok({
      'available': accountByUserName(name!) == null,
      'suggestions': _freeNames(name, 1),
    });
  }

  List<String> _freeNames(String stem, int from) {
    final names = <String>[];
    for (var n = from; names.length < 3 && n < from + 999; n++) {
      final suffix = '$n';
      final base = stem.length + suffix.length <= 16
          ? stem
          : stem.substring(0, 16 - suffix.length);
      final candidate = '$base$suffix';
      if (candidate != stem &&
          validRegistrationUserName(candidate) &&
          accountByUserName(candidate) == null) {
        names.add(candidate);
      }
    }
    return names;
  }

  JsonHttpResponse _saveUserName(Map<String, Object?> body) {
    final name = _str(body, 'userName')?.trim().toLowerCase();
    if (_guidOrNull(body['challengeId']) == null ||
        !validRegistrationUserName(name)) {
      return _fail(400, 'INVALID_REGISTRATION_REQUEST');
    }
    final attempt = _proof(body['challengeId']);
    if (accountByUserName(name!) != null) {
      return _fail(409, 'PLAYER_IDENTITY_TAKEN_OR_PROOF_USED');
    }
    attempt.userName = name;
    final progress = _progress[attempt.flow];
    if (progress != null && progress.challengeId == attempt.challengeId) {
      progress
        ..userName = name
        ..step = 3;
    }
    return _ok(null);
  }

  JsonHttpResponse _savePassword(Map<String, Object?> body) {
    if (_guidOrNull(body['challengeId']) == null) {
      return _fail(400, 'INVALID_REGISTRATION_REQUEST');
    }
    final attempt = _proof(body['challengeId']);
    if (!attempt.emailChallenge) {
      return _fail(400, 'INVALID_REGISTRATION_REQUEST');
    }
    final password = _str(body, 'password');
    _requirePolicy(password);
    final avatar = body['idAvatar'];
    if (avatar is int && (avatar < 1 || avatar > 10)) {
      return _fail(400, 'INVALID_AVATAR');
    }
    if (attempt.userName == null) {
      return _fail(400, 'INVALID_REGISTRATION_REQUEST');
    }
    attempt
      ..password = password
      ..avatar = avatar is int ? avatar : 1;
    final progress = _progress[attempt.flow];
    if (progress != null && progress.challengeId == attempt.challengeId) {
      progress.step = 4;
    }
    return _ok(null);
  }

  JsonHttpResponse _current() {
    final flow = _flow();
    final progress = _progress[flow];
    if (progress == null) {
      return _ok({'found': false, 'resendAfterSeconds': 0, 'expired': false});
    }
    final attempt = _byChallenge(progress.challengeId);
    final expired =
        attempt == null ||
        attempt.consumed ||
        !attempt.expires.isAfter(_now) ||
        !_isNewest(attempt);
    final expires = attempt?.expires ?? _now;
    return _ok({
      'found': true,
      'step': progress.step,
      'mobileMasked': progress.email
          ? null
          : '***${progress.contact.substring(progress.contact.length - 4)}',
      'emailMasked': progress.email ? maskEmail(progress.contact) : null,
      'userName': progress.userName,
      'challengeId': progress.challengeId,
      'codePrefix': attempt?.prefix,
      'codeDigits': attempt?.digits,
      'expiresAtUtc': currentExpiryAsLocal
          ? expires
                .add(const Duration(hours: 3, minutes: 30))
                .toIso8601String()
                .replaceFirst('Z', '')
          : expires.toUtc().toIso8601String(),
      'resendAfterSeconds': attempt == null
          ? 0
          : (resendCooldown.inSeconds -
                    _now.difference(attempt.created).inSeconds)
                .clamp(0, resendCooldown.inSeconds),
      'expired': expired,
    });
  }

  JsonHttpResponse _complete(Map<String, Object?> body) {
    final flow = _flow();
    final challenge = _guidOrNull(body['challengeId']);
    final attempt = challenge == null ? null : _byChallenge(challenge);
    if (attempt == null ||
        attempt.purpose != _Purpose.registration ||
        !(attempt.emailChallenge || attempt.verified) ||
        attempt.flow != flow ||
        (!attempt.consumed && !attempt.expires.isAfter(_now))) {
      return _fail(400, 'INVALID_OR_EXPIRED_CODE');
    }
    if (attempt.userName == null) {
      return _fail(400, 'INVALID_REGISTRATION_REQUEST');
    }
    if (attempt.consumed) {
      return _ok({'registered': true, 'loginRequired': true});
    }
    if (!_isNewest(attempt)) return _fail(400, 'INVALID_OR_EXPIRED_CODE');
    if (attempt.emailChallenge) {
      if (_finishEmail(attempt)) {
        return _ok({'registered': true, 'loginRequired': true});
      }
      return _fail(400, 'INVALID_REGISTRATION_REQUEST');
    }
    final password = _str(body, 'password');
    _requirePolicy(password);
    final avatar = body['idAvatar'];
    if (avatar is int && (avatar < 1 || avatar > 10)) {
      return _fail(400, 'INVALID_AVATAR');
    }
    if (accountByUserName(attempt.userName!) != null) {
      return _fail(409, 'PLAYER_IDENTITY_TAKEN_OR_PROOF_USED');
    }
    final account = addAccount(
      userName: attempt.userName!,
      mobile: attempt.contact,
      password: password!,
    )..avatar = avatar is int ? avatar : 1;
    attempt
      ..consumed = true
      ..playerId = account.id;
    final progress = _progress[flow];
    if (progress != null) progress.step = 4;
    return _ok({'registered': true, 'loginRequired': true});
  }

  /// The email account is created at verify time from the saved draft. A
  /// resend starts a new attempt without the draft, so nothing is created
  /// until the name and password are saved again (audit B-AUTH-06).
  bool _finishEmail(_Attempt attempt) {
    if (attempt.consumed && attempt.playerId != null) return true;
    if (attempt.userName == null ||
        attempt.password == null ||
        attempt.avatar == null ||
        !attempt.verified) {
      return false;
    }
    if (accountByUserName(attempt.userName!) != null) {
      throw _Reply(_fail(409, 'PLAYER_IDENTITY_TAKEN_OR_PROOF_USED'));
    }
    final account = addAccount(
      userName: attempt.userName!,
      email: attempt.contact,
      password: attempt.password!,
    )..avatar = attempt.avatar!;
    attempt
      ..consumed = true
      ..playerId = account.id;
    return true;
  }

  // ---- authenticated -----------------------------------------------------

  JsonHttpResponse _authenticated(JsonHttpResponse Function(FakeAccount) ok) {
    if (authServiceDown) {
      return _fail(503, 'AUTH_UNAVAILABLE', retryAfter: 5);
    }
    if (authErrorOnNextAuthenticated) {
      authErrorOnNextAuthenticated = false;
      return _fail(401, 'AUTH_ERROR');
    }
    final player = _sessionPlayer;
    if (_authToken == null || player == null) {
      return _fail(401, 'SESSION_INVALID');
    }
    if (rotateOnAuthenticated) {
      _authToken = 'tok-${++_tokenCounter}';
      _rotations++;
      cookieEvents.add('rotate:AuthToken');
    }
    return ok(_accounts.firstWhere((a) => a.id == player));
  }

  JsonHttpResponse _me() => _authenticated(
    (a) => _ok({
      'id': a.id,
      'securityVersion': 1,
      'userType': 4,
      'fullName': a.userName,
      'isSuperAdmin': false,
      'roleGrants': const <Object?>[],
    }),
  );

  JsonHttpResponse _mine() => _authenticated(
    (a) => _ok({'userName': a.userName, 'idAvatar': a.avatar}),
  );

  JsonHttpResponse _logout() {
    if (_authToken != null) cookieEvents.add('clear:AuthToken');
    _authToken = null;
    _sessionPlayer = null;
    return _ok(null);
  }

  // ---- envelope ----------------------------------------------------------

  JsonHttpResponse _ok(Object? data) => JsonHttpResponse(
    status: 200,
    body: jsonEncode({
      'status': 200,
      'data': data,
      'message': null,
      'errorCode': null,
    }),
  );

  JsonHttpResponse _fail(
    int status,
    String? code, {
    int? retryAfter,
    Object? data,
  }) => JsonHttpResponse(
    status: status,
    body: jsonEncode({
      'status': status,
      'data': data,
      'message': code == null ? 'request failed' : 'generic failure',
      'errorCode': code,
    }),
    headers: {if (retryAfter != null) 'retry-after': '$retryAfter'},
  );

  // ---- helpers -----------------------------------------------------------

  static String? _str(Map<String, Object?> body, String key) {
    final value = body[key];
    return value is String ? value : null;
  }

  static String _pad(int value, int length) =>
      value.toString().padLeft(length, 'a');

  String _newGuid() {
    final n = (++_guid).toRadixString(16).padLeft(12, '0');
    return '00000000-0000-4000-8000-$n';
  }

  static final _guidShape = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  static String? _guidOrNull(Object? value) {
    if (value is! String || !_guidShape.hasMatch(value)) return null;
    if (value == '00000000-0000-0000-0000-000000000000') return null;
    return value.toLowerCase();
  }
}

// ---- public value types ----------------------------------------------------

final class FakeAccount {
  FakeAccount({
    required this.id,
    required this.userName,
    required this.mobile,
    required this.email,
    required this.password,
    required this.isActive,
    required this.mustChangePassword,
    required this.mobileVerified,
    required this.emailVerified,
  });

  final int id;
  final String userName;
  final String mobile;
  final String email;
  String password;
  bool isActive;
  bool mustChangePassword;
  bool mobileVerified;
  bool emailVerified;
  int avatar = 1;
  int failures = 0;
  DateTime? lockedUntil;
}

final class RecordedCall {
  const RecordedCall(this.method, this.action, this.body, this.headers);

  final JsonMethod method;
  final String action;
  final Map<String, Object?> body;
  final Map<String, String> headers;
}

final class SentCode {
  const SentCode({
    required this.contact,
    required this.purpose,
    required this.code,
    required this.challengeId,
  });

  final String contact;
  final String purpose;
  final String code;
  final String challengeId;
}

final class PasswordCheck {
  const PasswordCheck({
    required this.characters,
    required this.mixedCase,
    required this.number,
    required this.symbol,
    required this.level,
    required this.accepted,
  });

  final bool characters;
  final bool mixedCase;
  final bool number;
  final bool symbol;
  final String level;
  final bool accepted;

  Map<String, Object?> toJson() => {
    'characters': characters,
    'mixedCase': mixedCase,
    'number': number,
    'symbol': symbol,
    'level': level,
    'accepted': accepted,
  };
}

// ---- private types ---------------------------------------------------------

enum _Purpose { login, registration, reset }

enum _Verdict { verified, invalid, tooMany }

final class _Identity {
  const _Identity(this.kind, this.value);
  final int kind;
  final String value;
}

final class _Ticket {
  _Ticket(this.playerId, this.flow, this.expires);
  final int playerId;
  final String flow;
  final DateTime expires;
  bool used = false;
}

final class _Progress {
  _Progress(this.challengeId, this.contact, this.email);
  final String challengeId;
  final String contact;
  final bool email;
  int step = 1;
  String? userName;
}

final class _Attempt {
  _Attempt({
    required this.requestId,
    required this.challengeId,
    required this.flow,
    required this.purpose,
    required this.contact,
    required this.emailChallenge,
    required this.playerId,
    required this.created,
    required this.expires,
    required this.prefix,
    required this.digits,
  });

  final String requestId;
  final String challengeId;
  final String flow;
  final _Purpose purpose;
  final String contact;
  final bool emailChallenge;
  int? playerId;
  final DateTime created;
  DateTime expires;
  final String prefix;
  final int digits;
  String? code;
  bool active = true;
  int failed = 0;
  bool consumed = false;
  bool verified = false;
  String? userName;
  String? password;
  int? avatar;
}

/// Control-flow carrier for early replies from helpers.
final class _Reply implements Exception {
  const _Reply(this.response);
  final JsonHttpResponse response;
}
