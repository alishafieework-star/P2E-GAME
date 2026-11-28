import 'shop_sheet.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';

/// Words for the DCB sheet. The screen owns localization.
class ShopBillVerifyCopy {
  const ShopBillVerifyCopy({
    required this.title,
    required this.lead,
    required this.phone,
    required this.stop,
    required this.prompt,
    required this.resend,
    required this.cancel,
    required this.continueLabel,
    required this.invalid,
    required this.codeLabel,
    this.requestError,
  });

  final String title;
  final String lead;
  final String phone;
  final String stop;
  final String prompt;
  final String resend;
  final String cancel;
  final String continueLabel;
  final String invalid;
  final String codeLabel;
  final String? requestError;
}

/// Mobile-bill code. Frame `106:28406`, filled `106:28618`, failed `106:28830`.
///
/// The cells are the existing OTP field: a letter, a dash, then five digits.
/// A wrong code uses that field's shake. A right code turns the cells green.
class ShopBillVerification extends StatefulWidget {
  const ShopBillVerification({
    super.key,
    required this.copy,
    required this.clock,
    required this.accept,
    this.resend,
    this.resendAfter = 94,
  });

  final ShopBillVerifyCopy copy;
  final String Function(int seconds) clock;
  final FutureOr<bool> Function(String code) accept;
  final Future<int> Function()? resend;
  final int resendAfter;

  static Future<bool> show(
    BuildContext context, {
    required ShopBillVerifyCopy copy,
    required String Function(int seconds) clock,
    required FutureOr<bool> Function(String code) accept,
    Future<int> Function()? resend,
    int resendAfter = 94,
  }) async {
    final accepted = await ShopSheet.show<bool>(
      context,
      elementId: 'shop.bill.verify',
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          ShopMetrics.padSheet,
          ShopMetrics.padSheet,
          ShopMetrics.padSheet,
          ShopMetrics.padSheet,
        ),
        child: ShopBillVerification(
          copy: copy,
          clock: clock,
          accept: accept,
          resend: resend,
          resendAfter: resendAfter,
        ),
      ),
    );
    return accepted ?? false;
  }

  @override
  State<ShopBillVerification> createState() => _ShopBillVerificationState();
}

class _ShopBillVerificationState extends State<ShopBillVerification> {
  /// Wireframe hold `01:34`.
  static const _hold = 94;

  final _code = TextEditingController();
  var _feedback = const FieldFeedback.neutral();
  var _remaining = _hold;
  var _finished = false;
  var _rejectionEpoch = 0;
  var _busy = false;
  var _requestFailed = false;
  late DateTime _resendAt;
  Timer? _timer;
  Timer? _successHold;

