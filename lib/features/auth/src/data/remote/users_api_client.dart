import 'dart:convert';
import 'dart:math';

import 'package:mygame_p2e/core/diagnostics/agent_debug_log.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/backend/json_transport.dart';

import '../../domain/identifier.dart';
import '../../domain/models.dart';
import '../sources.dart';
import 'users_time.dart';

/// Cold-start registration still on the server (D-154). Not a signed-in session.
final class RegistrationResume {
  const RegistrationResume({
    required this.step,
    required this.maskedMobile,
    this.userName = '',
    this.challenge,
  });

  /// `PlayerRegistrationStep` the player last COMPLETED: 1 code sent, 2 code
  /// verified, 3 username saved, 4 account created (D-461).
  final int step;
  final String maskedMobile;
  final String userName;
  final OtpChallengeDto? challenge;
}

/// D-152: the player panel's UsersService calls. No endpoint is added.
///
/// Success is HTTP 2xx and envelope `status` in 2xx. Cookies stay on the
/// transport client. This object only remembers challenge ids for this process.
/// Passwords are arguments of one call and are not fields.
final class UsersApiClient {
  UsersApiClient({
    required this.base,
    required this.transport,
    this.origin = '',
    this.clearSession = _noop,
    this.nextRequestId,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// OTP and login calls. Other reads keep the transport default (D-154).
  static const authTimeout = Duration(seconds: 45);

  final Uri base;

  /// Browser origin the Users policy allow-lists (D-153). Empty omits the header.
  final String origin;
  final JsonHttpTransport transport;
  final Future<void> Function() clearSession;

  /// Test seam. Production leaves this null and generates an id.
  final String Function()? nextRequestId;

  static Future<void> _noop() async {}

  String? registrationChallengeId;
  String? changeTicket;
  bool? identifierExists;
  bool? canUseOtp;
  String? wireIdentifier;
  String? maskedDestination;
  // D-486: every sign-in is remembered.
  bool remember = true;
  final _prefixes = <String, String>{};
  final _purposes = <String, String>{};

  /// When each challenge's code stops being valid. A code is not sent after
  /// that moment: the server would only refuse it (D-461).
  final _expiries = <String, DateTime>{};
  final _requestIds = <String, String>{};

  static const _playerAuth = '1';

  Uri _uri(String path) {
    final root = base.path.endsWith('/') ? base.path : '${base.path}/';
    return base.replace(path: '$root$path');
  }

  /// Same id until that SendCode succeeds. A new id starts only after HTTP 2xx.
  String _stableRequestId(String path) => _requestIds[path] ??= _requestId();

  String _requestId() {
    final supplied = nextRequestId?.call();
    if (supplied != null && supplied.isNotEmpty) return supplied;
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  /// National mobile `9xxxxxxxxx`. The panel sends that form to SendCode.
  static String wirePhone(String e164) {
    const prefix = '+98';
    if (e164.startsWith(prefix) && e164.length == prefix.length + 10) {
      return e164.substring(prefix.length);
    }
    return e164;
  }

  Future<PhoneStatusDto> resolvePhone(
    String e164,
    AuthCancellation? cancellation,
  ) async {
    final wire = wirePhone(e164);
    final data = await _data(
      JsonMethod.post,
      'general/auth/ResolvePlayerIdentifier',
      {'identifier': wire},
      cancellation,
    );
    return PhoneStatusDto(_rememberIdentifier(wire, data));
  }

  Future<EmailStatusDto> resolveEmail(
    String email,
    AuthCancellation? cancellation,
  ) async {
    final data = await _data(
      JsonMethod.post,
      'general/auth/ResolvePlayerIdentifier',
      {'identifier': email},
      cancellation,
    );
    final status = _rememberIdentifier(email, data);
    return EmailStatusDto(
      status != PhoneAccountStatus.notRegistered,
      canUseCode: status == PhoneAccountStatus.registeredWithPasswordAndCode,
    );
  }

  Future<OtpChallengeDto> sendPhoneCode(
    String e164,
    bool rememberDevice,
    AuthCancellation? cancellation,
  ) async {
    remember = rememberDevice;
    final wire = wireIdentifier ?? wirePhone(e164);
    // #region agent log
    agentDebugLog(
      location: 'users_api_client.dart:sendPhoneCode',
      message: 'otp send path chosen',
      hypothesisId: 'H3',
      data: {
        'exists': identifierExists,
        'canUseOtp': canUseOtp,
        'wireLen': wire.length,
        'asciiWire': wire.codeUnits.every((c) => c < 128),
        'registrationPath': identifierExists == false,
      },
    );
    // #endregion
    try {
      if (identifierExists == false) {
        return await _registrationCode(wire, cancellation);
      }
      return await _loginCode(wire, cancellation);
    } on AuthDataException catch (error) {
      // #region agent log
      agentDebugLog(
        location: 'users_api_client.dart:sendPhoneCode',
        message: 'otp send failed',
        hypothesisId: 'H1',
        data: {'fault': error.fault.name},
      );
      // #endregion
      rethrow;
    }
  }

  Future<OtpChallengeDto> sendLoginCode(
    String identifier,
    bool rememberDevice,
    AuthCancellation? cancellation,
  ) async {
    remember = rememberDevice;
    wireIdentifier = identifier;
    return _loginCode(identifier, cancellation);
  }

  Future<void> verifyLoginCode(
    String challengeId,
    String code,
    AuthCancellation? cancellation,
  ) async {
    if (_purposes[challengeId] == 'registration') {
      await verifyRegistration(challengeId, code, cancellation);
      return;
    }
    final data = await _data(JsonMethod.post, 'general/auth/PlayerLogin', {
      'method': 2,
      'challengeId': challengeId,
      'code': _fullCode(challengeId, code),
      'remember': remember,
    }, cancellation);
    _afterLogin(data);
  }

  Future<void> signIn(
    String identifier,
    String password,
    bool rememberDevice,
    AuthCancellation? cancellation,
  ) async {
    remember = rememberDevice;
    final data = await _data(JsonMethod.post, 'general/auth/PlayerLogin', {
      'method': 1,
      'identifier': identifier,
      'password': password,
      'remember': rememberDevice,
    }, cancellation);
    _afterLogin(data);
  }

  /// `VerifyCode`. For an email registration it creates the account, which
  /// opens no session, so the held password then signs in (D-463). The
  /// password is held only in memory and is dropped once that sign-in worked.
  Future<void> verifyRegistration(
    String challengeId,
    String code,
    AuthCancellation? cancellation,
  ) async {
    final email = _registrationEmail;
    if (email != null && _draftPassword == null) {
      // Nothing to sign in with (the app restarted, or the draft was never
      // saved): the account cannot be completed, so nothing is sent.
      throw const AuthDataException(AuthDataFault.flowExpired);
    }
    // The server consumes an email attempt when it creates the account, so a
    // code check cannot be repeated after that: a retry after a failed
    // sign-in goes straight to the sign-in.
    if (email == null || _verifiedEmailChallenge != challengeId) {
      await _data(JsonMethod.post, 'general/player-registration/VerifyCode', {
        'challengeId': challengeId,
        'code': _fullCode(challengeId, code),
      }, cancellation);
    }
    registrationChallengeId = challengeId;
    if (email == null) return;
    _verifiedEmailChallenge = challengeId;
    try {
      await signIn(email, _draftPassword!, remember, cancellation);
    } on AuthDataException {
      // The account may exist now: the held password stays for a retry.
      throw const AuthDataException(AuthDataFault.loginAfterRegister);
    }
    _discardDraft();
  }

  // ---- email registration (D-463) ------------------------------------------

  String? _registrationEmail;
  String? _draftUsername;

  /// The email challenge whose code was accepted (the account now exists).
  String? _verifiedEmailChallenge;

  /// The RAM holder: the registration password between Create Password and
  /// the sign-in after the email code. Never persisted, logged or exposed.
  String? _draftPassword;

  /// D-487: the player left the registration, so the held password goes.
  void discardRegistrationDraft() => _discardDraft();

  void _discardDraft() {
    _draftPassword = null;
    _draftUsername = null;
    _registrationEmail = null;
    _verifiedEmailChallenge = null;
  }

  /// `SendCode` for a new email. It starts a new registration: any earlier
  /// held draft is dropped.
  Future<OtpChallengeDto> sendEmailRegistrationCode(
    String email,
    bool rememberDevice,
    AuthCancellation? cancellation,
  ) async {
    remember = rememberDevice;
    if (_registrationEmail != email) _discardDraft();
    const path = 'general/player-registration/SendCode';
    final data = await _data(JsonMethod.post, path, {
      'identifier': email,
      'requestId': _stableRequestId(path),
    }, cancellation);
    _requestIds.remove(path);
    _registrationEmail = email;
    wireIdentifier = email;
    return _code(data, 'registration');
  }

  /// A new code for the same email is a new server attempt that has no draft,
  /// so the username and password are saved again for it from the held values.
  Future<OtpChallengeDto> resendEmailRegistrationCode(
    String email,
    bool rememberDevice,
    AuthCancellation? cancellation,
  ) async {
    final challenge = await sendEmailRegistrationCode(
      email,
      rememberDevice,
      cancellation,
    );
    final name = _draftUsername;
    final password = _draftPassword;
    if (name != null && password != null) {
      await _saveDraftFor(challenge.id, name, password, cancellation);
    }
    return challenge;
  }

  /// `SaveUserName` then `SavePassword` (the first of the two password sends;
  /// the second is the sign-in after the code). The avatar is not sent (Q-25).
  Future<void> saveEmailDraft(
    String username,
    String password,
    AuthCancellation? cancellation,
  ) async {
    final id = await _registrationId(cancellation);
    await _saveDraftFor(id, username.toLowerCase(), password, cancellation);
  }

  Future<void> _saveDraftFor(
    String challengeId,
    String username,
    String password,
    AuthCancellation? cancellation,
  ) async {
    await _data(JsonMethod.post, 'general/player-registration/SaveUserName', {
      'challengeId': challengeId,
      'userName': username,
    }, cancellation);
    await _data(JsonMethod.post, 'general/player-registration/SavePassword', {
      'challengeId': challengeId,
      'password': password,
    }, cancellation);
    _draftUsername = username;
    _draftPassword = password;
  }

  Future<UsernameCheckDto> checkUsername(
    String username,
    AuthCancellation? cancellation,
  ) async {
    final id = await _registrationId(cancellation);
    final data = await _data(
      JsonMethod.post,
      'general/player-registration/CheckUserName',
      {'challengeId': id, 'userName': username.toLowerCase()},
      cancellation,
    );
    return _username(data);
  }

  /// Users has no empty-field ideas endpoint (D-161). Suggestions exist only
  /// on a taken `CheckUserName` Success.
  Future<List<String>> usernameIdeas(
    String baseName,
    AuthCancellation? cancellation,
  ) async {
    final checked = await checkUsername(baseName, cancellation);
    return checked.available ? const [] : checked.suggestions;
  }

  Future<void> completeRegistration(
    Map<String, Object?> body,
    AuthCancellation? cancellation,
  ) async {
    final id = await _registrationId(cancellation);
    final username = body['username'];
    final password = body['password'];
    if (username is! String || password is! String || username.isEmpty) {
      throw const AuthDataException(AuthDataFault.server);
    }
    await _data(JsonMethod.post, 'general/player-registration/SaveUserName', {
      'challengeId': id,
      'userName': username.toLowerCase(),
    }, cancellation);
    final data = await _data(
      JsonMethod.post,
      'general/player-registration/Complete',
      {'challengeId': id, 'password': password},
      cancellation,
    );
    if (data?['registered'] != true || data?['loginRequired'] != true) {
      throw const AuthDataException(AuthDataFault.server);
    }
    // Complete creates the account only. The session cookie comes from
    // PlayerLogin. The password stays a local argument for this call (D-155).
    final identifier = _loginIdentifier(body);
    if (identifier == null) {
      throw const AuthDataException(AuthDataFault.loginAfterRegister);
    }
    final rememberLogin = body['remember'] == true || remember;
    try {
      await signIn(identifier, password, rememberLogin, cancellation);
    } on AuthDataException {
      throw const AuthDataException(AuthDataFault.loginAfterRegister);
    }
  }

  String? _loginIdentifier(Map<String, Object?> body) {
    final known = wireIdentifier;
    if (known != null && known.isNotEmpty) return known;
    final phone = body['phone'];
    if (phone is String && phone.isNotEmpty) {
      // A masked mobile (`***4567`) from a resumed registration is not a
      // sign-in identifier.
      final wire = wirePhone(phone);
      if (RegExp(r'^9[0-9]{9}$').hasMatch(wire)) return wire;
    }
    final email = body['email'];
    if (email is String && email.isNotEmpty && !email.contains('*')) {
      return email;
    }
    // After a cold-start resume only a masked mobile is known, so the new
    // account signs in by the username it just registered (`PlayerLogin`
    // accepts an identifier of kind username).
    final username = body['username'];
    if (username is String) return UsernameSignIn.normalize(username);
    return null;
  }

  /// Sets the new password with whichever ticket is in force, and the server
  /// opens the session in the same call, so the password is sent once:
  /// a reset ticket (`ResetPlayerPassword`), else the change ticket of a
  /// forced change (`ChangeInitialPassword`). A registration password is sent
  /// by `Complete`, not here. The ticket check comes first, so an earlier
  /// registration in this process can never skip a forced change (D-461).
  Future<void> createPassword(
    String password,
    AuthCancellation? cancellation,
  ) async {
    final reset = _resetTicket;
    if (reset != null && reset.isNotEmpty) {
      final data = await _data(
        JsonMethod.post,
        'general/auth/ResetPlayerPassword',
        {'ticket': reset, 'newPassword': password, 'remember': remember},
        cancellation,
      );
      _resetTicket = null;
      _resetIdentifier = null;
      _afterLogin(data, allowLoginRequired: true);
      return;
    }
    final ticket = changeTicket;
    if (ticket != null && ticket.isNotEmpty) {
      final data = await _data(
        JsonMethod.post,
        'general/auth/ChangeInitialPassword',
        {'changeTicket': ticket, 'newPassword': password, 'remember': remember},
        cancellation,
      );
      changeTicket = null;
      _afterLogin(data, allowLoginRequired: true);
      return;
    }
    if (registrationChallengeId != null) return;
    throw const AuthDataException(AuthDataFault.notConfigured);
  }

  /// Seconds a client waits before asking for another reset code. The server
  /// answers a reset send with the masked destination only (no challenge, no
  /// cooldown, always 200), so the app runs this countdown itself (audit 07).
  static const resetResendSeconds = 60;
  static const _resetLifetime = Duration(minutes: 5);
  static const _fallbackPrefix = 'P-';
  static const _fallbackDigits = 5;

  /// Last code format the server gave this client; the reset send gives none.
  String _knownPrefix = _fallbackPrefix;
  int _knownDigits = _fallbackDigits;
  String? _resetIdentifier;
  String? _resetTicket;

  /// `SendPlayerPasswordResetCode`. A new request id for every deliberate
  /// send, the same one for a retry after a failure. Because the answer
  /// carries no challenge, the format is the last one seen (backend default
  /// `P-` and 5 digits) and the countdown is local.
  Future<OtpChallengeDto> sendResetCode(
    String identifier,
    bool rememberDevice,
    AuthCancellation? cancellation,
  ) async {
    remember = rememberDevice;
    const path = 'general/auth/SendPlayerPasswordResetCode';
    final data = await _data(JsonMethod.post, path, {
      'identifier': identifier,
      'requestId': _stableRequestId(path),
    }, cancellation);
    _requestIds.remove(path);
    final masked = data?['maskedDestination'];
    _resetIdentifier = identifier;
    _resetTicket = null;
    final id = 'reset:$identifier';
    _prefixes[id] = _knownPrefix;
    _purposes[id] = 'reset';
    final expires = _clock().toUtc().add(_resetLifetime);
    _expiries[id] = expires;
    return OtpChallengeDto(
      id: id,
      prefix: _knownPrefix,
      length: _knownDigits,
      resendSeconds: resetResendSeconds,
      expires: expires,
      destination: masked is String && masked.isNotEmpty ? masked : identifier,
    );
  }

  /// `VerifyPlayerPasswordResetCode`: the code goes with the identifier that
  /// asked for it. The answer is a one-time ticket kept here for
  /// [createPassword]; nothing else sees it.
  Future<void> verifyResetCode(
    String challengeId,
    String code,
    AuthCancellation? cancellation,
  ) async {
    final identifier = _resetIdentifier;
    if (identifier == null || challengeId != 'reset:$identifier') {
      throw const AuthDataException(AuthDataFault.flowExpired);
    }
    final data = await _data(
      JsonMethod.post,
      'general/auth/VerifyPlayerPasswordResetCode',
      {'identifier': identifier, 'code': _fullCode(challengeId, code)},
      cancellation,
    );
    final ticket = data?['ticket'];
    if (ticket is! String || ticket.isEmpty) {
      throw const AuthDataException(AuthDataFault.server);
    }
    _resetTicket = ticket;
  }

  /// Signed-in player's public handle (D-158). `GET Me` does not carry it.
  Future<String> playerUserName(AuthCancellation? cancellation) async {
    final data = await _data(
      JsonMethod.get,
      'player/profile/Mine',
      null,
      cancellation,
    );
    final name = data?['userName'];
    if (name is! String || name.trim().isEmpty) {
      throw const AuthDataException(AuthDataFault.server);
    }
    return name;
  }

  /// Cold start only. `userType` 4 is a player. 401 and network failures are
  /// signed-out, not a startup error.
  Future<bool> restorePlayer() async {
    try {
      return await verifiedPlayerId() != null;
    } on AuthDataException {
      return false;
    } on AppFailure {
      return false;
    }
  }

  /// Reads the existing verified player ID without changing the active session.
  Future<String?> verifiedPlayerId() async {
    final response = await _send(JsonMethod.get, 'general/auth/Me', null, null);
    if (response.status == 401) return null;
    final data = _require(response);
    final id = data?['id'];
    return data?['userType'] == 4 &&
            id is num &&
            id > 0 &&
            data?['fullName'] is String
        ? id.toString()
        : null;
  }

  Future<void> logout() async {
    // D-237: an unconfirmed logout must retain the active session for Retry.
    // Authoritative HTTP401 handling remains in the shared transport.
    await _data(JsonMethod.post, 'general/auth/Logout', null, null);
    registrationChallengeId = null;
    _discardDraft();
    _resetTicket = null;
    _resetIdentifier = null;
    changeTicket = null;
    identifierExists = null;
    canUseOtp = null;
    wireIdentifier = null;
    await clearSession();
  }

  PhoneAccountStatus _rememberIdentifier(
    String wire,
    Map<String, Object?>? data,
  ) {
    final exists = data?['exists'];
    final kind = data?['identifierKind'];
    if (exists is! bool || kind is! int || kind < 1 || kind > 3) {
      throw const AuthDataException(AuthDataFault.server);
    }
    wireIdentifier = wire;
    identifierExists = exists;
    final otp = data?['canUseOtp'];
    canUseOtp = otp is bool ? otp : false;
    final masked = data?['otpDestination'];
    maskedDestination = masked is String && masked.isNotEmpty ? masked : wire;
    if (!exists) return PhoneAccountStatus.notRegistered;
    // D-464: an account that can receive a sign-in code (`canUseOtp`) also
    // offers it on the Password screen. Every existing account has a password.
    return canUseOtp == true
        ? PhoneAccountStatus.registeredWithPasswordAndCode
        : PhoneAccountStatus.registeredWithPassword;
  }

  Future<OtpChallengeDto> _registrationCode(
    String mobile,
    AuthCancellation? cancellation,
  ) async {
    const path = 'general/player-registration/SendCode';
    final data = await _data(JsonMethod.post, path, {
      'mobile': mobile,
      'requestId': _stableRequestId(path),
    }, cancellation);
    _requestIds.remove(path);
    return _code(data, 'registration');
  }

  Future<OtpChallengeDto> _loginCode(
    String identifier,
    AuthCancellation? cancellation,
  ) async {
    if (canUseOtp == false) {
      throw const AuthDataException(AuthDataFault.blocked);
    }
    const path = 'general/auth/SendPlayerLoginCode';
    final data = await _data(JsonMethod.post, path, {
      'identifier': identifier,
      'requestId': _stableRequestId(path),
    }, cancellation);
    _requestIds.remove(path);
    return _code(data, 'login');
  }

  OtpChallengeDto _code(Map<String, Object?>? data, String purpose) {
    final id = data?['challengeId'];
    final prefix = data?['codePrefix'];
    final digits = _whole(data?['codeDigits']);
    final resend = _whole(data?['resendAfterSeconds']);
    final expires = data?['expiresAtUtc'];
    if (id is! String ||
        prefix is! String ||
        digits == null ||
        resend == null ||
        expires is! String) {
      throw const AuthDataException(AuthDataFault.server);
    }
    final DateTime expiresAt;
    try {
      expiresAt = parseUsersTime(expires);
    } on FormatException {
      throw const AuthDataException(AuthDataFault.server);
    }
    _prefixes[id] = prefix;
    _purposes[id] = purpose;
    _expiries[id] = expiresAt.toUtc();
    // The reset send returns no format, so it reuses the last one seen.
    if (prefix.isNotEmpty) _knownPrefix = prefix;
    if (digits > 0) _knownDigits = digits;
    if (purpose == 'registration') registrationChallengeId = id;
    // #region agent log
    agentDebugLog(
      location: 'users_api_client.dart:_code',
      message: 'otp challenge accepted',
      hypothesisId: 'H2',
      data: {
        'purpose': purpose,
        'prefixLen': prefix.length,
        'digits': digits,
        'resend': resend,
        'deliveryStatus': data?['deliveryStatus']?.toString(),
        'hasChallengeId': id.isNotEmpty,
      },
    );
    // #endregion
    return OtpChallengeDto(
      id: id,
      prefix: prefix,
      length: digits,
      resendSeconds: resend,
      expires: expiresAt,
      destination: maskedDestination ?? wireIdentifier ?? '',
    );
  }

  /// The code the server checks: `codePrefix` plus digits. A code without a
  /// known prefix, or with anything but ASCII digits, is never sent: the
  /// server counts a malformed code as a failed attempt (D-461).
  String _fullCode(String challengeId, String digits) {
    final expires = _expiries[challengeId];
    if (expires != null && !expires.isAfter(_clock().toUtc())) {
      throw const AuthDataException(AuthDataFault.codeExpired);
    }
    final prefix = _prefixes[challengeId];
    if (prefix == null ||
        prefix.isEmpty ||
        !RegExp(r'^[0-9]+$').hasMatch(digits)) {
      throw const AuthDataException(AuthDataFault.invalidCode);
    }
    return '$prefix$digits';
  }

  void _afterLogin(
    Map<String, Object?>? data, {
    bool allowLoginRequired = false,
  }) {
    if (data?['mustChangePassword'] is! bool) {
      throw const AuthDataException(AuthDataFault.server);
    }
    if (data?['mustChangePassword'] == true) {
      final ticket = data?['changeTicket'];
      if (ticket is! String || ticket.isEmpty) {
        throw const AuthDataException(AuthDataFault.server);
      }
      changeTicket = ticket;
      // Not a signed-in login. The existing create-password screen uses the
      // ticket. Reset stays notConfigured (D-152, D-154).
      throw const AuthDataException(AuthDataFault.mustChangePassword);
    }
    if (data?['loginRequired'] == true && !allowLoginRequired) {
      throw const AuthDataException(AuthDataFault.server);
    }
  }

  UsernameCheckDto _username(Map<String, Object?>? data) {
    final available = data?['available'];
    final suggestions = data?['suggestions'];
    if (available is! bool || suggestions is! List) {
      throw const AuthDataException(AuthDataFault.server);
    }
    return UsernameCheckDto(
      available: available,
      suggestions: [
        for (final name in suggestions)
          if (name is String) name,
      ],
    );
  }

  /// `GET Current` after process death. Primes the registration challenge so
  /// the next verify stays on VerifyCode. A missing or expired flow is null.
  Future<RegistrationResume?> resumeRegistration() async {
    try {
      final data = await _data(
        JsonMethod.get,
        'general/player-registration/Current',
        null,
        null,
      );
      if (data?['found'] != true || data?['expired'] == true) return null;
      // An email registration cannot resume: its password is gone with the
      // process, so the player starts again from Entry.
      final emailMasked = data?['emailMasked'];
      if (emailMasked is String && emailMasked.isNotEmpty) return null;
      final step = _whole(data?['step']);
      if (step == null || step < 1 || step > 4) return null;
      final id = data?['challengeId'];
      OtpChallengeDto? challenge;
      if (id is String && id.isNotEmpty) {
        registrationChallengeId = id;
        _purposes[id] = 'registration';
        final prefix = data?['codePrefix'];
        if (prefix is String) _prefixes[id] = prefix;
        final digits = _whole(data?['codeDigits']);
        final resend = _whole(data?['resendAfterSeconds']) ?? 0;
        final expires = data?['expiresAtUtc'];
        DateTime? expiresAt;
        if (expires is String) {
          try {
            expiresAt = parseUsersTime(expires);
            _expiries[id] = expiresAt;
          } on FormatException {
            expiresAt = null;
          }
        }
        if (digits != null && expiresAt != null && prefix is String) {
          challenge = OtpChallengeDto(
            id: id,
            prefix: prefix,
            length: digits,
            resendSeconds: resend,
            expires: expiresAt,
            destination: data?['mobileMasked'] is String
                ? data!['mobileMasked'] as String
                : '',
          );
        }
      }
      final masked = data?['mobileMasked'];
      final name = data?['userName'];
      return RegistrationResume(
        step: step,
        maskedMobile: masked is String ? masked : '',
        userName: name is String ? name : '',
        challenge: challenge,
      );
    } on AuthDataException {
      return null;
    } on AppFailure {
      return null;
    }
  }

  int? _whole(Object? value) {
    if (value is int) return value;
    if (value is num && value == value.roundToDouble()) return value.toInt();
    return null;
  }

  Future<String> _registrationId(AuthCancellation? cancellation) async {
    final known = registrationChallengeId;
    if (known != null && known.isNotEmpty) return known;
    final data = await _data(
      JsonMethod.get,
      'general/player-registration/Current',
      null,
      cancellation,
    );
    final found = data?['found'] == true;
    final id = found ? data!['challengeId'] : null;
    if (id is! String || id.isEmpty) {
      throw const AuthDataException(AuthDataFault.notConfigured);
    }
    registrationChallengeId = id;
    final prefix = data?['codePrefix'];
    if (prefix is String) _prefixes[id] = prefix;
    return id;
  }

  Future<Map<String, Object?>?> _data(
    JsonMethod method,
    String path,
    Object? body,
    AuthCancellation? cancellation,
  ) async {
    final response = await _send(method, path, body, cancellation);
    return _require(response);
  }

  Future<JsonHttpResponse> _send(
    JsonMethod method,
    String path,
    Object? body,
    AuthCancellation? cancellation,
  ) async {
    if (cancellation?.isCancelled ?? false) {
      throw const AuthDataException(AuthDataFault.cancelled);
    }
    void Function()? abort;
    void cancel() => abort?.call();
    cancellation?.onCancel(cancel);
    try {
      final response = await transport.send(
        uri: _uri(path),
        method: method,
        headers: {
          'accept': 'application/json',
          'x-player-auth': _playerAuth,
          if (origin.isNotEmpty) 'origin': origin,
        },
        body: body,
        timeout: _slow.contains(path) ? authTimeout : null,
        attachAbort: (next) => abort = next,
      );
      if (cancellation?.isCancelled ?? false) {
        throw const AuthDataException(AuthDataFault.cancelled);
      }
      // #region agent log
      if (path.contains('SendCode') || path.contains('SendPlayer')) {
        agentDebugLog(
          location: 'users_api_client.dart:_send',
          message: 'otp send http',
          hypothesisId: 'H1',
          data: {
            'path': path,
            'httpStatus': response.status,
            'bodyLen': response.body.length,
          },
        );
      }
      // #endregion
      return response;
    } on AuthDataException {
      rethrow;
    } on OfflineFailure {
      throw const AuthDataException(AuthDataFault.offline);
    } on TimeoutFailure {
      throw const AuthDataException(AuthDataFault.offline);
    } on NetworkFailure {
      if (cancellation?.isCancelled ?? false) {
        throw const AuthDataException(AuthDataFault.cancelled);
      }
      throw const AuthDataException(AuthDataFault.offline);
    } on AppFailure {
      throw const AuthDataException(AuthDataFault.server);
    } finally {
      cancellation?.removeListener(cancel);
    }
  }

  Map<String, Object?>? _require(JsonHttpResponse response) {
    Map<String, Object?>? envelope;
    if (response.body.isNotEmpty) {
      final Object? decoded;
      try {
        decoded = jsonDecode(response.body);
      } on FormatException {
        throw const AuthDataException(AuthDataFault.server);
      }
      if (decoded is Map) {
        envelope = {
          for (final entry in decoded.entries)
            if (entry.key is String) entry.key as String: entry.value,
        };
      }
    }
    final status = envelope?['status'];
    final httpOk = response.status >= 200 && response.status < 300;
    final envelopeOk = status is num && status >= 200 && status < 300;
    if (httpOk && envelopeOk) {
      final data = envelope?['data'];
      if (data == null) return null;
      if (data is Map) {
        return {
          for (final entry in data.entries)
            if (entry.key is String) entry.key as String: entry.value,
        };
      }
      throw const AuthDataException(AuthDataFault.server);
    }
    final code = envelope?['errorCode'];
    final retryHeader = response.header('retry-after');
    final fault = faultFor(
      code is String ? code : null,
      response.status,
      retryHeader,
    );
    throw AuthDataException(fault, retryAfter: _retryAfter(retryHeader));
  }

  static const _slow = {
    'general/player-registration/SendCode',
    'general/auth/SendPlayerLoginCode',
    'general/player-registration/VerifyCode',
    'general/auth/PlayerLogin',
    'general/auth/ChangeInitialPassword',
    'general/player-registration/Complete',
  };
}

Duration? _retryAfter(String? header) {
  if (header == null || header.isEmpty) return null;
  final seconds = int.tryParse(header.trim());
  if (seconds != null) {
    return seconds > 0 ? Duration(seconds: seconds) : null;
  }
  final parsed = DateTime.tryParse(header.trim());
  if (parsed == null) return null;
  final delta = parsed.toUtc().difference(DateTime.now().toUtc());
  if (!delta.isNegative && delta.inSeconds > 0) return delta;
  return null;
}

/// Panel `errorCode` values. Retry-After marks a limit even when the code is
/// absent. The fault itself carries no delay; the screens already show the
/// rate-limited message.
AuthDataFault faultFor(String? code, int httpStatus, String? retryAfter) {
  // A dependency that is down is a server fault even though it carries a
  // Retry-After (AUTH_UNAVAILABLE answers 503 + Retry-After 5).
  if (httpStatus == 503 &&
      code != 'PLAYER_BUSY' &&
      code != 'PLAYER_RATE_LIMIT') {
    return AuthDataFault.server;
  }
  if (code == 'PLAYER_RATE_LIMIT' || httpStatus == 429 || retryAfter != null) {
    return AuthDataFault.rateLimited;
  }
  return switch (code) {
    'PLAYER_BUSY' => AuthDataFault.rateLimited,
    'INVALID_CREDENTIALS' ||
    'PASSWORD_LENGTH_11_TO_128' ||
    'COMMON_PASSWORD' ||
    'INVALID_PASSWORD_UNICODE' => AuthDataFault.invalidPassword,
    'PASSWORD_RULE' || 'PASSWORD_UNCHANGED' => AuthDataFault.passwordRule,
    'CREDENTIALS_CHANGED' => AuthDataFault.credentialsChanged,
    'INVALID_OR_EXPIRED_CODE' ||
    'RESET_CODE_INVALID' => AuthDataFault.invalidCode,
    'RESET_TICKET_INVALID' ||
    'INVALID_PASSWORD_GRANT' ||
    'INVALID_REGISTRATION_REQUEST' => AuthDataFault.flowExpired,
    'PLAYER_MOBILE_REGISTERED' ||
    'PLAYER_CONTACT_REGISTERED' ||
    'PLAYER_EMAIL_REGISTERED' => AuthDataFault.contactRegistered,
    'PLAYER_IDENTITY_TAKEN_OR_PROOF_USED' => AuthDataFault.usernameTaken,
    'PLAYER_IDENTIFIER_AMBIGUOUS' => AuthDataFault.ambiguousIdentifier,
    'ON_BREAK' => AuthDataFault.onBreak,
    'PLAYER_OTP_UNAVAILABLE' ||
    'ORIGIN_OR_CSRF_REJECTED' ||
    'ORIGIN_MISMATCH' ||
    'REGISTRATION_CONTACT_REQUIRED' ||
    'RESET_CONTACT_REQUIRED' ||
    'PLAYER_REQUIRED' ||
    'PLAYER_REQUEST_TOO_LARGE' ||
    'PLAYER_REQUEST_CONFLICT' => AuthDataFault.blocked,
    _ =>
      httpStatus == 401 ? AuthDataFault.invalidPassword : AuthDataFault.server,
  };
}
