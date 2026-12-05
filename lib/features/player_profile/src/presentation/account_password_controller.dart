import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/session/session.dart';
import '../../../../shared/platform/one_time_code.dart';
import '../domain/account_password.dart';
import 'account_menu_providers.dart';

final accountPasswordSmsParserProvider = Provider<String? Function(String)?>(
  (_) => null,
);
final accountPasswordSmsSenderProvider = Provider<String?>((_) => null);
final accountPasswordSmsExplanationProvider =
    Provider<Future<bool> Function(BuildContext)?>((_) => null);

final class AccountPasswordState {
  const AccountPasswordState({
    this.options,
    this.challenge,
    this.ticket,
    this.busy = false,
    this.error,
    this.smsSerial = 0,
  });
  final AccountPasswordOptions? options;
  final AccountPasswordChallenge? challenge;
  final String? ticket, error;
  final bool busy;
  final int smsSerial;
  AccountPasswordState copyWith({
    AccountPasswordOptions? options,
    AccountPasswordChallenge? challenge,
    String? ticket,
    bool? busy,
    String? error,
    int? smsSerial,
  }) => AccountPasswordState(
    options: options ?? this.options,
    challenge: challenge ?? this.challenge,
    ticket: ticket ?? this.ticket,
    busy: busy ?? this.busy,
    error: error,
    smsSerial: smsSerial ?? this.smsSerial,
  );
}

/// D-261: passwords never enter state. An extracted SMS code is short-lived;
/// the message itself is never retained.
class AccountPasswordController extends Notifier<AccountPasswordState> {
  AccountPasswordRequest? _request;
  int _generation = 0;
  StreamSubscription<OneTimeCodeEvent>? _sms;
  int _smsEpoch = 0;
  String? _smsCode;
  String? _codeRequestId;
  AccountPasswordChannel? _requestChannel;

  /// Consume the transient autofill event once; never retain its SMS body.
  String? takeSmsCode() {
    final code = _smsCode;
    _smsCode = null;
    return code;
  }

  @override
  AccountPasswordState build() {
    ref.watch(sessionScopeProvider);
    ref.watch(sessionControllerProvider);
    ref.watch(accountPasswordGatewayProvider);
    ref.onDispose(() {
      _generation++;
      _request?.cancel();
      stopSms();
    });
    return const AccountPasswordState();
  }

  void clear() {
    _generation++;
    _request?.cancel();
    _request = null;
    _codeRequestId = null;
    _requestChannel = null;
    stopSms();
    state = const AccountPasswordState();
  }

  void stopSms() {
    _smsEpoch++;
    _sms?.cancel();
    _sms = null;
    _smsCode = null;
  }

  void armSms() {
    stopSms();
    final epoch = _smsEpoch;
    final scope = ref.read(sessionScopeProvider);
    final parse = ref.read(accountPasswordSmsParserProvider);
    if (parse == null) return;
    _sms = ref
        .read(oneTimeCodePortProvider)
        .listen(sender: ref.read(accountPasswordSmsSenderProvider))
        .listen(
          (event) {
            if (!ref.mounted ||
                epoch != _smsEpoch ||
                scope != ref.read(sessionScopeProvider)) {
              return;
            }
            if (event case OneTimeCodeMessage(:final body)) {
              final parsed = parse(body);
              if (parsed == null) return;
              _smsCode = parsed;
              state = state.copyWith(smsSerial: state.smsSerial + 1);
            } else {
              stopSms();
            }
          },
          onError: (Object error, StackTrace stack) {
            if (ref.mounted && epoch == _smsEpoch) stopSms();
          },
        );
  }

  Future<T?> _run<T>(
    Future<T> Function(AccountPasswordGateway, AccountPasswordRequest)
    operation,
  ) async {
    final gateway = ref.read(accountPasswordGatewayProvider);
    if (gateway == null ||
        state.busy ||
        ref.read(sessionControllerProvider) != SessionStatus.signedIn) {
      return null;
    }
    final scope = ref.read(sessionScopeProvider);
    final generation = _generation;
    final request = AccountPasswordRequest();
    _request?.cancel();
    _request = request;
    state = state.copyWith(busy: true);
    bool current() =>
        ref.mounted &&
        !request.cancelled &&
        generation == _generation &&
        scope == ref.read(sessionScopeProvider) &&
        ref.read(sessionControllerProvider) == SessionStatus.signedIn;
    try {
      final result = await operation(gateway, request);
      if (!current()) return null;
      state = state.copyWith(busy: false);
      return result;
    } catch (error) {
      if (current()) {
        state = state.copyWith(
          busy: false,
          error: error is AccountPasswordFailure ? error.code : 'network',
        );
      }
      return null;
    } finally {
      if (identical(_request, request)) _request = null;
    }
  }

  Future<void> start() async {
    clear();
    final options = await _run((gateway, request) => gateway.options(request));
    if (options != null && ref.mounted) {
      state = state.copyWith(options: options);
    }
  }

  Future<bool> verifyCurrent(String password) async {
    final ticket = await _run(
      (gateway, request) => gateway.verifyCurrent(password, request),
    );
    if (ticket == null || !ref.mounted) return false;
    state = state.copyWith(ticket: ticket);
    return true;
  }

  Future<bool> requestCode(AccountPasswordChannel channel) async {
    if (state.busy) return false;
    if (_requestChannel != channel || _codeRequestId == null) {
      _requestChannel = channel;
      final random = Random.secure();
      _codeRequestId = base64UrlEncode(
        List.generate(18, (_) => random.nextInt(256)),
      );
    }
    if (channel == AccountPasswordChannel.email) stopSms();
    final challenge = await _run(
      (gateway, request) =>
          gateway.requestCode(channel, _codeRequestId!, request),
    );
    if (challenge == null || !ref.mounted) return false;
    _codeRequestId = null;
    state = AccountPasswordState(
      options: state.options,
      challenge: challenge,
      smsSerial: state.smsSerial,
    );
    return true;
  }

  Future<bool> verifyCode(String code) async {
    final challenge = state.challenge;
    if (challenge == null) return false;
    final ticket = await _run(
      (gateway, request) => gateway.verifyCode(challenge.id, code, request),
    );
    if (ticket == null || !ref.mounted) return false;
    state = state.copyWith(ticket: ticket);
    return true;
  }

  Future<bool> commit(String password) async {
    final ticket = state.ticket;
    if (ticket == null) return false;
    final confirmed = await _run((gateway, request) async {
      await gateway.commit(ticket, password, request);
      return true;
    });
    if (confirmed != true || !ref.mounted) return false;
    ref.invalidate(accountMenuDataProvider);
    return true;
  }
}

final accountPasswordControllerProvider =
    NotifierProvider<AccountPasswordController, AccountPasswordState>(
      AccountPasswordController.new,
    );