  @override
  void initState() {
    super.initState();
    _arm(widget.resendAfter);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _successHold?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _arm(int seconds) {
    _timer?.cancel();
    _remaining = seconds;
    _resendAt = DateTime.now().add(Duration(seconds: seconds));
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _remaining =
            (_resendAt.difference(DateTime.now()).inMilliseconds / 1000)
                .ceil()
                .clamp(0, seconds);
        if (_remaining <= 0) _timer?.cancel();
      });
    });
  }

  Future<void> _resend() async {
    if (_busy || _finished || _remaining > 0) return;
    setState(() {
      _busy = true;
      _requestFailed = false;
    });
    try {
      final hold = await widget.resend?.call() ?? _hold;
      if (!mounted) return;
      _code.clear();
      setState(() => _feedback = const FieldFeedback.neutral());
      _arm(hold);
    } on Object {
      if (mounted) setState(() => _requestFailed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit(String code) async {
    if (_finished || _busy || code.length != 6) return;
    setState(() {
      _busy = true;
      _requestFailed = false;
    });
    final bool accepted;
    try {
      accepted = await widget.accept(code);
    } on Object {
      if (mounted) {
        setState(() {
          _requestFailed = true;
          _busy = false;
        });
      }
      return;
    }
    if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
    _busy = false;
    if (!accepted) {
      setState(() {
        _rejectionEpoch++;
        _feedback = FieldFeedback.error(widget.copy.invalid);
      });
      return;
    }
    _finished = true;
    setState(() => _feedback = const FieldFeedback.success());
    final reduced = MediaQuery.disableAnimationsOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (reduced) {
        Navigator.of(context).pop(true);
        return;
      }
      _successHold = Timer(
        Duration(milliseconds: ShopMetrics.otpSuccessMs.toInt()),
        () {
          if (mounted && ModalRoute.of(context)?.isCurrent != false) {
            Navigator.of(context).pop(true);
          }
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final copy = widget.copy;
    final waiting = _remaining > 0;
    final variantId = switch (_feedback.validation) {
      FieldValidation.error => '106:28830',
      FieldValidation.success => '106:28618',
      FieldValidation.neutral =>
        _code.text.length == 6 ? '106:28618' : '106:28406',
    };
    return ShopFrame(
      elementId: 'shop.bill.verify',
      componentId: 'shop.bill.verify',
      rawSetName: 'Shop Page - Coin Packs - Buy Coins',
      rawVariantName: 'DCB',
      variantId: variantId,
      variants: {'code': _feedback.validation.name},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(copy.title, style: shopText(context, ShopText.page)),
          SizedBox(height: ShopMetrics.gapMd),
          Text.rich(
            TextSpan(
              style: shopText(context, ShopText.title, muted: true),
              children: [
                TextSpan(text: copy.lead),
                TextSpan(
                  text: copy.phone,
                  style: shopText(context, ShopText.body),
                ),
                TextSpan(text: copy.stop),
              ],
            ),
          ),
          SizedBox(height: ShopMetrics.padSheet),
          AppOtpField(
            elementId: 'shop.bill.code',
            label: copy.codeLabel,
            length: 6,
            controller: _code,
            sourceDivider: true,
            feedbackTone: AppOtpFeedbackTone.status,
            feedback: _feedback,
            rejectionEpoch: _rejectionEpoch,
            enabled: !_busy && !_finished,
            keyboardType: TextInputType.text,
            inputFormatters: const [_BillCodeFormatter()],
            onChanged: (value) {
              setState(() {
                _feedback = const FieldFeedback.neutral();
                _requestFailed = false;
              });
            },
            onCompleted: (_) => setState(() {}),
          ),
          SizedBox(height: ShopMetrics.gapXl),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                copy.prompt,
                style: ShopText.title.copyWith(
                  color: ShopRoles.variant.resolve(context),
                ),
              ),
              SizedBox(width: ShopMetrics.gapMd),
              GestureDetector(
                onTap: waiting || _busy || _finished ? null : _resend,
                child: Text(
                  waiting ? widget.clock(_remaining) : copy.resend,
                  style: ShopText.title.copyWith(
                    color: waiting
                        ? ShopRoles.variant.resolve(context)
                        : ShopPaints.plusHeroStart.resolve(context),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: ShopMetrics.padSheet),
          ShopSizeTransition(
            child: _requestFailed && copy.requestError != null
                ? Semantics(liveRegion: true, child: Text(copy.requestError!))
                : const SizedBox.shrink(),
          ),
          Row(
            children: [
              AppButton(
                key: const ValueKey('shop.bill.cancel'),
                elementId: 'shop.bill.cancel',
                label: copy.cancel,
                onPressed: () => Navigator.of(context).pop(false),
                family: AppButtonFamily.hug,
                backgroundColor: ShopRoles.surfaceHigh.resolve(context),
                foregroundColor: ShopRoles.emphasis.resolve(context),
              ),
              SizedBox(width: ShopMetrics.gapXl),
              Expanded(
                child: AppButton(
                  key: const ValueKey('shop.bill.continue'),
                  elementId: 'shop.bill.continue',
                  label: copy.continueLabel,
                  loading: _busy,
                  loadingSemanticsLabel: copy.continueLabel,
                  onPressed: _code.text.length == 6 && !_finished && !_busy
                      ? () => _submit(_code.text)
                      : null,
                  family: AppButtonFamily.fill,
                  backgroundColor: ShopPaints.plusHeroStart.resolve(context),
                  foregroundColor: ShopRoles.emphasis.resolve(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One letter, then up to five ASCII digits. The dash is drawn by the field.
class _BillCodeFormatter extends TextInputFormatter {
  const _BillCodeFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final buffer = StringBuffer();
    for (final rune in newValue.text.runes) {
      final char = String.fromCharCode(rune);
      final digit = _digit(char);
      if (buffer.isEmpty) {
        if (RegExp('[A-Za-z]').hasMatch(char)) {
          buffer.write(char.toUpperCase());
        } else if (digit != null && buffer.isEmpty) {
          continue;
        }
      } else if (buffer.length < 6 && digit != null) {
        buffer.write(digit);
      }
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  String? _digit(String char) {
    if (RegExp('[0-9]').hasMatch(char)) return char;
    final rune = char.runes.single;
    if (rune >= 0x06F0 && rune <= 0x06F9) {
      return String.fromCharCode(rune - 0x06F0 + 0x30);
    }
    if (rune >= 0x0660 && rune <= 0x0669) {
      return String.fromCharCode(rune - 0x0660 + 0x30);
    }
    return null;
  }
}
