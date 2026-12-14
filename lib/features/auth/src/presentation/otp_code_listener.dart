import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/diagnostics/app_logger.dart';
import 'package:mygame_p2e/shared/platform/one_time_code.dart';

import '../domain/otp_sms.dart';

/// The app supplies the development format only while the fake backend is on.
/// Remote builds use [PlayerSmsCodeFormat] (D-156).
final otpSmsFormatProvider = Provider<OtpSmsFormat?>((_) => null);

/// Keeps the extracted code, never the SMS text.
class OtpCodeListener extends Notifier<String?> {
  StreamSubscription<OneTimeCodeEvent>? _subscription;
  int _attempt = 0;

  /// The life of a code. Listening again never outlasts it (D-489).
  static const window = Duration(minutes: 5);
  DateTime? _until;

  @override
  String? build() {
    ref.onDispose(stop);
    return null;
  }

  /// Starts a new attempt. A code from the previous attempt is dropped.
  void arm() {
    final attempt = ++_attempt;
    _subscription?.cancel();
    _subscription = null;
    state = null;
    if (ref.read(otpSmsFormatProvider) == null) return;
    _until = DateTime.now().add(window);
    _subscribe(attempt);
  }

  /// The consent dialog releases one message per start. After a message that
  /// is not this code, or a refusal, a new start catches the next one.
  void listenAgain() {
    final until = _until;
    if (until == null || DateTime.now().isAfter(until)) return;
    final attempt = _attempt;
    final previous = _subscription;
    _subscription = null;
    state = null;
    // Cancelling tells the platform at once; waiting for it is not needed.
    unawaited(previous?.cancel());
    _subscribe(attempt);
  }

  void _subscribe(int attempt) {
    final format = ref.read(otpSmsFormatProvider)!;
    // D-489: no sender filter, so a second provider or a changed sender line
    // still works. Only the player's approval releases a message, and [format]
    // reads P-##### alone.
    _subscription = ref.read(oneTimeCodePortProvider).listen().listen((event) {
      if (attempt != _attempt || !ref.mounted) return;
      switch (event) {
        case OneTimeCodeMessage(:final body):
          final code = format.read(body);
          if (code == null) {
            listenAgain();
            return;
          }
          state = code;
        case OneTimeCodeTimeout():
          AppLogger().log(
            LogLevel.debug,
            'otp',
            fields: {'event': 'autofill_timeout'},
          );
        case OneTimeCodeConsentDenied():
          AppLogger().log(
            LogLevel.debug,
            'otp',
            fields: {'event': 'consent_denied'},
          );
          listenAgain();
        case OneTimeCodeUnavailable():
          break;
      }
    });
  }

  /// Drops a code that belongs to a failed, replaced or abandoned attempt.
  void invalidate() {
    stop();
    if (ref.mounted) state = null;
  }

  void stop() {
    _attempt++;
    _until = null;
    _subscription?.cancel();
    _subscription = null;
  }
}

final otpCodeListenerProvider = NotifierProvider<OtpCodeListener, String?>(
  OtpCodeListener.new,
);
