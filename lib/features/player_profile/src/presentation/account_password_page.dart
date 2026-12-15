part of 'account_password_flow.dart';

class _CodeFormatter extends TextInputFormatter {
  const _CodeFormatter(this.prefix);
  final String prefix;
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = normalizeDigits(newValue.text)
        .toUpperCase()
        .replaceAll(RegExp(r'[-\s]'), '');
    if (!RegExp(r'^[A-Z]?[0-9]*$').hasMatch(raw)) return oldValue;
    final value = raw.startsWith(RegExp('[A-Z]')) ? raw : '$prefix$raw';
    if (value.length > 6 || !value.startsWith(prefix)) return oldValue;
    if (value.length == newValue.text.length) {
      return newValue.copyWith(text: value);
    }
    return TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }
}

class AccountPasswordPage extends ConsumerStatefulWidget {
  const AccountPasswordPage({super.key, required this.newPassword});
  final bool newPassword;
  @override
  ConsumerState<AccountPasswordPage> createState() =>
      _AccountPasswordPageState();
}

class _AccountPasswordPageState extends ConsumerState<AccountPasswordPage> {
  final _code = PrefixedCodeController(),
      _password = TextEditingController(),
      _confirm = TextEditingController();
  final _codeFocus = FocusNode();
  late final SessionScope _scope;
  bool _advancing = false, _preparing = false;
  @override
  void initState() {
    super.initState();
    _scope = ref.read(sessionScopeProvider);
    _code.text =
        ref.read(accountPasswordControllerProvider).challenge?.prefix ?? '';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.newPassword) return;
      _applySms();
      _codeFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  void _clear() {
    if (ref.read(sessionScopeProvider) == _scope) {
      ref.read(accountPasswordControllerProvider.notifier).clear();
    }
  }

  void _leave() {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    _clear();
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AccountPasswordLocations.security);
    }
  }

  void _restart() {
    _clear();
    _advancing = true;
    unawaited(
      GoRouter.of(context)
          .pushReplacement<void>(AccountPasswordLocations.current),
    );
  }

  void _applySms() {
    if (widget.newPassword || !mounted) return;
    final state = ref.read(accountPasswordControllerProvider);
    final code = ref
        .read(accountPasswordControllerProvider.notifier)
        .takeSmsCode();
    if (state.busy ||
        state.ticket != null ||
        state.challenge?.channel != AccountPasswordChannel.phone ||
        code == null ||
        !code.startsWith(state.challenge!.prefix)) {
      return;
    }
    _code.value = TextEditingValue(
      text: code,
      selection: TextSelection.collapsed(offset: code.length),
    );
    setState(() {});
  }

  Future<void> _request(AccountPasswordChannel channel) async {
    if (_preparing || ref.read(accountPasswordControllerProvider).busy) return;
    setState(() => _preparing = true);
    if (channel == AccountPasswordChannel.phone) {
      await _preparePhoneSms(ref, context);
    }
    if (!mounted ||
        ref.read(sessionScopeProvider) != _scope ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final result = await ref
        .read(accountPasswordControllerProvider.notifier)
        .requestCode(channel);
    if (!mounted) return;
    setState(() => _preparing = false);
    if (result) {
      _code.text = ref
          .read(accountPasswordControllerProvider)
          .challenge!
          .prefix;
      _applySms();
      _codeFocus.requestFocus();
    }
  }

  Future<void> _submit() async {
    final controller = ref.read(accountPasswordControllerProvider.notifier);
    if (widget.newPassword) {
      if (await controller.commit(_password.text) && mounted) {
        _advancing = true;
        _password.clear();
        _confirm.clear();
        ref.read(accountPasswordSuccessProvider.notifier).show();
        _leave();
      }
    } else if (await controller.verifyCode(_code.text) && mounted) {
      _advancing = true;
      controller.stopSms();
      _code.clear();
      unawaited(
        GoRouter.of(context)
            .pushReplacement<void>(AccountPasswordLocations.newPassword),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(accountPasswordControllerProvider);
    ref.listen(
      accountPasswordControllerProvider.select((s) => s.smsSerial),
      (_, _) => _applySms(),
    );
    final valid =
        ref.watch(sessionScopeProvider) == _scope &&
        ref.watch(sessionControllerProvider) == SessionStatus.signedIn;
    if (!valid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _leave();
      });
      return const SizedBox.shrink();
    }
    final s = AppLocalizations.of(context);
    final challenge = state.challenge;
    final options = state.options;
    final now =
        ref.watch(secondTickerProvider).value ?? ref.read(clockProvider).now();
    final phone = challenge?.channel == AccountPasswordChannel.phone;
    final busy = state.busy || _preparing;
    final complete = widget.newPassword
        ? state.ticket != null && options != null
        : challenge != null;
    final expired =
        !widget.newPassword &&
        challenge != null &&
        !now.isBefore(challenge.expiresAt);
    final score = options?.score(_password.text) ?? 0;
    final met = [
      options != null &&
          _password.text.length >= options.minLength &&
          _password.text.length <= options.maxLength,
      RegExp('[a-z]').hasMatch(_password.text) &&
          RegExp('[A-Z]').hasMatch(_password.text),
      RegExp('[0-9]').hasMatch(_password.text),
      RegExp('[^A-Za-z0-9]').hasMatch(_password.text),
    ];
    final canSubmit =
        complete &&
        !busy &&
        (widget.newPassword
            ? score == 4 && _password.text == _confirm.text
            : !expired && _code.text.length == 6);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !_advancing) _clear();
      },
      child: PageScaffold(
        elementId: widget.newPassword
            ? 'account.password.new.page'
            : 'account.password.verify.page',
        layout: PageScaffoldLayout.viewport,
        appBar: PageBackAppBar.notifications(
          elementId: 'account.password.app-bar',
          backLabel: s.shellBack,
          notificationsLabel: s.accountDetailNotifications,
          onBack: _leave,
          hasUnread:
              ref
                  .watch(accountMenuDataProvider)
                  .value?['hasUnreadNotifications'] ==
              true,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppPageHeader(
              elementId: 'account.password.heading',
              title: widget.newPassword
                  ? s.authCreateTitle
                  : phone
                  ? s.accountPasswordMessages
                  : s.authOtpTitleEmail,
              subtitle: widget.newPassword
                  ? s.accountPasswordNewNote
                  : challenge == null
                  ? null
                  : s.accountPasswordCodeSent(challenge.destination),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, bounds) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: bounds.maxHeight),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(
                        SettingsProfileInstanceMetrics.sectionPadding,
                      ),
                      child: Column(
                        mainAxisAlignment: widget.newPassword
                            ? MainAxisAlignment.start
                            : MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: widget.newPassword
                            ? SettingsProfileInstanceMetrics.passwordRulesGap
                            : SettingsProfileInstanceMetrics.bioGap,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: widget.newPassword
                                ? 0
                                : SettingsProfileInstanceMetrics.bioGap,
                            children: [
                              if (!complete) ...[
                                SettingsPasswordMessage(
                                  text: s.accountPasswordExpired,
                                ),
                                AppButton(
                                  elementId: 'account.password.restart',
                                  label: s.accountPasswordRestart,
                                  onPressed: _restart,
                                ),
                              ] else if (widget.newPassword) ...[
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  spacing: SettingsProfileInstanceMetrics
                                      .passwordRulesGap,
                                  children: [
                                    AppPasswordField(
                                      elementId: 'account.password.new',
                                      label: s.authCreatePasswordLabel,
                                      showPasswordLabel:
                                          s.accountFlowShowPassword,
                                      hidePasswordLabel:
                                          s.accountFlowHidePassword,
                                      options: FieldInputOptions(
                                        controller: _password,
                                        hint: s.authCreatePasswordHint,
                                        enabled: !busy,
                                        inputFormatters: [
                                          if (options?.maxLength != null)
                                            LengthLimitingTextInputFormatter(
                                              options?.maxLength,
                                            ),
                                        ],
                                        keyboardType:
                                            TextInputType.visiblePassword,
                                        textInputAction: TextInputAction.next,
                                        // PHYSICAL: passwords retain LTR editing regardless of UI locale.
                                        textDirection: TextDirection.ltr,
                                        onChanged: (_) => setState(() {}),
                                      ),
                                    ).keepVisibleAboveKeyboard(),
                                    AppPasswordField(
                                      elementId: 'account.password.confirm',
                                      label: s.authCreateConfirmLabel,
                                      showPasswordLabel:
                                          s.accountFlowShowPassword,
                                      hidePasswordLabel:
                                          s.accountFlowHidePassword,
                                      options: FieldInputOptions(
                                        controller: _confirm,
                                        hint: s.authCreateConfirmHint,
                                        enabled: !busy,
                                        inputFormatters: [
                                          if (options?.maxLength != null)
                                            LengthLimitingTextInputFormatter(
                                              options?.maxLength,
                                            ),
                                        ],
                                        keyboardType:
                                            TextInputType.visiblePassword,
                                        textInputAction: TextInputAction.done,
                                        // PHYSICAL: passwords retain LTR editing regardless of UI locale.
                                        textDirection: TextDirection.ltr,
                                        onChanged: (_) => setState(() {}),
                                        onSubmitted: (_) {
                                          if (canSubmit) unawaited(_submit());
                                        },
                                      ),
                                    ).keepVisibleAboveKeyboard(),
                                  ],
                                ),
                                SettingsPasswordStrength(
                                  score: score,
                                  met: met,
                                  labels: [
                                    s.accountPasswordRuleLength(
                                      options!.minLength,
                                    ),
                                    s.authPasswordRuleCase,
                                    s.authPasswordRuleNumber,
                                    s.accountPasswordRuleSymbol,
                                  ],
                                  title: s.authPasswordStrength,
                                  level: switch (score) {
                                    4 => s.authPasswordStrong,
                                    3 => s.authPasswordGood,
                                    2 => s.authPasswordFair,
                                    _ => s.authPasswordWeak,
                                  },
                                ),
                              ] else ...[
                                AppOtpField(
                                  elementId: 'account.password.code',
                                  label: s.authOtpLabel,
                                  controller: _code,
                                  focusNode: _codeFocus,
                                  enabled: !busy,
                                  sourceDivider: true,
                                  inputFormatters: [
                                    _CodeFormatter(challenge!.prefix),
                                  ],
                                  onChanged: (_) {
                                    ControlFeedback.emit(
                                      context,
                                      ControlFeedbackEvent.textEdit,
                                    );
                                    setState(() {});
                                  },
                                ).keepVisibleAboveKeyboard(),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: SettingsPasswordPrompt(
                                        text: s.authOtpResendPrompt,
                                        kind: SettingsPasswordPromptKind.resend,
                                      ),
                                    ),
                                    SettingsPasswordTextLink(
                                      elementId: 'account.password.resend',
                                      kind: SettingsPasswordLinkKind.resend,
                                      label: s.authOtpResend,
                                      onPressed:
                                          busy ||
                                              now.isBefore(challenge.resendAt)
                                          ? null
                                          : () => _request(challenge.channel),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: SettingsProfileInstanceMetrics.bioGap,
                            children: [
                              if (expired || state.error != null)
                                Semantics(
                                  liveRegion: true,
                                  child: SettingsPasswordMessage(
                                    text: expired
                                        ? s.accountPasswordExpired
                                        : _failure(s, state.error),
                                  ),
                                ),
                              if (state.error == 'expired' ||
                                  state.error == 'used' ||
                                  state.error == 'unauthorized')
                                AppButton(
                                  elementId: 'account.password.restart',
                                  label: s.accountPasswordRestart,
                                  type: AppButtonType.text,
                                  onPressed: _restart,
                                ),
                              if (complete)
                                AppButton(
                                  elementId: 'account.password.submit',
                                  label: widget.newPassword
                                      ? s.accountPasswordSubmit
                                      : s.accountFlowContinue,
                                  family: AppButtonFamily.fill,
                                  backgroundColor:
                                      SettingsAccountInstanceColors.primary,
                                  foregroundColor:
                                      SettingsAccountInstanceColors.onPrimary,
                                  loading: busy,
                                  loadingSemanticsLabel: widget.newPassword
                                      ? s.accountPasswordSaving
                                      : s.authOtpLoading,
                                  onPressed: canSubmit ? _submit : null,
                                ),
                              if (!widget.newPassword && complete)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: SettingsPasswordPrompt(
                                        kind: SettingsPasswordPromptKind
                                            .alternate,
                                        text: phone
                                            ? s.accountPasswordNoPhone
                                            : s.accountPasswordNoEmail,
                                      ),
                                    ),
                                    SettingsPasswordTextLink(
                                      elementId: 'account.password.alternate',
                                      kind: SettingsPasswordLinkKind.alternate,
                                      label: phone
                                          ? s.accountPasswordUseEmail
                                          : s.accountPasswordUsePhone,
                                      onPressed:
                                          busy ||
                                              !(options?.contacts.any(
                                                    (c) =>
                                                        c.channel !=
                                                        challenge!.channel,
                                                  ) ??
                                                  false)
                                          ? null
                                          : () => _request(
                                              phone
                                                  ? AccountPasswordChannel.email
                                                  : AccountPasswordChannel
                                                        .phone,
                                            ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AccountPasswordSuccess extends Notifier<int> {
  @override
  int build() {
    ref.watch(sessionScopeProvider);
    return 0;
  }

  void show() => state++;
  void dismiss() => state = 0;
}

final accountPasswordSuccessProvider =
    NotifierProvider<AccountPasswordSuccess, int>(AccountPasswordSuccess.new);
